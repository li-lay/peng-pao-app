import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/core/timer/pomodoro_engine.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/stats/stats_controller.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

final currentTaskIdProvider = NotifierProvider<CurrentTaskController, int?>(
  CurrentTaskController.new,
);

class CurrentTaskController extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}

final awaySummaryProvider =
    NotifierProvider<AwaySummaryController, PhaseCompletion?>(
      AwaySummaryController.new,
    );

class AwaySummaryController extends Notifier<PhaseCompletion?> {
  @override
  PhaseCompletion? build() => null;

  void show(PhaseCompletion completion) => state = completion;

  void dismiss() => state = null;
}

final timerControllerProvider = NotifierProvider<TimerController, TimerState>(
  TimerController.new,
);

class TimerController extends Notifier<TimerState> {
  static const Duration tickInterval = Duration(milliseconds: 250);

  late PomodoroEngine _engine;
  Timer? _ticker;
  PhaseConfig? _pendingConfig;
  int _generation = 0;

  @override
  TimerState build() {
    final config = ref.read(settingsProvider).config;
    final snapshot = ref.read(activeSessionStoreProvider).load();
    _engine = snapshot != null
        ? PomodoroEngine.restored(
            config: config,
            now: DateTime.now,
            snapshot: snapshot,
          )
        : PomodoroEngine(config: config, now: DateTime.now);

    ref.listen(settingsProvider.select((s) => s.config), (previous, next) {
      _onConfigChanged(next);
    });

    ref.onDispose(_stopTicker);

    final restored = _engine.state;
    if (restored.status == TimerStatus.running) {
      _startTicker();
    }
    return restored;
  }

  Future<void> start() async {
    _generation++;
    final tick = _engine.start();
    state = tick.state;
    if (state.status != TimerStatus.running) return;
    await _persistRunning();
    if (state.status == TimerStatus.running) {
      _startTicker();
    }
  }

  Future<void> pause() async {
    _generation++;
    if (await _completeIfOverdue()) return;
    final tick = _engine.pause();
    state = tick.state;
    if (state.status != TimerStatus.paused) return;
    _stopTicker();
    final current = state;
    await _saveState(current);
    await _safely(() => ref.read(notificationServiceProvider).clearRunning());
    await _safely(() => ref.read(notificationServiceProvider).cancelPhaseEnd());
  }

  Future<void> resume() async {
    _generation++;
    final tick = _engine.resume();
    state = tick.state;
    if (state.status != TimerStatus.running) return;
    await _persistRunning();
    if (state.status == TimerStatus.running) {
      _startTicker();
    }
  }

  Future<void> reset() async {
    _generation++;
    final tick = _engine.reset();
    state = tick.state;
    _stopTicker();
    _applyPendingConfigIfIdle();
    await _saveState(state);
    await _safely(() => ref.read(notificationServiceProvider).clearRunning());
    await _safely(() => ref.read(notificationServiceProvider).cancelPhaseEnd());
  }

  Future<void> skip() async {
    _generation++;
    if (await _completeIfOverdue()) return;
    final wasIdle = state.status == TimerStatus.idle;
    final tick = _engine.skip();
    state = tick.state;
    _stopTicker();
    final completion = tick.completion;
    if (wasIdle || completion == null) {
      _applyPendingConfigIfIdle();
      await _saveState(state);
      return;
    }
    await _runCompletion(completion, natural: false);
  }

  Future<void> finishEarly() async {
    _generation++;
    if (await _completeIfOverdue()) return;
    final tick = _engine.finishEarly();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return;
    await _runCompletion(completion, natural: false);
  }

  /// If a running phase is already past its deadline, complete it naturally
  /// instead of mutating the overdue running state.
  Future<bool> _completeIfOverdue() async {
    final current = _engine.state;
    if (current.status != TimerStatus.running) return false;
    final deadline = current.deadlineAt;
    if (deadline == null || DateTime.now().isBefore(deadline)) return false;
    final tick = _engine.tick();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return false;
    _generation++;
    await _runCompletion(completion, natural: true);
    return true;
  }

  Future<void> _runCompletion(
    PhaseCompletion completion, {
    required bool natural,
  }) async {
    _stopTicker();
    _applyPendingConfigIfIdle();
    final completedIdle = state;
    final generation = _generation;
    await _safely(() => ref.read(notificationServiceProvider).clearRunning());
    await _handleCompletion(
      completion,
      natural: natural,
      completedIdle: completedIdle,
      generation: generation,
    );
    if (!natural) return;
    if (!ref.read(settingsProvider).autoStartNextPhase) return;
    if (!_isCompletionCurrent(generation, completedIdle)) return;
    await start();
  }

  Future<void> _persistRunning() async {
    final current = state;
    final deadline = current.deadlineAt;
    if (current.status != TimerStatus.running || deadline == null) return;

    await _saveState(current);
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _persistCurrent();
      return;
    }

