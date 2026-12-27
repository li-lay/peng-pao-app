import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/providers.dart';

final tasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);
