import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/features/settings/about_providers.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/settings/widgets/about_dialog.dart';
import 'package:peng_pao_app/features/settings/widgets/duration_picker_sheet.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickDuration(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int current,
    required PhaseConfig Function(PhaseConfig config, int minutes) update,
  }) async {
    final minutes = await showDurationPickerSheet(
      context: context,
      title: title,
      initialMinutes: current,
    );
    if (minutes == null || !context.mounted) return;
    final config = ref.read(settingsProvider).config;
    await ref
        .read(settingsProvider.notifier)
        .updateConfig(update(config, minutes));
  }

  Future<void> _pickSessions(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required int current,
  }) async {
    final sessions = await showSessionsPickerSheet(
      context: context,
      title: title,
      initialSessions: current,
    );
    if (sessions == null || !context.mounted) return;
    final config = ref.read(settingsProvider).config;
    await ref
        .read(settingsProvider.notifier)
        .updateConfig(config.copyWith(sessionsBeforeLongBreak: sessions));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final config = settings.config;
    final controller = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleStyle = theme.textTheme.titleMedium;
    final version = ref.watch(appVersionProvider).when(
      data: (value) => value,
      loading: () => null,
      error: (_, _) => null,
    );
    final openLink = ref.watch(linkOpenerProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.settingsLanguage, style: titleStyle),
            const SizedBox(height: 8),
            SegmentedButton<AppLanguage>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: AppLanguage.en,
                  label: Text(l10n.settingsLanguageEnglish),
                ),
                ButtonSegment(
                  value: AppLanguage.km,
                  label: Text(l10n.settingsLanguageKhmer),
                ),
              ],
              selected: {settings.language},
              onSelectionChanged: (selection) =>
                  unawaited(controller.setLanguage(selection.first)),
            ),
            const SizedBox(height: 16),
            Text(l10n.settingsTheme, style: titleStyle),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.settingsThemeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.settingsThemeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.settingsThemeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  unawaited(controller.updateThemeMode(selection.first)),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsAutoStart),
              value: settings.autoStartNextPhase,
              onChanged: (value) =>
                  unawaited(controller.setAutoStartNextPhase(value)),
            ),
            const SizedBox(height: 16),
            Text(l10n.settingsDurations, style: titleStyle),
            const SizedBox(height: 4),
            _PickerRow(
              label: l10n.settingsWork,
              value: l10n.minutesValue(config.workMinutes),
              onTap: () => unawaited(
                _pickDuration(
                  context,
                  ref,
                  title: l10n.settingsWork,
                  current: config.workMinutes,
                  update: (config, minutes) =>
                      config.copyWith(workMinutes: minutes),
                ),
              ),
            ),
            _PickerRow(
              label: l10n.settingsShortBreak,
              value: l10n.minutesValue(config.shortBreakMinutes),
              onTap: () => unawaited(
                _pickDuration(
                  context,
                  ref,
                  title: l10n.settingsShortBreak,
                  current: config.shortBreakMinutes,
                  update: (config, minutes) =>
                      config.copyWith(shortBreakMinutes: minutes),
                ),
              ),
            ),
            _PickerRow(
              label: l10n.settingsLongBreak,
              value: l10n.minutesValue(config.longBreakMinutes),
              onTap: () => unawaited(
                _pickDuration(
                  context,
                  ref,
                  title: l10n.settingsLongBreak,
                  current: config.longBreakMinutes,
                  update: (config, minutes) =>
                      config.copyWith(longBreakMinutes: minutes),
                ),
              ),
            ),
            _PickerRow(
              label: l10n.settingsSessionsBeforeLongBreak,
              value: l10n.sessionsValue(config.sessionsBeforeLongBreak),
              onTap: () => unawaited(
                _pickSessions(
                  context,
                  ref,
                  title: l10n.settingsSessionsBeforeLongBreak,
                  current: config.sessionsBeforeLongBreak,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.settingsAbout),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(showAboutAppDialog(context)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.code),
              title: Text(l10n.settingsSourceCode),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => unawaited(
                openLink(Uri.parse('https://github.com/li-lay/peng-pao-app')),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => unawaited(controller.resetToDefaults()),
                child: Text(
                  l10n.settingsReset,
                  style: TextStyle(color: colorScheme.error),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/branding/icon.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.aboutLogoLabel,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (version != null)
              Text(
                '${l10n.brandSubtitle} - $version',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
