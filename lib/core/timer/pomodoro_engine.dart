import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';

class TimerTick {
  const TimerTick(this.state, {this.completion});

  final TimerState state;
  final PhaseCompletion? completion;
}

({PomodoroPhase phase, int completedWorkSessions}) advancePhase({
  required PomodoroPhase phase,
  required int completedWorkSessions,
  required int sessionsBeforeLongBreak,
  required bool counted,
}) {
  if (phase != PomodoroPhase.work) {
    return (phase: PomodoroPhase.work, completedWorkSessions: completedWorkSessions);
  }
  if (!counted) {
    return (
      phase: PomodoroPhase.shortBreak,
      completedWorkSessions: completedWorkSessions,
    );
  }
  if (completedWorkSessions + 1 >= sessionsBeforeLongBreak) {
    return (phase: PomodoroPhase.longBreak, completedWorkSessions: 0);
  }
  return (
    phase: PomodoroPhase.shortBreak,
    completedWorkSessions: completedWorkSessions + 1,
  );
}

class PomodoroEngine {
  PomodoroEngine({required PhaseConfig config, required DateTime Function() now})
    : _config = config,
      _now = now,
      _state = TimerState.idle(
        phase: PomodoroPhase.work,
        phaseLength: config.lengthOf(PomodoroPhase.work),
        completedWorkSessions: 0,
      );

  PomodoroEngine.restored({
    required PhaseConfig config,
    required DateTime Function() now,
    required TimerState snapshot,
  }) : _config = config,
       _now = now,
       _state = snapshot.status == TimerStatus.idle
           ? TimerState.idle(
               phase: snapshot.phase,
               phaseLength: config.lengthOf(snapshot.phase),
               completedWorkSessions: snapshot.completedWorkSessions,
             )
           : snapshot;

  final PhaseConfig _config;
  final DateTime Function() _now;
  TimerState _state;

  PhaseConfig get config => _config;
  TimerState get state => _state;

  TimerTick start() {
    switch (_state.status) {
      case TimerStatus.running:
        return TimerTick(_state);
      case TimerStatus.paused:
        return resume();
      case TimerStatus.idle:
        final now = _now();
        _state = TimerState(
          phase: _state.phase,
          status: TimerStatus.running,
          remaining: _state.phaseLength,
          phaseLength: _state.phaseLength,
          startedAt: now,
          deadlineAt: now.add(_state.phaseLength),
          completedWorkSessions: _state.completedWorkSessions,
        );
        return TimerTick(_state);
    }
  }

  TimerTick pause() {
    if (_state.status != TimerStatus.running) {
      return TimerTick(_state);
    }
    final now = _now();
    final deadline = _state.deadlineAt;
    final remaining = deadline == null
        ? _state.remaining
        : _clamp(deadline.difference(now), _state.phaseLength);
    _state = TimerState(
      phase: _state.phase,
      status: TimerStatus.paused,
      remaining: remaining,
      phaseLength: _state.phaseLength,
      startedAt: _state.startedAt,
      completedWorkSessions: _state.completedWorkSessions,
    );
    return TimerTick(_state);
  }

  TimerTick resume() {
    if (_state.status != TimerStatus.paused) {
      return TimerTick(_state);
    }
    final now = _now();
    _state = TimerState(
      phase: _state.phase,
      status: TimerStatus.running,
      remaining: _state.remaining,
      phaseLength: _state.phaseLength,
      startedAt: _state.startedAt,
      deadlineAt: now.add(_state.remaining),
      completedWorkSessions: _state.completedWorkSessions,
    );
    return TimerTick(_state);
  }

  TimerTick reset() {
    _state = TimerState.idle(
      phase: _state.phase,
      phaseLength: _state.phaseLength,
      completedWorkSessions: _state.completedWorkSessions,
    );
    return TimerTick(_state);
  }

  TimerTick skip() {
    final now = _now();
    final startedAt = _state.startedAt;
    final idle = _state.status == TimerStatus.idle || startedAt == null;
    final completion = PhaseCompletion(
      phase: _state.phase,
      startedAt: idle ? now : startedAt,
      endedAt: now,
      planned: _state.phaseLength,
      actual: idle
          ? Duration.zero
          : _clamp(now.difference(startedAt), _state.phaseLength),
      outcome: SessionOutcome.skipped,
    );
    return _complete(completion, counted: false);
  }

  TimerTick finishEarly() {
    if (_state.status == TimerStatus.idle) {
      return TimerTick(_state);
    }
    final now = _now();
    final startedAt = _state.startedAt;
    final actual = _state.status == TimerStatus.paused
        ? _clamp(_state.phaseLength - _state.remaining, _state.phaseLength)
        : _clamp(
            now.difference(startedAt ?? now),
            _state.phaseLength,
          );
    final completion = PhaseCompletion(
      phase: _state.phase,
      startedAt: startedAt ?? now,
      endedAt: now,
      planned: _state.phaseLength,
      actual: actual,
      outcome: SessionOutcome.completedEarly,
    );
    return _complete(completion, counted: true);
  }

  TimerTick tick() {
    if (_state.status != TimerStatus.running) {
      return TimerTick(_state);
    }
    final now = _now();
    final deadline = _state.deadlineAt;
    if (deadline != null && !now.isBefore(deadline)) {
      final completion = PhaseCompletion(
        phase: _state.phase,
        startedAt: _state.startedAt ?? deadline,
        endedAt: deadline,
        planned: _state.phaseLength,
        actual: _state.phaseLength,
        outcome: SessionOutcome.completed,
      );
      return _complete(completion, counted: true);
    }
    final remaining = deadline == null
        ? _state.remaining
        : _clamp(deadline.difference(now), _state.phaseLength);
    _state = TimerState(
      phase: _state.phase,
      status: TimerStatus.running,
      remaining: remaining,
      phaseLength: _state.phaseLength,
      startedAt: _state.startedAt,
      deadlineAt: _state.deadlineAt,
      completedWorkSessions: _state.completedWorkSessions,
    );
    return TimerTick(_state);
  }

  TimerTick _complete(PhaseCompletion completion, {required bool counted}) {
    final next = advancePhase(
      phase: completion.phase,
      completedWorkSessions: _state.completedWorkSessions,
      sessionsBeforeLongBreak: _config.sessionsBeforeLongBreak,
      counted: counted,
    );
    _state = TimerState.idle(
      phase: next.phase,
      phaseLength: _config.lengthOf(next.phase),
      completedWorkSessions: next.completedWorkSessions,
    );
    return TimerTick(_state, completion: completion);
  }

  static Duration _clamp(Duration value, Duration max) {
    if (value < Duration.zero) return Duration.zero;
    if (value > max) return max;
    return value;
  }
}
