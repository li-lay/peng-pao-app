enum PomodoroPhase { work, shortBreak, longBreak }

extension PomodoroPhaseLabel on PomodoroPhase {
  String get label => switch (this) {
    PomodoroPhase.work => 'Focus',
    PomodoroPhase.shortBreak => 'Short break',
    PomodoroPhase.longBreak => 'Long break',
  };
}

enum SessionOutcome { completed, completedEarly, skipped }

enum TimerStatus { idle, running, paused }
