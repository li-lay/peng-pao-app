import 'package:drift/drift.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/stats_summary.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  Future<int> record(PhaseCompletion completion, {int? taskId}) async {
    final validTaskId = await _resolveTaskId(taskId);
    return _db.into(_db.sessions).insert(
      SessionsCompanion.insert(
        startedAt: completion.startedAt,
        endedAt: completion.endedAt,
        phase: completion.phase,
        plannedSeconds: completion.planned.inSeconds,
        actualSeconds: completion.actual.inSeconds,
        outcome: completion.outcome,
        taskId: Value(validTaskId),
      ),
    );
  }

  /// Drops a task reference that no longer exists so a deleted task can never
  /// trip the foreign-key constraint or fail a completed session insert.
  Future<int?> _resolveTaskId(int? taskId) async {
    if (taskId == null) return null;
    final task = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    return task == null ? null : taskId;
  }

  Stream<List<Session>> watchRecent({int limit = 50}) {
    return (_db.select(_db.sessions)
          ..orderBy([
            (s) => OrderingTerm.desc(s.endedAt),
            (s) => OrderingTerm.desc(s.id),
          ])
          ..limit(limit))
        .watch();
  }

  Future<StatsSummary> stats({required DateTime now}) async {
    final completedQuery = _db.select(_db.sessions)
      ..where(
        (s) =>
            s.phase.equalsValue(PomodoroPhase.work) &
            s.outcome.equalsValue(SessionOutcome.skipped).not(),
      );
    final completed = await completedQuery.get();
    final totalCountExpr = _db.sessions.id.count();
    final totalQuery = _db.selectOnly(_db.sessions)
      ..addColumns([totalCountExpr])
      ..where(
        _db.sessions.phase.equalsValue(PomodoroPhase.work) &
            _db.sessions.outcome.equalsValue(SessionOutcome.skipped).not(),
      );
    final totalRow = await totalQuery.getSingle();
    final totalCompleted = totalRow.read(totalCountExpr) ?? 0;

    final today = DateTime(now.year, now.month, now.day);
    final firstDay = DateTime(today.year, today.month, today.day - 6);
    final days = List.generate(
      7,
      (i) => DateTime(firstDay.year, firstDay.month, firstDay.day + i),
    );
    final counts = <DateTime, int>{for (final day in days) day: 0};
    final focus = <DateTime, int>{for (final day in days) day: 0};

    for (final session in completed) {
      final ended = session.endedAt;
      final day = DateTime(ended.year, ended.month, ended.day);
      if (counts.containsKey(day)) {
        counts[day] = counts[day]! + 1;
        focus[day] = focus[day]! + session.actualSeconds;
      }
    }

    return StatsSummary(
      totalCompleted: totalCompleted,
      last7Days: [
        for (final day in days)
          DailyStat(
            day: day,
            completedSessions: counts[day]!,
            focus: Duration(seconds: focus[day]!),
          ),
      ],
    );
  }

  Future<void> clearAll() => _db.delete(_db.sessions).go();
}
