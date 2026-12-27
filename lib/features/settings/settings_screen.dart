import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _step(
    WidgetRef ref,
    int delta,
    PhaseConfig Function(PhaseConfig config, int delta) update,
  ) {
    final current = ref.read(settingsProvider).config;
    unawaited(
      ref.read(settingsProvider.notifier).updateConfig(update(current, delta)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final config = settings.config;
    final controller = ref.read(settingsProvider.notifier);
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
            const SizedBox(height: 24),
            Text(l10n.settingsDurations, style: titleStyle),
            const SizedBox(height: 4),
            _DurationRow(
              label: l10n.settingsWork,
              value: l10n.minutesValue(config.workMinutes),
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) =>
                    current.copyWith(workMinutes: current.workMinutes + step),
              ),
            ),
            _DurationRow(
              label: l10n.settingsShortBreak,
              value: l10n.minutesValue(config.shortBreakMinutes),
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) => current.copyWith(
                  shortBreakMinutes: current.shortBreakMinutes + step,
                ),
              ),
            ),
            _DurationRow(
              label: l10n.settingsLongBreak,
              value: l10n.minutesValue(config.longBreakMinutes),
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) => current.copyWith(
                  longBreakMinutes: current.longBreakMinutes + step,
                ),
              ),
            ),
            _DurationRow(
              label: l10n.settingsSessionsBeforeLongBreak,
              value: l10n.sessionsValue(config.sessionsBeforeLongBreak),
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) => current.copyWith(
                  sessionsBeforeLongBreak:
                      current.sessionsBeforeLongBreak + step,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => unawaited(controller.resetToDefaults()),
                child: Text(l10n.settingsReset),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationRow extends StatelessWidget {
  const _DurationRow({
    required this.label,
    required this.value,
    required this.onStep,
  });

  final String label;
  final String value;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(flex: 3, child: Text(label)),
        IconButton(
          tooltip: l10n.settingsDecreaseTooltip(label),
          icon: const Icon(Icons.remove),
          onPressed: () => onStep(-1),
        ),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.settingsIncreaseTooltip(label),
          icon: const Icon(Icons.add),
          onPressed: () => onStep(1),
        ),
      ],
    );
  }
}