    final l10n = _l10n;
    await _safely(
      () => ref
          .read(notificationServiceProvider)
          .showRunning(
            title: l10n.notificationRunningTitle(
              l10n.phaseLabel(current.phase),
            ),
            body: l10n.notificationEndsAt(DateFormat.Hm().format(deadline)),
            deadlineAt: deadline,
          ),
    );
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _safely(() => ref.read(notificationServiceProvider).clearRunning());
      return;
    }

    final nextPhase = advancePhase(
      phase: current.phase,
      completedWorkSessions: current.completedWorkSessions,
      sessionsBeforeLongBreak: _engine.config.sessionsBeforeLongBreak,
      counted: true,
    ).phase;
    await _safely(
      () => ref
          .read(notificationServiceProvider)
          .schedulePhaseEnd(
            phase: current.phase,
            at: deadline,
            title: _phaseEndTitle(l10n, current.phase),
            body: _nextPhaseHint(l10n, nextPhase),
          ),
    );
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _safely(
        () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
      );
    }
  }

  Future<void> _persistCurrent() async {
    await _saveState(state);
  }

  Future<void> _saveState(TimerState snapshot) async {
    await _safely(() => ref.read(activeSessionStoreProvider).save(snapshot));
  }

  void _onConfigChanged(PhaseConfig next) {
    if (state.status == TimerStatus.idle) {
      _pendingConfig = null;
      _replaceEngine(next);
      final replaced = state;
      unawaited(_saveState(replaced));
    } else {
      _pendingConfig = next;
    }
  }

  void _applyPendingConfigIfIdle() {
    final pending = _pendingConfig;
    if (pending == null || state.status != TimerStatus.idle) return;
    _pendingConfig = null;
    _replaceEngine(pending);
  }

  void _replaceEngine(PhaseConfig config) {
    _stopTicker();
    _engine = PomodoroEngine.restored(
      config: config,
      now: DateTime.now,
      snapshot: TimerState.idle(
        phase: state.phase,
        phaseLength: config.lengthOf(state.phase),
        completedWorkSessions: state.completedWorkSessions,
      ),
    );
    state = _engine.state;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(tickInterval, (_) => unawaited(_onTick()));
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _onTick() async {
    final tick = _engine.tick();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return;
    _generation++;
    await _runCompletion(completion, natural: true);
  }

  Future<void> _handleCompletion(
    PhaseCompletion completion, {
    required bool natural,
    required TimerState completedIdle,
    required int generation,
  }) async {
    final taskId = ref.read(currentTaskIdProvider);
    final sessionRepository = ref.read(sessionRepositoryProvider);
    final nextPhase = completedIdle.phase;

    try {
      await sessionRepository.record(completion, taskId: taskId);
    } on Object {
      // A failed insert must not skip snapshot, notification or summary cleanup.
    }

    if (_isCompletionCurrent(generation, completedIdle)) {
      await _saveState(completedIdle);
    }

    if (DateTime.now().difference(completion.endedAt) >
        const Duration(minutes: 1)) {
      ref.read(awaySummaryProvider.notifier).show(completion);
    }

    // A natural Android completion is already announced by the scheduled exact
    // alarm, so do not alert again. Web cannot schedule, and early completions
    // cancel the pending alarm before alerting locally.
    if (!natural || kIsWeb) {
      if (_isCompletionCurrent(generation, completedIdle)) {
        await _safely(
          () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
        );
        if (_isCompletionCurrent(generation, completedIdle)) {
          final l10n = _l10n;
          await _safely(
            () => ref
                .read(notificationServiceProvider)
                .showPhaseEnd(
                  phase: completion.phase,
                  title: _phaseEndTitle(l10n, completion.phase),
                  body: _nextPhaseHint(l10n, nextPhase),
                ),
          );
        }
      }
      await _safely(() => ref.read(chimePlayerProvider).play());
    }
    ref.read(sessionsRevisionProvider.notifier).bump();
  }

  bool _isCompletionCurrent(int generation, TimerState completedIdle) {
    return _generation == generation &&
        state.status == TimerStatus.idle &&
        state.phase == completedIdle.phase &&
        state.phaseLength == completedIdle.phaseLength &&
        state.completedWorkSessions == completedIdle.completedWorkSessions;
  }

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Platform side effects are best-effort; never break the timer.
    }
  }

  AppLocalizations get _l10n => l10nFor(ref.read(settingsProvider).language);

  static String _phaseEndTitle(AppLocalizations l10n, PomodoroPhase phase) =>
      phase == PomodoroPhase.work
      ? l10n.notificationFocusFinished
      : l10n.notificationBreakFinished;

  static String _nextPhaseHint(
    AppLocalizations l10n,
    PomodoroPhase nextPhase,
  ) => l10n.notificationNextPhase(nextPhase.name);
}
