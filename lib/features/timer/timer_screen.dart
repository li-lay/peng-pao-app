import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/format/duration_format.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/tasks/tasks_controller.dart';
import 'package:peng_pao_app/features/timer/timer_controller.dart';
import 'package:peng_pao_app/features/timer/widgets/progress_arc.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(timerControllerProvider);
    final config = ref.watch(settingsProvider).config;
    final awaySummary = ref.watch(awaySummaryProvider);
    final currentTask = _currentTask(ref);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _Wordmark(),
              const SizedBox(height: 8),
              if (awaySummary != null) ...[
                _AwayBanner(completion: awaySummary),
                const SizedBox(height: 12),
              ],
              _PhaseRow(state: state, config: config),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ProgressArc(
                        progress: state.progress,
                        phase: state.phase,
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: LayoutBuilder(
                            builder: (context, constraints) => FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: constraints.maxWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        formatClock(state.remaining),
                                        style: const TextStyle(
                                          fontSize: 64,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      context.l10n.phaseLabel(state.phase),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    if (currentTask != null) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        currentTask.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _Controls(state: state),
            ],
          ),
        ),
      ),
    );
  }

  Task? _currentTask(WidgetRef ref) {
    final taskId = ref.watch(currentTaskIdProvider);
    if (taskId == null) return null;
    final tasks = ref.watch(tasksProvider).value;
    if (tasks == null) return null;
    for (final task in tasks) {
      if (task.id == taskId) return task;
    }
    return null;
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.brandWordmark,
            maxLines: 1,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.brandSubtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _AwayBanner extends ConsumerWidget {
  const _AwayBanner({required this.completion});

  final PhaseCompletion completion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = _formatTimeOfDay(completion.endedAt);
    final message = l10n.awayBanner(
      l10n.phaseLabel(completion.phase),
      l10n.focusDuration(completion.planned),
      time,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            IconButton(
              tooltip: l10n.awayDismiss,
              icon: const Icon(Icons.close),
              onPressed: ref.read(awaySummaryProvider.notifier).dismiss,
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTimeOfDay(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.state, required this.config});

  final TimerState state;
  final PhaseConfig config;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phaseLabel = l10n.phaseLabel(state.phase);
    final cycle = state.phase == PomodoroPhase.work
        ? ' · ${l10n.cycleChip(state.completedWorkSessions + 1, config.sessionsBeforeLongBreak)}'
        : '';
    return Center(child: Chip(label: Text('$phaseLabel$cycle')));
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(timerControllerProvider.notifier);
    final idle = state.status == TimerStatus.idle;
    final label = switch (state.status) {
      TimerStatus.idle => l10n.timerStart,
      TimerStatus.running => l10n.timerPause,
      TimerStatus.paused => l10n.timerResume,
    };
    final semanticsLabel = switch (state.status) {
      TimerStatus.idle => l10n.semanticsStartTimer,
      TimerStatus.running => l10n.semanticsPauseTimer,
      TimerStatus.paused => l10n.semanticsResumeTimer,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.timerReset,
              icon: const Icon(Icons.restart_alt),
              onPressed: controller.reset,
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              excludeSemantics: true,
              label: semanticsLabel,
              onTap: () => _onPrimaryPressed(context, ref),
              child: FilledButton(
                onPressed: () => _onPrimaryPressed(context, ref),
                child: Text(label),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l10n.timerSkip,
              icon: const Icon(Icons.skip_next),
              onPressed: controller.skip,
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l10n.timerFinishEarly,
              icon: const Icon(Icons.flag_outlined),
              onPressed: idle ? null : controller.finishEarly,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onPrimaryPressed(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(timerControllerProvider.notifier);
    final status = ref.read(timerControllerProvider).status;
    switch (status) {
      case TimerStatus.idle:
        await _startSession(context, ref);
      case TimerStatus.running:
        await controller.pause();
      case TimerStatus.paused:
        await controller.resume();
    }
  }

  Future<void> _startSession(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsProvider);
    if (!settings.notificationsPrompted) {
      final allow = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final l10n = dialogContext.l10n;
          return AlertDialog(
            title: Text(l10n.rationaleTitle),
            content: Text(l10n.rationaleBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.rationaleNotNow),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.rationaleAllow),
              ),
            ],
          );
        },
      );
      if (allow == null) return;
      if (!context.mounted) return;
      if (allow) {
        await ref.read(notificationServiceProvider).ensurePermissions();
      }
      await ref.read(settingsProvider.notifier).markNotificationsPrompted();
    }
    await ref.read(timerControllerProvider.notifier).start();
  }
}
