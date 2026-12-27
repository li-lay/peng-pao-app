enum PomodoroPhase { work, shortBreak, longBreak }

extension PomodoroPhaseLabel on PomodoroPhase {
  String get label => switch (this) {
    PomodoroPhase.work => 'Focus',
    PomodoroPhase.shortBreak => 'Short break',
    PomodoroPhase.longBreak => 'Long break',
  };
}

enum SessionOutcome { completed, completedEarly, skipped }

extension SessionOutcomeLabel on SessionOutcome {
  String get label => switch (this) {
    SessionOutcome.completed => 'Completed',
    SessionOutcome.completedEarly => 'Completed early',
    SessionOutcome.skipped => 'Skipped',
  };
}

enum TimerStatus { idle, running, paused }
