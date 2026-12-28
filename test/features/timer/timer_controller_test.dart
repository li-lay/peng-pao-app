import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/audio/chime_player.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/db/session_repository.dart';
import 'package:peng_pao_app/core/notifications/notification_service.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/settings_repository.dart';
import 'package:peng_pao_app/core/timer/active_session_store.dart';
import 'package:peng_pao_app/core/timer/phase_completion.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:peng_pao_app/features/stats/stats_controller.dart';
import 'package:peng_pao_app/features/timer/timer_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingNotifications implements NotificationService {
  final List<String> calls = [];
  final List<int> scheduledIds = [];
  final List<int> shownIds = [];
  String? runningTitle;
  String? runningBody;
  String? scheduledTitle;
  String? scheduledBody;
  String? phaseEndTitle;
  String? phaseEndBody;

  @override
  Future<void> init() async {}

  @override
  Future<bool> ensurePermissions() async => true;

  @override
  Future<void> showRunning({
    required String title,
    required String body,
    required DateTime deadlineAt,
  }) async {
    calls.add('showRunning');
    runningTitle = title;
    runningBody = body;
  }

  @override
  Future<void> clearRunning() async {
    calls.add('clearRunning');
  }

  @override
  Future<void> schedulePhaseEnd({
    required PomodoroPhase phase,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    calls.add('schedulePhaseEnd');
    scheduledIds.add(NotificationIds.phaseEndFor(phase));
    scheduledTitle = title;
    scheduledBody = body;
  }

  @override
  Future<void> showPhaseEnd({
    required PomodoroPhase phase,
    required String title,
    required String body,
  }) async {
    calls.add('showPhaseEnd');
    shownIds.add(NotificationIds.phaseEndFor(phase));
    phaseEndTitle = title;
    phaseEndBody = body;
  }

  @override
  Future<void> cancelPhaseEnd() async {
    calls.add('cancelPhaseEnd');
  }
}

class _FakeChime implements ChimePlayer {
  int playCount = 0;

  @override
  Future<void> play() async {
    playCount++;
  }

  @override
  Future<void> dispose() async {}
}

class _FailingSessionRepository extends SessionRepository {
  _FailingSessionRepository(super.db);

  @override
  Future<int> record(PhaseCompletion completion, {int? taskId}) async {
    throw StateError('insert failed');
  }
}

class _ControlledSessionRepository extends SessionRepository {
  _ControlledSessionRepository(super.db);

  final Completer<void> started = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<int> record(PhaseCompletion completion, {int? taskId}) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    return super.record(completion, taskId: taskId);
  }
}

