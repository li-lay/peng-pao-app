import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/settings/settings_repository.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/features/settings/about_providers.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/settings/settings_screen.dart';
import 'package:peng_pao_app/features/settings/widgets/about_dialog.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container({
  Map<String, Object> initial = const {},
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appVersionProvider.overrideWith((ref) async => '1.2.0'),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _pumpSettings(
  WidgetTester tester,
  ProviderContainer container, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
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
    final container = await _container(
      initial: const {
        SettingsRepository.storageKey: '{"language":"en"}',
      },
    );
    await _pumpSettings(tester, container);
    expect(container.read(settingsProvider).language, AppLanguage.en);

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

    await tester.drag(
      find.byType(ListWheelScrollView).last,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final config = container.read(settingsProvider).config;
    expect(config.workMinutes, PhaseConfig.defaults.workMinutes);
    expect(config.shortBreakMinutes, PhaseConfig.defaults.shortBreakMinutes);
    expect(config.longBreakMinutes, PhaseConfig.defaults.longBreakMinutes);
    expect(
      config.sessionsBeforeLongBreak,
      PhaseConfig.defaults.sessionsBeforeLongBreak,
    );
    expect(find.byType(cupertino.CupertinoTimerPicker), findsNothing);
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

  testWidgets('sessions picker Done saves the wheel value only', (
    tester,
  ) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.tap(find.text('Sessions before long break'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListWheelScrollView), const Offset(0, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final config = container.read(settingsProvider).config;
    expect(
      config.sessionsBeforeLongBreak,
      isNot(PhaseConfig.defaults.sessionsBeforeLongBreak),
    );
    expect(config.sessionsBeforeLongBreak, 2);
    expect(config.workMinutes, PhaseConfig.defaults.workMinutes);
    expect(config.shortBreakMinutes, PhaseConfig.defaults.shortBreakMinutes);
    expect(config.longBreakMinutes, PhaseConfig.defaults.longBreakMinutes);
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

  testWidgets('About me row opens the About me dialog', (tester) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.scrollUntilVisible(
      find.text('About me'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('About me'));
    await tester.pumpAndSettle();

    expect(find.byType(AboutAppDialog), findsOneWidget);
    expect(find.text('LILAY'), findsOneWidget);
  });

  testWidgets('Source code row opens the repository link', (tester) async {
    final opened = <Uri>[];
    final container = await _container(
      overrides: [
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    await _pumpSettings(tester, container);

    await tester.scrollUntilVisible(
      find.text('Source code'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Source code'));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse('https://github.com/li-lay/peng-pao-app')]);
  });

  testWidgets('Reset to defaults text uses the theme error colour', (
    tester,
  ) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.scrollUntilVisible(
      find.text('Reset to defaults'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final resetText = tester.widget<Text>(find.text('Reset to defaults'));
    final context = tester.element(find.text('Reset to defaults'));
    expect(resetText.style?.color, Theme.of(context).colorScheme.error);
  });

  testWidgets('logo and version render at the bottom of settings', (
    tester,
  ) async {
    final container = await _container();
    await _pumpSettings(tester, container);

    await tester.scrollUntilVisible(
      find.text('Peng Pao - 1.2.0'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Peng Pao - 1.2.0'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as AssetImage;
    expect(provider.assetName, 'assets/branding/icon.png');
    expect(image.width, 88);
    expect(image.height, 88);
    expect(image.semanticLabel, 'Peng Pao app logo');
  });

  testWidgets('Khmer settings fit 320px at 1.5 text scale with duration sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = await _container();
    await _pumpSettings(tester, container, locale: const Locale('km'));
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('ការងារ'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ការងារ'));
    await tester.pumpAndSettle();
    expect(find.byType(cupertino.CupertinoTimerPicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
