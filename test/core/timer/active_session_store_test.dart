import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/timer/active_session_store.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _phaseLength = Duration(minutes: 25);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final t0 = DateTime(2026, 1, 1, 9);

  Future<ActiveSessionStore> store() async =>
      ActiveSessionStore(await SharedPreferences.getInstance());

  test('saves and loads a running session', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await store();
    final running = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: Duration(minutes: 25),
      completedWorkSessions: 1,
    ).copyWith(
      status: TimerStatus.running,
      startedAt: t0,
      deadlineAt: t0.add(const Duration(minutes: 25)),
    );
    await s.save(running);
    final back = s.load()!;
    expect(back.phase, PomodoroPhase.work);
    expect(back.status, TimerStatus.running);
    expect(back.deadlineAt, t0.add(const Duration(minutes: 25)));
  });

  test('saving an idle state round-trips phase, counter and phase length', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await store();
    await s.save(
      const TimerState.idle(
        phase: PomodoroPhase.shortBreak,
        phaseLength: Duration(minutes: 5),
        completedWorkSessions: 3,
      ),
    );
    final back = s.load();
    expect(back, isNotNull);
    expect(back!.status, TimerStatus.idle);
    expect(back.phase, PomodoroPhase.shortBreak);
    expect(back.completedWorkSessions, 3);
    expect(back.phaseLength, const Duration(minutes: 5));
  });

  test('corrupt snapshot loads as null', () async {
    SharedPreferences.setMockInitialValues({
      ActiveSessionStore.storageKey: 'garbage',
    });
    expect((await store()).load(), isNull);
  });

  test('running snapshot without a deadline loads as null', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await store();
    final broken = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: _phaseLength,
      completedWorkSessions: 1,
    ).copyWith(status: TimerStatus.running, startedAt: t0);
    await s.save(broken);
    expect(s.load(), isNull);
  });

  test('paused snapshot with zero remaining loads as null', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await store();
    final broken = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: _phaseLength,
      completedWorkSessions: 1,
    ).copyWith(
      status: TimerStatus.paused,
      startedAt: t0,
      remaining: Duration.zero,
    );
    await s.save(broken);
    expect(s.load(), isNull);
  });
}
