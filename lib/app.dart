import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/theme/app_theme.dart';
import 'package:peng_pao_app/core/widgets/phone_frame.dart';
import 'package:peng_pao_app/features/home/home_shell.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/l10n/delegates.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class PengPaoApp extends ConsumerWidget {
  const PengPaoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitleFull,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        ...kmFallbackLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(settings.language.name),
      home: const PhoneFrame(child: HomeShell()),
    );
  }
}
