import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class PhaseConfig {
  factory PhaseConfig({
    required int workMinutes,
    required int shortBreakMinutes,
    required int longBreakMinutes,
    required int sessionsBeforeLongBreak,
  }) {
    return PhaseConfig._(
      workMinutes: _clampMinutes(workMinutes),
      shortBreakMinutes: _clampMinutes(shortBreakMinutes),
      longBreakMinutes: _clampMinutes(longBreakMinutes),
      sessionsBeforeLongBreak: _clampSessions(sessionsBeforeLongBreak),
    );
  }

  factory PhaseConfig.fromJson(Map<String, Object?> json) {
    return PhaseConfig(
      workMinutes: _intOr(json['workMinutes'], defaults.workMinutes),
      shortBreakMinutes: _intOr(
        json['shortBreakMinutes'],
        defaults.shortBreakMinutes,
      ),
      longBreakMinutes: _intOr(
        json['longBreakMinutes'],
        defaults.longBreakMinutes,
      ),
      sessionsBeforeLongBreak: _intOr(
        json['sessionsBeforeLongBreak'],
        defaults.sessionsBeforeLongBreak,
      ),
    );
  }

  const PhaseConfig._({
    required this.workMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.sessionsBeforeLongBreak,
  });

  static const PhaseConfig defaults = PhaseConfig._(
    workMinutes: 25,
    shortBreakMinutes: 5,
    longBreakMinutes: 15,
    sessionsBeforeLongBreak: 4,
  );

  static const int minMinutes = 1;
  static const int maxMinutes = 180;
  static const int minSessionsBeforeLongBreak = 2;
  static const int maxSessionsBeforeLongBreak = 8;

  final int workMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;

  Duration lengthOf(PomodoroPhase phase) {
    final minutes = switch (phase) {
      PomodoroPhase.work => workMinutes,
      PomodoroPhase.shortBreak => shortBreakMinutes,
      PomodoroPhase.longBreak => longBreakMinutes,
    };
    return Duration(minutes: minutes);
  }

  PhaseConfig copyWith({
    int? workMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
  }) {
    return PhaseConfig(
      workMinutes: workMinutes ?? this.workMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      sessionsBeforeLongBreak:
          sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'workMinutes': workMinutes,
      'shortBreakMinutes': shortBreakMinutes,
      'longBreakMinutes': longBreakMinutes,
      'sessionsBeforeLongBreak': sessionsBeforeLongBreak,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is PhaseConfig &&
        other.workMinutes == workMinutes &&
        other.shortBreakMinutes == shortBreakMinutes &&
        other.longBreakMinutes == longBreakMinutes &&
        other.sessionsBeforeLongBreak == sessionsBeforeLongBreak;
  }

  @override
  int get hashCode => Object.hash(
    workMinutes,
    shortBreakMinutes,
    longBreakMinutes,
    sessionsBeforeLongBreak,
  );

  static int _clampMinutes(int value) =>
      value.clamp(minMinutes, maxMinutes);

  static int _clampSessions(int value) =>
      value.clamp(minSessionsBeforeLongBreak, maxSessionsBeforeLongBreak);

  static int _intOr(Object? value, int fallback) =>
      value is int ? value : fallback;
}
