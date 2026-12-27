import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/app.dart';
import 'package:peng_pao_app/core/notifications/local_notification_service.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final notifications = LocalNotificationService(
    language: SettingsRepository(prefs).load().language,
  );
  await notifications.init();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const PengPaoApp(),
    ),
  );
}
