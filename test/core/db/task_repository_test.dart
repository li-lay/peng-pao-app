import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/session_repository.dart';
import 'package:peng_pao_app/core/db/task_repository.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

void main() {
  late AppDatabase db;
  late TaskRepository tasks;
  late SessionRepository sessions;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    tasks = TaskRepository(db);
    sessions = SessionRepository(db);
  });
  tearDown(() => db.close());

  test('create, rename, setDone and watchAll order', () async {
    final b = await tasks.create('Write report');
    final a = await tasks.create('  Read chapter 4  ');
    expect((await tasks.watchAll().first).map((t) => t.title), ['Write report', 'Read chapter 4']);
    await tasks.rename(a, 'Read chapter 5');
    await tasks.setDone(b, done: true);
    final list = await tasks.watchAll().first;
    expect(list.first.title, 'Read chapter 5');       // not done first
    expect(list.last.isDone, isTrue);
    await expectLater(tasks.create('   '), throwsArgumentError);
  });

  test('deleting a task clears the session link but keeps the session', () async {
    final id = await tasks.create('Write report');
    await sessions.record(
      PhaseCompletion(
        phase: PomodoroPhase.work,
        startedAt: DateTime(2026, 3, 10, 9),
        endedAt: DateTime(2026, 3, 10, 9, 25),
        planned: const Duration(minutes: 25),
        actual: const Duration(minutes: 25),
        outcome: SessionOutcome.completed,
      ),
      taskId: id,
    );
    expect((await db.select(db.sessions).get()).single.taskId, id);
    await tasks.delete(id);
    final rows = await db.select(db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.taskId, isNull);
  });
}
