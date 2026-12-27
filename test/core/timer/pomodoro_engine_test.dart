import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/core/timer/pomodoro_engine.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';

class FakeClock {
  FakeClock(this.current);
  DateTime current;
  DateTime call() => current;
  void advance(Duration d) => current = current.add(d);
}

void main() {
  final t0 = DateTime(2026, 1, 1, 9);
  late FakeClock clock;
  late PomodoroEngine engine;

  PomodoroEngine build({PhaseConfig? config}) =>
      PomodoroEngine(config: config ?? PhaseConfig.defaults, now: clock.call);

  setUp(() {
    clock = FakeClock(t0);
    engine = build();
  });

  test('starts idle on work with the full phase length', () {
    final s = engine.state;
    expect(s.phase, PomodoroPhase.work);
    expect(s.status, TimerStatus.idle);
    expect(s.remaining, const Duration(minutes: 25));
    expect(s.phaseLength, const Duration(minutes: 25));
    expect(s.startedAt, isNull);
    expect(s.deadlineAt, isNull);
    expect(s.completedWorkSessions, 0);
    expect(s.progress, 0);
  });

  test('start sets startedAt and a deadline one phase length ahead', () {
    final tick = engine.start();
    expect(tick.completion, isNull);
    expect(tick.state.status, TimerStatus.running);
    expect(tick.state.startedAt, t0);
    expect(tick.state.deadlineAt, t0.add(const Duration(minutes: 25)));
  });

  test('tick before the deadline only updates remaining', () {
    engine.start();
    clock.advance(const Duration(minutes: 10));
    final tick = engine.tick();
    expect(tick.completion, isNull);
    expect(tick.state.remaining, const Duration(minutes: 15));
    expect(tick.state.status, TimerStatus.running);
    expect(tick.state.progress, closeTo(0.4, 1e-9));
  });

  test('tick at the deadline completes the work phase and moves to a short break', () {
    engine.start();
    clock.advance(const Duration(minutes: 25));
    final tick = engine.tick();
    final c = tick.completion!;
    expect(c.phase, PomodoroPhase.work);
    expect(c.outcome, SessionOutcome.completed);
    expect(c.planned, const Duration(minutes: 25));
    expect(c.actual, const Duration(minutes: 25));
    expect(c.startedAt, t0);
    expect(c.endedAt, t0.add(const Duration(minutes: 25)));
    expect(tick.state.phase, PomodoroPhase.shortBreak);
    expect(tick.state.status, TimerStatus.idle);
    expect(tick.state.remaining, const Duration(minutes: 5));
    expect(tick.state.completedWorkSessions, 1);
  });

  test('a deadline missed while the app was dead is recorded at the deadline time', () {
    engine.start();
    clock.advance(const Duration(hours: 3));
    final tick = engine.tick();
    expect(tick.completion!.endedAt, t0.add(const Duration(minutes: 25)));
    expect(tick.completion!.actual, const Duration(minutes: 25));
    expect(tick.state.phase, PomodoroPhase.shortBreak);
    expect(tick.state.status, TimerStatus.idle);
  });

  test('four completed work phases earn a long break and reset the counter', () {
    for (var i = 1; i <= 4; i++) {
      engine.start();
      clock.advance(const Duration(minutes: 25));
      final work = engine.tick();
      if (i < 4) {
        expect(work.state.phase, PomodoroPhase.shortBreak);
        expect(work.state.completedWorkSessions, i);
        engine.start();
        clock.advance(const Duration(minutes: 5));
        engine.tick();
        expect(engine.state.phase, PomodoroPhase.work);
      } else {
        expect(work.state.phase, PomodoroPhase.longBreak);
        expect(work.state.remaining, const Duration(minutes: 15));
        expect(work.state.completedWorkSessions, 0);
      }
    }
  });

  test('pause freezes the remaining time and resume re-anchors the deadline', () {
    engine.start();
    clock.advance(const Duration(minutes: 10));
    final paused = engine.pause();
    expect(paused.state.status, TimerStatus.paused);
    expect(paused.state.remaining, const Duration(minutes: 15));
    expect(paused.state.deadlineAt, isNull);

    clock.advance(const Duration(minutes: 20));
    final stillPaused = engine.tick();
    expect(stillPaused.completion, isNull);
    expect(stillPaused.state.remaining, const Duration(minutes: 15));
    expect(stillPaused.state.status, TimerStatus.paused);

    final resumed = engine.resume();
    expect(resumed.state.deadlineAt, clock.current.add(const Duration(minutes: 15)));
    clock.advance(const Duration(minutes: 15));
    final done = engine.tick();
    expect(done.completion!.outcome, SessionOutcome.completed);
    expect(done.completion!.startedAt, t0);
  });

  test('reset returns to idle at full length and keeps the phase', () {
    engine.start();
    clock.advance(const Duration(minutes: 10));
    final tick = engine.reset();
    expect(tick.completion, isNull);
    expect(tick.state.status, TimerStatus.idle);
    expect(tick.state.remaining, const Duration(minutes: 25));
    expect(tick.state.phase, PomodoroPhase.work);
    expect(tick.state.startedAt, isNull);
  });

  test('skipping work does not count toward the long break', () {
    engine.start();
    clock.advance(const Duration(minutes: 10));
    final tick = engine.skip();
    expect(tick.completion!.outcome, SessionOutcome.skipped);
    expect(tick.completion!.actual, const Duration(minutes: 10));
    expect(tick.state.phase, PomodoroPhase.shortBreak);
    expect(tick.state.status, TimerStatus.idle);
    expect(tick.state.completedWorkSessions, 0);
  });

  test('skipping an idle phase records zero actual time', () {
    final tick = engine.skip();
    expect(tick.completion!.outcome, SessionOutcome.skipped);
    expect(tick.completion!.actual, Duration.zero);
    expect(tick.state.phase, PomodoroPhase.shortBreak);
  });

  test('finishEarly counts as a completed work session', () {
    engine.start();
    clock.advance(const Duration(minutes: 8));
    final tick = engine.finishEarly();
    expect(tick.completion!.outcome, SessionOutcome.completedEarly);
    expect(tick.completion!.actual, const Duration(minutes: 8));
    expect(tick.state.phase, PomodoroPhase.shortBreak);
    expect(tick.state.completedWorkSessions, 1);
  });

  test('finishEarly on an idle phase is a no-op', () {
    final tick = engine.finishEarly();
    expect(tick.completion, isNull);
    expect(tick.state.status, TimerStatus.idle);
  });

  test('skipping a break returns to work and keeps the counter', () {
    engine.start();
    clock.advance(const Duration(minutes: 25));
    engine.tick(); // now idle in shortBreak, counter 1
    final tick = engine.skip();
    expect(tick.state.phase, PomodoroPhase.work);
    expect(tick.state.completedWorkSessions, 1);
  });

  test('tick while idle or paused changes nothing', () {
    final idle = engine.tick();
    expect(idle.completion, isNull);
    expect(idle.state.remaining, const Duration(minutes: 25));
  });

  test('a restored idle snapshot rebuilds its phase length from the config', () {
    final config = PhaseConfig.defaults.copyWith(workMinutes: 50);
    final snapshot = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: Duration(minutes: 25),
      completedWorkSessions: 2,
    );
    final restored = PomodoroEngine.restored(
      config: config,
      now: clock.call,
      snapshot: snapshot,
    );
    expect(restored.state.phaseLength, const Duration(minutes: 50));
    expect(restored.state.remaining, const Duration(minutes: 50));
    expect(restored.state.completedWorkSessions, 2);
    final tick = restored.start();
    expect(tick.state.deadlineAt, t0.add(const Duration(minutes: 50)));
  });

  test('a restored snapshot with a future deadline resumes running', () {
    final snapshot = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: Duration(minutes: 25),
      completedWorkSessions: 2,
    ).copyWith(
      status: TimerStatus.running,
      startedAt: t0,
      deadlineAt: t0.add(const Duration(minutes: 25)),
      remaining: const Duration(minutes: 25),
    );
    clock.current = t0.add(const Duration(minutes: 20));
    final restored = PomodoroEngine.restored(
      config: PhaseConfig.defaults,
      now: clock.call,
      snapshot: snapshot,
    );
    expect(restored.state.status, TimerStatus.running);
    final tick = restored.tick();
    expect(tick.completion, isNull);
    expect(tick.state.remaining, const Duration(minutes: 5));
    expect(tick.state.completedWorkSessions, 2);
  });

  test('a restored snapshot past its deadline completes at the stored deadline', () {
    final snapshot = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: Duration(minutes: 25),
      completedWorkSessions: 0,
    ).copyWith(
      status: TimerStatus.running,
      startedAt: t0,
      deadlineAt: t0.add(const Duration(minutes: 25)),
      remaining: const Duration(minutes: 25),
    );
    clock.current = t0.add(const Duration(hours: 5));
    final restored = PomodoroEngine.restored(
      config: PhaseConfig.defaults,
      now: clock.call,
      snapshot: snapshot,
    );
    final tick = restored.tick();
    expect(tick.completion!.endedAt, t0.add(const Duration(minutes: 25)));
    expect(tick.completion!.outcome, SessionOutcome.completed);
    expect(tick.state.status, TimerStatus.idle);
  });

  test('clock jumping backwards never overflows remaining', () {
    engine.start();
    clock.current = t0.subtract(const Duration(hours: 1));
    final tick = engine.tick();
    expect(tick.completion, isNull);
    expect(tick.state.remaining, const Duration(minutes: 25));
    expect(tick.state.progress, 0);
  });

  test('PhaseConfig clamps minutes and cycle length, and round-trips JSON', () {
    final clamped = PhaseConfig(
      workMinutes: 0,
      shortBreakMinutes: 999,
      longBreakMinutes: 15,
      sessionsBeforeLongBreak: 50,
    );
    expect(clamped.workMinutes, 1);
    expect(clamped.shortBreakMinutes, 180);
    expect(clamped.sessionsBeforeLongBreak, 8);
    expect(clamped.lengthOf(PomodoroPhase.shortBreak), const Duration(minutes: 180));
    expect(PhaseConfig.fromJson(clamped.toJson()), clamped);
    expect(
      PhaseConfig.fromJson(const {'workMinutes': 'oops'}).workMinutes,
      PhaseConfig.defaults.workMinutes,
    );
  });

  test('TimerState round-trips JSON', () {
    final s = const TimerState.idle(
      phase: PomodoroPhase.work,
      phaseLength: Duration(minutes: 25),
      completedWorkSessions: 1,
    ).copyWith(
      status: TimerStatus.paused,
      startedAt: t0,
      remaining: const Duration(minutes: 7),
    );
    final back = TimerState.fromJson(s.toJson());
    expect(back.phase, s.phase);
    expect(back.status, s.status);
    expect(back.remaining, s.remaining);
    expect(back.startedAt, s.startedAt);
    expect(back.deadlineAt, isNull);
    expect(back.completedWorkSessions, 1);
  });
}