TimerState _runningSnapshot({
  required Duration untilDeadline,
  PomodoroPhase phase = PomodoroPhase.work,
}) {
  final now = DateTime.now();
  final phaseLength = phase == PomodoroPhase.work
      ? const Duration(minutes: 25)
      : const Duration(minutes: 5);
  return TimerState(
    phase: phase,
    status: TimerStatus.running,
    remaining: phaseLength,
    phaseLength: phaseLength,
    startedAt: now.subtract(const Duration(minutes: 5)),
    deadlineAt: now.add(untilDeadline),
    completedWorkSessions: 0,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<
    ({
      ProviderContainer container,
      AppDatabase db,
      _RecordingNotifications notifications,
      _FakeChime chime,
      ActiveSessionStore store,
    })
  >
  harness({
    required TimerState snapshot,
    SessionRepository Function(AppDatabase db)? repository,
    Map<String, Object> initialPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    final store = ActiveSessionStore(prefs);
    await store.save(snapshot);
    final notifications = _RecordingNotifications();
    final chime = _FakeChime();
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notifications),
        databaseProvider.overrideWithValue(db),
        chimePlayerProvider.overrideWithValue(chime),
        if (repository != null)
          sessionRepositoryProvider.overrideWithValue(repository(db)),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    return (
      container: container,
      db: db,
      notifications: notifications,
      chime: chime,
      store: store,
    );
  }

  test(
    'overdue pause completes naturally without a duplicate alert or chime',
    () async {
      final h = await harness(
        snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
      );
      final controller = h.container.read(timerControllerProvider.notifier);
      await controller.pause();

      final state = h.container.read(timerControllerProvider);
      expect(state.status, TimerStatus.idle);
      expect(state.phase, PomodoroPhase.shortBreak);
      expect(state.completedWorkSessions, 1);
      expect(h.notifications.calls, isNot(contains('showPhaseEnd')));
      expect(h.notifications.calls, isNot(contains('cancelPhaseEnd')));
      expect(h.chime.playCount, 0);
      expect(await h.db.select(h.db.sessions).get(), hasLength(1));
      final persisted = h.store.load()!;
      expect(persisted.status, TimerStatus.idle);
      expect(persisted.phase, PomodoroPhase.shortBreak);
      expect(persisted.completedWorkSessions, 1);
    },
  );

  test('overdue skip completes naturally instead of skipping', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.skip();

    final rows = await h.db.select(h.db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, SessionOutcome.completed);
    expect(rows.single.phase, PomodoroPhase.work);
    expect(h.container.read(timerControllerProvider).phase, PomodoroPhase.shortBreak);
    expect(h.chime.playCount, 0);
  });

  test('overdue finishEarly completes naturally instead of finishing early', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.finishEarly();

    final rows = await h.db.select(h.db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, SessionOutcome.completed);
    expect(h.container.read(timerControllerProvider).phase, PomodoroPhase.shortBreak);
  });

  test('early skip cancels the pending alert before showing and chimes', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.skip();

    final calls = h.notifications.calls;
    expect(calls, contains('cancelPhaseEnd'));
    expect(calls, contains('showPhaseEnd'));
    expect(calls.indexOf('cancelPhaseEnd'), lessThan(calls.indexOf('showPhaseEnd')));
    expect(h.notifications.shownIds, [
      NotificationIds.phaseEndFor(PomodoroPhase.work),
    ]);
    expect(h.chime.playCount, 1);
    final rows = await h.db.select(h.db.sessions).get();
    expect(rows.single.outcome, SessionOutcome.skipped);
    final persisted = h.store.load()!;
    expect(persisted.status, TimerStatus.idle);
    expect(persisted.phase, PomodoroPhase.shortBreak);
  });

  test('a failed session insert still runs completion cleanup', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
      repository: _FailingSessionRepository.new,
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await expectLater(controller.skip(), completes);

    expect(h.container.read(timerControllerProvider).status, TimerStatus.idle);
    expect(h.notifications.calls, contains('showPhaseEnd'));
    expect(h.chime.playCount, 1);
    expect(h.container.read(sessionsRevisionProvider), 1);
    final persisted = h.store.load()!;
    expect(persisted.status, TimerStatus.idle);
    expect(persisted.phase, PomodoroPhase.shortBreak);
  });

  test('notification titles and bodies follow the selected language', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
      initialPrefs: const {
        SettingsRepository.storageKey: '{"language":"km"}',
      },
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.skip();

    expect(h.notifications.phaseEndTitle, 'ការផ្តោតអារម្មណ៍បានបញ្ចប់');
    expect(h.notifications.phaseEndBody, 'ដល់ពេលសម្រាកខ្លី។');
  });

  test('running notification title and body are localised in English', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
      initialPrefs: const {
        SettingsRepository.storageKey: '{"language":"en"}',
      },
    );
    await h.container.read(timerControllerProvider.notifier).resume();
    // resume() keeps the phase running and refreshes the ongoing notification.
    expect(h.notifications.runningTitle, 'Focus running');
    expect(h.notifications.runningBody, startsWith('Ends at '));
    expect(h.notifications.scheduledTitle, 'Focus finished');
    expect(h.notifications.scheduledBody, 'Time for a short break.');
  });

  test(
    'auto-start on: natural work completion starts the short break and records once',
    () async {
      final h = await harness(
        snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
        initialPrefs: const {
          SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
        },
      );
      final controller = h.container.read(timerControllerProvider.notifier);
      await controller.pause();

      final state = h.container.read(timerControllerProvider);
      expect(state.status, TimerStatus.running);
      expect(state.phase, PomodoroPhase.shortBreak);
      expect(state.completedWorkSessions, 1);
      final rows = await h.db.select(h.db.sessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.outcome, SessionOutcome.completed);
      expect(rows.single.phase, PomodoroPhase.work);
      final persisted = h.store.load()!;
      expect(persisted.status, TimerStatus.running);
      expect(persisted.phase, PomodoroPhase.shortBreak);
      expect(h.notifications.calls, contains('showRunning'));
      expect(h.notifications.calls, contains('schedulePhaseEnd'));
    },
  );

  test(
    'auto-start off: natural work completion stays idle in the short break',
    () async {
      final h = await harness(
        snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
      );
      final controller = h.container.read(timerControllerProvider.notifier);
      await controller.pause();

      final state = h.container.read(timerControllerProvider);
      expect(state.status, TimerStatus.idle);
      expect(state.phase, PomodoroPhase.shortBreak);
      expect(state.completedWorkSessions, 1);
      expect(await h.db.select(h.db.sessions).get(), hasLength(1));
      expect(h.notifications.calls, isNot(contains('showRunning')));
    },
  );

  test('auto-start on: skip stays idle and never auto-starts', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
      initialPrefs: const {
        SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
      },
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.skip();

    final state = h.container.read(timerControllerProvider);
    expect(state.status, TimerStatus.idle);
    expect(state.phase, PomodoroPhase.shortBreak);
    expect(state.completedWorkSessions, 0);
    final rows = await h.db.select(h.db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, SessionOutcome.skipped);
    expect(h.notifications.calls, isNot(contains('showRunning')));
    expect(h.store.load()!.status, TimerStatus.idle);
  });

  test('auto-start on: finishEarly stays idle and never auto-starts', () async {
    final h = await harness(
      snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
      initialPrefs: const {
        SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
      },
    );
    final controller = h.container.read(timerControllerProvider.notifier);
    await controller.finishEarly();

    final state = h.container.read(timerControllerProvider);
    expect(state.status, TimerStatus.idle);
    expect(state.phase, PomodoroPhase.shortBreak);
    expect(state.completedWorkSessions, 1);
    final rows = await h.db.select(h.db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, SessionOutcome.completedEarly);
    expect(rows.single.phase, PomodoroPhase.work);
    expect(h.notifications.calls, isNot(contains('showRunning')));
    expect(h.notifications.shownIds, [
      NotificationIds.phaseEndFor(PomodoroPhase.work),
    ]);
    expect(h.store.load()!.status, TimerStatus.idle);
  });

  test(
    'auto-start chain schedules work-end and break-end alerts under distinct ids',
    () async {
      final h = await harness(
        snapshot: _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
        initialPrefs: const {
          SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
        },
      );
      final controller = h.container.read(timerControllerProvider.notifier);
      // While the overdue work phase is still active, persisting it schedules
      // the work-end alert (1002).
      await controller.resume();
      expect(h.notifications.scheduledIds, [
        NotificationIds.phaseEndFor(PomodoroPhase.work),
      ]);
      // Completing the work phase naturally auto-starts the break, which
      // schedules the break-end alert (1003) without replacing 1002's id.
      await controller.pause();

      final state = h.container.read(timerControllerProvider);
      expect(state.status, TimerStatus.running);
      expect(state.phase, PomodoroPhase.shortBreak);
      expect(h.notifications.scheduledIds, [
        NotificationIds.phaseEndFor(PomodoroPhase.work),
        NotificationIds.phaseEndFor(PomodoroPhase.shortBreak),
      ]);
      expect(
        NotificationIds.phaseEndFor(PomodoroPhase.work),
        isNot(NotificationIds.phaseEndFor(PomodoroPhase.shortBreak)),
      );
      expect(NotificationIds.phaseEndFor(PomodoroPhase.work), 1002);
      expect(NotificationIds.phaseEndFor(PomodoroPhase.shortBreak), 1003);
      expect(NotificationIds.phaseEndFor(PomodoroPhase.longBreak), 1003);
    },
  );

  test(
    'auto-start on: natural break completion starts the next work phase',
    () async {
      final h = await harness(
        snapshot: _runningSnapshot(
          untilDeadline: const Duration(minutes: -5),
          phase: PomodoroPhase.shortBreak,
        ),
        initialPrefs: const {
          SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
        },
      );
      final controller = h.container.read(timerControllerProvider.notifier);
      await controller.pause();

      final state = h.container.read(timerControllerProvider);
      expect(state.status, TimerStatus.running);
      expect(state.phase, PomodoroPhase.work);
      expect(state.completedWorkSessions, 0);
      final rows = await h.db.select(h.db.sessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.outcome, SessionOutcome.completed);
      expect(rows.single.phase, PomodoroPhase.shortBreak);
      final persisted = h.store.load()!;
      expect(persisted.status, TimerStatus.running);
      expect(persisted.phase, PomodoroPhase.work);
    },
  );

  test('auto-start on: ticker-driven natural completion starts the next phase', () async {
    final h = await harness(
      snapshot: _runningSnapshot(
        untilDeadline: const Duration(milliseconds: 50),
      ),
      initialPrefs: const {
        SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
      },
    );

    final deadline = DateTime.now().add(const Duration(seconds: 3));
    TimerState state = h.container.read(timerControllerProvider);
    while (DateTime.now().isBefore(deadline)) {
      state = h.container.read(timerControllerProvider);
      if (state.phase == PomodoroPhase.shortBreak &&
          state.status == TimerStatus.running) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }

    expect(state.status, TimerStatus.running);
    expect(state.phase, PomodoroPhase.shortBreak);
    expect(state.completedWorkSessions, 1);
    final rows = await h.db.select(h.db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.outcome, SessionOutcome.completed);
    expect(rows.single.phase, PomodoroPhase.work);
    final persisted = h.store.load()!;
    expect(persisted.status, TimerStatus.running);
    expect(persisted.phase, PomodoroPhase.shortBreak);
  });

  test(
    'auto-start on: user action during a natural completion awaits is not clobbered',
    () async {
      SharedPreferences.setMockInitialValues({
        SettingsRepository.storageKey: '{"autoStartNextPhase":true}',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = ActiveSessionStore(prefs);
      await store.save(
        _runningSnapshot(untilDeadline: const Duration(minutes: -5)),
      );
      final notifications = _RecordingNotifications();
      final chime = _FakeChime();
      final db = AppDatabase(NativeDatabase.memory());
      final repository = _ControlledSessionRepository(db);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(notifications),
          databaseProvider.overrideWithValue(db),
          chimePlayerProvider.overrideWithValue(chime),
          sessionRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final controller = container.read(timerControllerProvider.notifier);
      final pauseFuture = controller.pause();
      await repository.started.future;
      // While the natural completion's record is in flight, the user skips the
      // upcoming break, landing idle in the work phase.
      await controller.skip();
      repository.release.complete();
      await pauseFuture;

      final state = container.read(timerControllerProvider);
      expect(state.status, TimerStatus.idle);
      expect(state.phase, PomodoroPhase.work);
      expect(state.completedWorkSessions, 1);
      final rows = await db.select(db.sessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.outcome, SessionOutcome.completed);
      expect(rows.single.phase, PomodoroPhase.work);
      final persisted = store.load()!;
      expect(persisted.status, TimerStatus.idle);
      expect(persisted.phase, PomodoroPhase.work);
      expect(persisted.completedWorkSessions, 1);
      expect(notifications.calls, isNot(contains('showRunning')));
    },
  );

  test('starting a new phase during completion awaits is not clobbered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ActiveSessionStore(prefs);
    await store.save(
      _runningSnapshot(untilDeadline: const Duration(minutes: 20)),
    );
    final notifications = _RecordingNotifications();
    final chime = _FakeChime();
    final db = AppDatabase(NativeDatabase.memory());
    final repository = _ControlledSessionRepository(db);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notifications),
        databaseProvider.overrideWithValue(db),
        chimePlayerProvider.overrideWithValue(chime),
        sessionRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final controller = container.read(timerControllerProvider.notifier);
    final skipFuture = controller.skip();
    await repository.started.future;
    await controller.start();
    repository.release.complete();
    await skipFuture;

    final persisted = store.load()!;
    expect(persisted.status, TimerStatus.running);
    expect(persisted.phase, PomodoroPhase.shortBreak);
    expect(notifications.calls, isNot(contains('showPhaseEnd')));
    expect(notifications.calls, isNot(contains('cancelPhaseEnd')));
    expect(await db.select(db.sessions).get(), hasLength(1));
  });
}
