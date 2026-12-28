import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/features/timer/timer_screen.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpTimer(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = const Size(320, 568),
  double textScale = 1.5,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(db),
    ],
  );
  addTearDown(container.dispose);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const TimerScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in const [Locale('en'), Locale('km')]) {
    testWidgets('wordmark renders in $locale at 320px and text scale 1.5', (
      tester,
    ) async {
      await _pumpTimer(tester, locale: locale);

      expect(find.text('ប៉េងប៉ោះ'), findsOneWidget);
      expect(find.text('Peng Pao'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final wordmark = tester.getTopLeft(find.text('ប៉េងប៉ោះ'));
      final subtitle = tester.getTopLeft(find.text('Peng Pao'));
      expect(subtitle.dy, greaterThan(wordmark.dy));
    });
  }

  testWidgets('wordmark uses titleLarge and bold weight', (
    tester,
  ) async {
    await _pumpTimer(tester, textScale: 1.0);

    final text = tester.widget<Text>(find.text('ប៉េងប៉ោះ'));
    final theme = Theme.of(tester.element(find.text('ប៉េងប៉ោះ')));
    expect(text.style?.fontSize, theme.textTheme.titleLarge?.fontSize);
    expect(text.style?.fontWeight, FontWeight.bold);
  });
}
