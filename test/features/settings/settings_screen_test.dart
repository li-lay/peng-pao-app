import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/settings/settings_screen.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container({Map<String, Object> initial = const {}}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _pumpSettings(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resetToDefaults keeps notifications, language and auto-start', () async {
    final container = await _container();
    final notifier = container.read(settingsProvider.notifier);
    await notifier.markNotificationsPrompted();
    await notifier.setLanguage(AppLanguage.km);
    await notifier.setAutoStartNextPhase(true);
    await notifier.updateThemeMode(ThemeMode.dark);
    await notifier.updateConfig(
      PhaseConfig.defaults.copyWith(
        workMinutes: 50,
        shortBreakMinutes: 10,
        longBreakMinutes: 20,
        sessionsBeforeLongBreak: 3,
      ),
    );

    await notifier.resetToDefaults();

    final settings = container.read(settingsProvider);
    expect(settings.config, PhaseConfig.defaults);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.notificationsPrompted, isTrue);
    expect(settings.language, AppLanguage.km);
    expect(settings.autoStartNextPhase, isTrue);
  });

  testWidgets('language segments and auto-start switch update settings', (
    tester,
  ) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.tap(find.text('ខ្មែរ'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).language, AppLanguage.km);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).autoStartNextPhase, isTrue);
  });

  testWidgets('theme segments update themeMode', (tester) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
  });

  testWidgets('duration picker cancels without changing the value', (
    tester,
  ) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.byType(cupertino.CupertinoTimerPicker), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      container.read(settingsProvider).config.workMinutes,
      PhaseConfig.defaults.workMinutes,
    );
  });

  testWidgets('duration picker Done saves the wheel value', (tester) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView).last,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final minutes = container.read(settingsProvider).config.workMinutes;
    expect(minutes, isNot(PhaseConfig.defaults.workMinutes));
    expect(minutes, inInclusiveRange(1, 180));
  });

  testWidgets('sessions picker Done saves a value within 2..8', (tester) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Sessions before long break'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final sessions = container
        .read(settingsProvider)
        .config
        .sessionsBeforeLongBreak;
    expect(sessions, inInclusiveRange(2, 8));
  });

  testWidgets('settings layout fits 320px at 1.5 text scale', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = await _container();
    await _pumpSettings(tester, container);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Sessions before long break'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sessions before long break'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
