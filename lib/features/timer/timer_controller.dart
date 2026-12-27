import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/core/timer/pomodoro_engine.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/stats/stats_controller.dart';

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
    final tick = _engine.start();
    state = tick.state;
    if (state.status != TimerStatus.running) return;
    await _persistRunning();
    if (state.status == TimerStatus.running) {
      _startTicker();
    }
  }

  Future<void> pause() async {
    final tick = _engine.pause();
    state = tick.state;
    if (state.status != TimerStatus.paused) return;
    _stopTicker();
    final current = state;
    await _safely(
      () => ref.read(activeSessionStoreProvider).save(current),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).clearRunning(),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
    );
  }

  Future<void> resume() async {
    final tick = _engine.resume();
    state = tick.state;
    if (state.status != TimerStatus.running) return;
    await _persistRunning();
    if (state.status == TimerStatus.running) {
      _startTicker();
    }
  }

  Future<void> reset() async {
    final tick = _engine.reset();
    state = tick.state;
    _stopTicker();
    _applyPendingConfigIfIdle();
    await _safely(
      () => ref.read(activeSessionStoreProvider).clear(),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).clearRunning(),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
    );
  }

  Future<void> skip() async {
    final wasIdle = state.status == TimerStatus.idle;
    final tick = _engine.skip();
    state = tick.state;
    _stopTicker();
    final completion = tick.completion;
    if (wasIdle || completion == null) {
      _applyPendingConfigIfIdle();
      return;
    }
    _applyPendingConfigIfIdle();
    await _safely(
      () => ref.read(notificationServiceProvider).clearRunning(),
    );
    await _handleCompletion(completion);
  }

  Future<void> finishEarly() async {
    final tick = _engine.finishEarly();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return;
    _stopTicker();
    _applyPendingConfigIfIdle();
    await _safely(
      () => ref.read(notificationServiceProvider).clearRunning(),
    );
    await _handleCompletion(completion);
  }

  Future<void> _persistRunning() async {
    final current = state;
    final deadline = current.deadlineAt;
    if (current.status != TimerStatus.running || deadline == null) return;

    await _safely(
      () => ref.read(activeSessionStoreProvider).save(current),
    );
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _persistCurrent();
      return;
    }

    await _safely(
      () => ref.read(notificationServiceProvider).showRunning(
        phaseLabel: current.phase.label,
        deadlineAt: deadline,
      ),
    );
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _safely(
        () => ref.read(notificationServiceProvider).clearRunning(),
      );
      return;
    }

    final nextPhase = advancePhase(
      phase: current.phase,
      completedWorkSessions: current.completedWorkSessions,
      sessionsBeforeLongBreak: _engine.config.sessionsBeforeLongBreak,
      counted: true,
    ).phase;
    await _safely(
      () => ref.read(notificationServiceProvider).schedulePhaseEnd(
        at: deadline,
        title: _phaseEndTitle(current.phase),
        body: _nextPhaseHint(nextPhase),
      ),
    );
    if (state.status != TimerStatus.running || state.deadlineAt != deadline) {
      await _safely(
        () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
      );
    }
  }

  Future<void> _persistCurrent() async {
    final current = state;
    if (current.status == TimerStatus.idle) {
      await _safely(
        () => ref.read(activeSessionStoreProvider).clear(),
      );
      return;
    }
    await _safely(
      () => ref.read(activeSessionStoreProvider).save(current),
    );
  }

  void _onConfigChanged(PhaseConfig next) {
    if (state.status == TimerStatus.idle) {
      _pendingConfig = null;
      _replaceEngine(next);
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
    _stopTicker();
    _applyPendingConfigIfIdle();
    await _safely(
      () => ref.read(notificationServiceProvider).clearRunning(),
    );
    await _handleCompletion(completion);
  }

  Future<void> _handleCompletion(PhaseCompletion completion) async {
    final taskId = ref.read(currentTaskIdProvider);
    final sessionRepository = ref.read(sessionRepositoryProvider);
    await sessionRepository.record(completion, taskId: taskId);
    await _safely(
      () => ref.read(activeSessionStoreProvider).clear(),
    );

    if (DateTime.now().difference(completion.endedAt) >
        const Duration(minutes: 1)) {
      ref.read(awaySummaryProvider.notifier).show(completion);
    }

    await _safely(
      () => ref.read(chimePlayerProvider).play(),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).cancelPhaseEnd(),
    );
    await _safely(
      () => ref.read(notificationServiceProvider).showPhaseEnd(
        title: _phaseEndTitle(completion.phase),
        body: _nextPhaseHint(_engine.state.phase),
      ),
    );
    ref.read(sessionsRevisionProvider.notifier).bump();
  }

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Platform side effects are best-effort; never break the timer.
    }
  }

  static String _phaseEndTitle(PomodoroPhase phase) =>
      phase == PomodoroPhase.work ? 'Focus finished' : 'Break finished';

  static String _nextPhaseHint(PomodoroPhase nextPhase) => switch (nextPhase) {
    PomodoroPhase.work => 'Time to focus.',
    PomodoroPhase.shortBreak => 'Time for a short break.',
    PomodoroPhase.longBreak => 'Time for a long break.',
  };
}
