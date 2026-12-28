import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/stats_summary.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/features/settings/settings_controller.dart';
import 'package:peng_pao_app/features/stats/stats_controller.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.statsClearConfirmTitle),
        content: Text(l10n.statsClearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.statsCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.statsClearConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(sessionRepositoryProvider).clearAll();
    if (!context.mounted) return;
    ref.read(sessionsRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appBarStats)),
      body: stats.when(
        data: (summary) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SummaryCards(summary: summary),
            const SizedBox(height: 16),
            _WeekChart(days: summary.last7Days),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => unawaited(_clearHistory(context, ref)),
                child: Text(l10n.statsClearHistory),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.statsRecentSessions,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const _RecentSessions(),
          ],
        ),
        loading: () => Center(
          child: Semantics(
            label: l10n.statsLoading,
            child: const CircularProgressIndicator(),
          ),
        ),
        error: (error, stackTrace) => Center(child: Text(l10n.statsError)),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = [
      _SummaryCard(
        title: l10n.statsToday,
        value:
            '${l10n.sessionsCount(summary.todayCompleted)} · '
            '${l10n.focusDuration(summary.todayFocus)}',
      ),
      _SummaryCard(
        title: l10n.statsLast7Days,
        value:
            '${l10n.sessionsCount(summary.weekCompleted)} · '
            '${l10n.focusDuration(summary.weekFocus)}',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 360;
        final cardWidth = wide
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends ConsumerWidget {
  const _WeekChart({required this.days});

  final List<DailyStat> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final maxCount = days.fold<int>(
      1,
      (current, stat) =>
          stat.completedSessions > current ? stat.completedSessions : current,
    );
    final locale = ref.watch(settingsProvider).language.name;
    final weekdayFormat = DateFormat.E(locale);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: maxCount.toDouble(),
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= days.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 4,
                      child: Text(weekdayFormat.format(days[index].day)),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => colorScheme.inverseSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                    BarTooltipItem(
                      l10n.sessionsCount(days[group.x].completedSessions),
                      TextStyle(color: colorScheme.onInverseSurface),
                    ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < days.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: days[i].completedSessions.toDouble(),
                      color: colorScheme.primary,
                      width: 14,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSessions extends ConsumerWidget {
  const _RecentSessions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recent = ref.watch(recentSessionsProvider);
    final locale = ref.watch(settingsProvider).language.name;

    return recent.when(
      data: (sessions) {
        if (sessions.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.statsNoSessions),
          );
        }
        final dateFormat = DateFormat('d MMM HH:mm', locale);
        return Column(
          children: [
            for (final session in sessions)
              _SessionRow(session: session, dateFormat: dateFormat),
          ],
        );
      },
      loading: () => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Semantics(
            label: l10n.statsLoading,
            child: const CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, stackTrace) => Text(l10n.statsSessionsError),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.dateFormat});

  final Session session;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actual = Duration(seconds: session.actualSeconds);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        '${l10n.phaseLabel(session.phase)} · '
        '${l10n.focusDuration(actual)} · '
        '${l10n.outcomeLabel(session.outcome)}',
      ),
      subtitle: Text(dateFormat.format(session.endedAt)),
    );
  }
}
