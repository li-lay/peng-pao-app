import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class TimerState {
  const TimerState({
    required this.phase,
    required this.status,
    required this.remaining,
    required this.phaseLength,
    this.startedAt,
    this.deadlineAt,
    required this.completedWorkSessions,
  });

  const TimerState.idle({
    required this.phase,
    required this.phaseLength,
    required this.completedWorkSessions,
  }) : status = TimerStatus.idle,
       remaining = phaseLength,
       startedAt = null,
       deadlineAt = null;

  factory TimerState.fromJson(Map<String, Object?> json) {
    final phase = _phaseFromName(json['phase']) ?? PomodoroPhase.work;
    final phaseLength = Duration(
      microseconds: _intOr(json['phaseLengthMicros'], 0),
    );
    if (phaseLength <= Duration.zero) {
      return TimerState.idle(
        phase: phase,
        phaseLength: const Duration(minutes: 25),
        completedWorkSessions: _intOr(json['completedWorkSessions'], 0),
      );
    }
    return TimerState(
      phase: phase,
      status: _statusFromName(json['status']) ?? TimerStatus.idle,
      remaining: _clampDuration(
        Duration(microseconds: _intOr(json['remainingMicros'], 0)),
        phaseLength,
      ),
      phaseLength: phaseLength,
      startedAt: _dateTimeOrNull(json['startedAt']),
      deadlineAt: _dateTimeOrNull(json['deadlineAt']),
      completedWorkSessions: _intOr(json['completedWorkSessions'], 0),
    );
  }

  final PomodoroPhase phase;
  final TimerStatus status;
  final Duration remaining;
  final Duration phaseLength;
  final DateTime? startedAt;
  final DateTime? deadlineAt;
  final int completedWorkSessions;

  double get progress {
    if (status == TimerStatus.idle || phaseLength <= Duration.zero) {
      return 0;
    }
    final ratio =
        1 - remaining.inMicroseconds / phaseLength.inMicroseconds;
    return ratio.clamp(0, 1).toDouble();
  }

  TimerState copyWith({
    PomodoroPhase? phase,
    TimerStatus? status,
    Duration? remaining,
    Duration? phaseLength,
    DateTime? startedAt,
    DateTime? deadlineAt,
    int? completedWorkSessions,
  }) {
    return TimerState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      remaining: remaining ?? this.remaining,
      phaseLength: phaseLength ?? this.phaseLength,
      startedAt: startedAt ?? this.startedAt,
      deadlineAt: deadlineAt ?? this.deadlineAt,
      completedWorkSessions: completedWorkSessions ?? this.completedWorkSessions,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'phase': phase.name,
      'status': status.name,
      'remainingMicros': remaining.inMicroseconds,
      'phaseLengthMicros': phaseLength.inMicroseconds,
      'startedAt': startedAt?.toIso8601String(),
      'deadlineAt': deadlineAt?.toIso8601String(),
      'completedWorkSessions': completedWorkSessions,
    };
  }

  static int _intOr(Object? value, int fallback) =>
      value is int ? value : fallback;

  static Duration _clampDuration(Duration value, Duration max) {
    if (value < Duration.zero) return Duration.zero;
    if (value > max) return max;
    return value;
  }

  static PomodoroPhase? _phaseFromName(Object? value) {
    for (final phase in PomodoroPhase.values) {
      if (phase.name == value) return phase;
    }
    return null;
  }

  static TimerStatus? _statusFromName(Object? value) {
    for (final status in TimerStatus.values) {
      if (status.name == value) return status;
    }
    return null;
  }

  static DateTime? _dateTimeOrNull(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }
}
