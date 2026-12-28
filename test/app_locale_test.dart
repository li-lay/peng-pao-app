import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/app.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/notifications/notification_service.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/features/home/home_shell.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotifications implements NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> ensurePermissions() async => true;

  @override
  Future<void> showRunning({
    required String title,
    required String body,
    required DateTime deadlineAt,
  }) async {}

  @override
  Future<void> clearRunning() async {}

  @override
  Future<void> schedulePhaseEnd({
    required PomodoroPhase phase,
    required DateTime at,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> showPhaseEnd({
    required PomodoroPhase phase,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelPhaseEnd() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boots in Khmer and switching to English re-localises the app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(_NoopNotifications()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PengPaoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).language, AppLanguage.km);
    expect(find.text('កំណត់ម៉ោង'), findsOneWidget);
    expect(find.text('ការកំណត់'), findsWidgets);
    expect(find.text('Timer'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      app.onGenerateTitle!(tester.element(find.byType(HomeShell))),
      'ប៉េងប៉ោះ · Peng Pao',
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).language, AppLanguage.en);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('កំណត់ម៉ោង'), findsNothing);
    expect(
      app.onGenerateTitle!(tester.element(find.byType(HomeShell))),
      'ប៉េងប៉ោះ · Peng Pao',
    );
    expect(tester.takeException(), isNull);
  });
}
