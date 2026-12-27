import 'package:drift/drift.dart';
import 'package:peng_pao_app/core/db/app_database.dart';

class TaskRepository {
  TaskRepository(this._db);

  final AppDatabase _db;

  Stream<List<Task>> watchAll() {
    return (_db.select(_db.tasks)..orderBy([
          (t) => OrderingTerm.asc(t.isDone),
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]))
        .watch();
  }

  Future<int> create(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    return _db.into(_db.tasks).insert(
      TasksCompanion.insert(title: trimmed, createdAt: DateTime.now()),
    );
  }

  Future<void> rename(int id, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'must not be empty');
    }
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(title: Value(trimmed)),
    );
  }

  Future<void> setDone(int id, {required bool done}) {
    return (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(isDone: Value(done)),
    );
  }

  Future<void> delete(int id) {
    return (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  }
}
