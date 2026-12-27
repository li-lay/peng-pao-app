import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/stats_summary.dart';
import 'package:peng_pao_app/core/providers.dart';

final sessionsRevisionProvider =
    NotifierProvider<SessionsRevisionController, int>(
      SessionsRevisionController.new,
    );

class SessionsRevisionController extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final statsProvider = FutureProvider<StatsSummary>((ref) {
  ref.watch(sessionsRevisionProvider);
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.stats(now: DateTime.now());
});

final recentSessionsProvider = StreamProvider<List<Session>>(
  (ref) => ref.watch(sessionRepositoryProvider).watchRecent(),
);
