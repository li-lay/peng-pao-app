import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class PhaseCompletion {
  const PhaseCompletion({
    required this.phase,
    required this.startedAt,
    required this.endedAt,
    required this.planned,
    required this.actual,
    required this.outcome,
  });

  final PomodoroPhase phase;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration planned;
  final Duration actual;
  final SessionOutcome outcome;
}
