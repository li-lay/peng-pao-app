import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/session_repository.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

PhaseCompletion _c(
  PomodoroPhase phase,
  DateTime ended,
  Duration actual,
  SessionOutcome outcome,
) => PhaseCompletion(
  phase: phase,
  startedAt: ended.subtract(actual),
  endedAt: ended,
  planned: const Duration(minutes: 25),
  actual: actual,
  outcome: outcome,
);

void main() {
  late AppDatabase db;
  late SessionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SessionRepository(db);
  });
  tearDown(() => db.close());

  test('stats counts completed work sessions for today and the last 7 days', () async {
    final now = DateTime(2026, 3, 10, 18);
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 10, 9, 25), const Duration(minutes: 25), SessionOutcome.completed));
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 10, 10, 25), const Duration(minutes: 25), SessionOutcome.completedEarly));
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 10, 10, 40), const Duration(minutes: 5), SessionOutcome.skipped));
    await repo.record(_c(PomodoroPhase.shortBreak, DateTime(2026, 3, 10, 10, 45), const Duration(minutes: 5), SessionOutcome.completed));
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 5, 9, 25), const Duration(minutes: 25), SessionOutcome.completed));
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 1, 9, 25), const Duration(minutes: 25), SessionOutcome.completed));

    final s = await repo.stats(now: now);
    expect(s.last7Days, hasLength(7));
    expect(s.last7Days.first.day, DateTime(2026, 3, 4));
    expect(s.last7Days.last.day, DateTime(2026, 3, 10));
    expect(s.todayCompleted, 2);
    expect(s.todayFocus, const Duration(minutes: 50));
    expect(s.weekCompleted, 3);
    expect(s.weekFocus, const Duration(minutes: 75));
    expect(s.totalCompleted, 4);
  });

  test('clearAll empties sessions and keeps tasks', () async {
    await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 10, 9, 25), const Duration(minutes: 25), SessionOutcome.completed));
    await repo.clearAll();
    final s = await repo.stats(now: DateTime(2026, 3, 10, 18));
    expect(s.totalCompleted, 0);
    expect(await db.select(db.sessions).get(), isEmpty);
  });

  test('record drops a task id that no longer exists', () async {
    await repo.record(
      _c(
        PomodoroPhase.work,
        DateTime(2026, 3, 10, 9, 25),
        const Duration(minutes: 25),
        SessionOutcome.completed,
      ),
      taskId: 999,
    );
    final rows = await db.select(db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.taskId, isNull);
  });

  test('record keeps an existing task id', () async {
    final taskId = await db.into(db.tasks).insert(
      TasksCompanion.insert(
        title: 'Write tests',
        createdAt: DateTime(2026, 3, 10, 8),
      ),
    );
    await repo.record(
      _c(
        PomodoroPhase.work,
        DateTime(2026, 3, 10, 9, 25),
        const Duration(minutes: 25),
        SessionOutcome.completed,
      ),
      taskId: taskId,
    );
    final rows = await db.select(db.sessions).get();
    expect(rows.single.taskId, taskId);
  });

  test('watchRecent returns newest first and respects the limit', () async {
    for (var i = 0; i < 3; i++) {
      await repo.record(_c(PomodoroPhase.work, DateTime(2026, 3, 10, 9 + i), const Duration(minutes: 25), SessionOutcome.completed));
    }
    final recent = await repo.watchRecent(limit: 2).first;
    expect(recent, hasLength(2));
    expect(recent.first.endedAt, DateTime(2026, 3, 10, 11));
  });
}
