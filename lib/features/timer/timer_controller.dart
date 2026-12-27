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
      if (state.status == TimerStatus.idle) {
        _replaceEngine(next);
      }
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
    _startTicker();
    await _persistRunning();
  }

  Future<void> pause() async {
    final tick = _engine.pause();
    state = tick.state;
    if (state.status != TimerStatus.paused) return;
    _stopTicker();
    await ref.read(activeSessionStoreProvider).save(state);
    final notifications = ref.read(notificationServiceProvider);
    await _safely(notifications.clearRunning);
    await _safely(notifications.cancelPhaseEnd);
  }

  Future<void> resume() async {
    final tick = _engine.resume();
    state = tick.state;
    if (state.status != TimerStatus.running) return;
    _startTicker();
    await _persistRunning();
  }

  Future<void> reset() async {
    final tick = _engine.reset();
    state = tick.state;
    _stopTicker();
    await ref.read(activeSessionStoreProvider).clear();
    final notifications = ref.read(notificationServiceProvider);
    await _safely(notifications.clearRunning);
    await _safely(notifications.cancelPhaseEnd);
  }

  Future<void> skip() async {
    final tick = _engine.skip();
    state = tick.state;
    _stopTicker();
    await ref.read(activeSessionStoreProvider).clear();
    final notifications = ref.read(notificationServiceProvider);
    await _safely(notifications.clearRunning);
    await _safely(notifications.cancelPhaseEnd);
    final completion = tick.completion;
    if (completion != null) {
      await _handleCompletion(completion);
    }
  }

  Future<void> finishEarly() async {
    final tick = _engine.finishEarly();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return;
    _stopTicker();
    await ref.read(activeSessionStoreProvider).clear();
    final notifications = ref.read(notificationServiceProvider);
    await _safely(notifications.clearRunning);
    await _safely(notifications.cancelPhaseEnd);
    await _handleCompletion(completion);
  }

  Future<void> _persistRunning() async {
    final current = state;
    final deadline = current.deadlineAt;
    if (deadline == null) return;
    await ref.read(activeSessionStoreProvider).save(current);
    final notifications = ref.read(notificationServiceProvider);
    final nextPhase = advancePhase(
      phase: current.phase,
      completedWorkSessions: current.completedWorkSessions,
      sessionsBeforeLongBreak: _engine.config.sessionsBeforeLongBreak,
      counted: true,
    ).phase;
    await _safely(
      () => notifications.showRunning(
        phaseLabel: current.phase.label,
        deadlineAt: deadline,
      ),
    );
    await _safely(
      () => notifications.schedulePhaseEnd(
        at: deadline,
        title: _phaseEndTitle(current.phase),
        body: _nextPhaseHint(nextPhase),
      ),
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(tickInterval, (_) => unawaited(_onTick()));
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _replaceEngine(PhaseConfig config) {
    _stopTicker();
    _engine = PomodoroEngine(config: config, now: DateTime.now);
    state = _engine.state;
  }

  Future<void> _onTick() async {
    final tick = _engine.tick();
    state = tick.state;
    final completion = tick.completion;
    if (completion == null) return;
    _stopTicker();
    await ref.read(activeSessionStoreProvider).clear();
    final notifications = ref.read(notificationServiceProvider);
    await _safely(notifications.clearRunning);
    await _safely(notifications.cancelPhaseEnd);
    await _handleCompletion(completion);
  }

  Future<void> _handleCompletion(PhaseCompletion completion) async {
    final taskId = ref.read(currentTaskIdProvider);
    final sessionRepository = ref.read(sessionRepositoryProvider);
    await sessionRepository.record(completion, taskId: taskId);

    if (DateTime.now().difference(completion.endedAt) >
        const Duration(minutes: 1)) {
      ref.read(awaySummaryProvider.notifier).show(completion);
    }

    final chime = ref.read(chimePlayerProvider);
    final notifications = ref.read(notificationServiceProvider);
    await _safely(chime.play);
    await _safely(notifications.cancelPhaseEnd);
    await _safely(
      () => notifications.showPhaseEnd(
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
