import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/features/settings/about_providers.dart';
import 'package:peng_pao_app/features/settings/widgets/about_dialog.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';

Future<List<Uri>> _pumpDialog(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size? surfaceSize,
  double textScale = 1.0,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  if (textScale != 1.0) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  final opened = <Uri>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appVersionProvider.overrideWith((ref) async => '1.2.0'),
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAboutAppDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  testWidgets('shows the About me heading and developer, no logo or version', (
    tester,
  ) async {
    await _pumpDialog(tester);

    expect(find.text('About me'), findsOneWidget);
    expect(find.text('LILAY'), findsOneWidget);
    expect(find.textContaining('Peng Pao - '), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('shows the three developer link tiles', (tester) async {
    await _pumpDialog(tester);

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('li-lay'), findsOneWidget);
    expect(find.text('Telegram'), findsOneWidget);
    expect(find.text('@ImLiLay'), findsOneWidget);
    expect(find.text('Website'), findsOneWidget);
    expect(find.text('lilay.dev'), findsOneWidget);
  });

  testWidgets('each link opens the exact URI through the provider', (
    tester,
  ) async {
    final opened = await _pumpDialog(tester);

    await tester.tap(find.text('li-lay'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://github.com/li-lay')]);

    await tester.tap(find.text('@ImLiLay'));
    await tester.pumpAndSettle();
    expect(opened, [
      Uri.parse('https://github.com/li-lay'),
      Uri.parse('https://t.me/ImLiLay'),
    ]);

    await tester.tap(find.text('lilay.dev'));
    await tester.pumpAndSettle();
    expect(opened, [
      Uri.parse('https://github.com/li-lay'),
      Uri.parse('https://t.me/ImLiLay'),
      Uri.parse('https://lilay.dev'),
    ]);
  });

  testWidgets('Close dismisses the dialog', (tester) async {
    await _pumpDialog(tester);
    expect(find.byType(AboutAppDialog), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutAppDialog), findsNothing);
  });

  testWidgets('renders Khmer labels', (tester) async {
    await _pumpDialog(tester, locale: const Locale('km'));

    expect(find.text('អំពីខ្ញុំ'), findsOneWidget);
    expect(find.text('LILAY'), findsOneWidget);
    expect(find.text('គេហទំព័រ'), findsOneWidget);
    expect(find.text('បិទ'), findsOneWidget);
    expect(find.textContaining('Peng Pao - '), findsNothing);
  });

  testWidgets('fits 320px at 1.5 text scale in English and Khmer', (
    tester,
  ) async {
    await _pumpDialog(
      tester,
      surfaceSize: const Size(320, 640),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(AboutAppDialog), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    await _pumpDialog(
      tester,
      locale: const Locale('km'),
      surfaceSize: const Size(320, 640),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(AboutAppDialog), findsOneWidget);
  });
}
