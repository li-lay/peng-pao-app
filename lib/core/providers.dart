import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peng_pao_app/core/audio/chime_player.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/session_repository.dart';
import 'package:peng_pao_app/core/db/task_repository.dart';
import 'package:peng_pao_app/core/notifications/notification_service.dart';
import 'package:peng_pao_app/core/settings/settings_repository.dart';
import 'package:peng_pao_app/core/timer/active_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main'),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError('override in main'),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

final activeSessionStoreProvider = Provider<ActiveSessionStore>(
  (ref) => ActiveSessionStore(ref.watch(sharedPreferencesProvider)),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(databaseProvider)),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(ref.watch(databaseProvider)),
);

final chimePlayerProvider = Provider<ChimePlayer>((ref) {
  final chime = ChimePlayer();
  ref.onDispose(() => unawaited(chime.dispose()));
  return chime;
});
