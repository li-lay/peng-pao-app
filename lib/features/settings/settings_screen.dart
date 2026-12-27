import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';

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
    final settings = ref.watch(settingsProvider);
    final config = settings.config;
    final controller = ref.read(settingsProvider.notifier);
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Theme', style: titleStyle),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) =>
                  unawaited(controller.updateThemeMode(selection.first)),
            ),
            const SizedBox(height: 24),
            Text('Durations', style: titleStyle),
            const SizedBox(height: 4),
            _DurationRow(
              label: 'Work',
              value: '${config.workMinutes} min',
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) =>
                    current.copyWith(workMinutes: current.workMinutes + step),
              ),
            ),
            _DurationRow(
              label: 'Short break',
              value: '${config.shortBreakMinutes} min',
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) => current.copyWith(
                  shortBreakMinutes: current.shortBreakMinutes + step,
                ),
              ),
            ),
            _DurationRow(
              label: 'Long break',
              value: '${config.longBreakMinutes} min',
              onStep: (delta) => _step(
                ref,
                delta,
                (current, step) => current.copyWith(
                  longBreakMinutes: current.longBreakMinutes + step,
                ),
              ),
            ),
            _DurationRow(
              label: 'Sessions before long break',
              value: '${config.sessionsBeforeLongBreak} sessions',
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
                child: const Text('Reset to defaults'),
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
    return Row(
      children: [
        Expanded(flex: 3, child: Text(label)),
        IconButton(
          tooltip: 'Decrease $label',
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
          tooltip: 'Increase $label',
          icon: const Icon(Icons.add),
          onPressed: () => onStep(1),
        ),
      ],
    );
  }
}
