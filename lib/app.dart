import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/theme/app_theme.dart';
import 'package:peng_pao_app/core/widgets/phone_frame.dart';
import 'package:peng_pao_app/features/home/home_shell.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';

class PengPaoApp extends ConsumerWidget {
  const PengPaoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider).themeMode;
    return MaterialApp(
      title: 'Peng Pao',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const PhoneFrame(child: HomeShell()),
    );
  }
}
