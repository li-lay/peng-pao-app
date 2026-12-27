class DailyStat {
  const DailyStat({
    required this.day,
    required this.completedSessions,
    required this.focus,
  });

  final DateTime day;
  final int completedSessions;
  final Duration focus;
}

class StatsSummary {
  const StatsSummary({required this.totalCompleted, required this.last7Days});

  final int totalCompleted;
  final List<DailyStat> last7Days;

  int get todayCompleted => last7Days.isEmpty ? 0 : last7Days.last.completedSessions;

  Duration get todayFocus => last7Days.isEmpty ? Duration.zero : last7Days.last.focus;

  int get weekCompleted =>
      last7Days.fold(0, (sum, stat) => sum + stat.completedSessions);

  Duration get weekFocus =>
      last7Days.fold(Duration.zero, (sum, stat) => sum + stat.focus);
}
