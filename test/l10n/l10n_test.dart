import 'package:flutter_test/flutter_test.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

void main() {
  final en = l10nFor(AppLanguage.en);
  final km = l10nFor(AppLanguage.km);

  test('focusDuration renders minutes, mixed hours and exact hours', () {
    expect(en.focusDuration(Duration.zero), '0m');
    expect(en.focusDuration(const Duration(minutes: 25)), '25m');
    expect(en.focusDuration(const Duration(hours: 1, minutes: 30)), '1h 30m');
    expect(en.focusDuration(const Duration(hours: 2)), '2h');
    expect(km.focusDuration(const Duration(hours: 2)), '2 ម៉ោង');
    expect(
      km.focusDuration(const Duration(hours: 1, minutes: 30)),
      '1 ម៉ោង 30 នាទី',
    );
  });

  test('phaseLabel and outcomeLabel render in both locales', () {
    expect(en.phaseLabel(PomodoroPhase.work), 'Focus');
    expect(en.phaseLabel(PomodoroPhase.shortBreak), 'Short break');
    expect(en.phaseLabel(PomodoroPhase.longBreak), 'Long break');
    expect(km.phaseLabel(PomodoroPhase.work), 'ផ្តោតអារម្មណ៍');
    expect(en.outcomeLabel(SessionOutcome.completed), 'Completed');
    expect(en.outcomeLabel(SessionOutcome.completedEarly), 'Completed early');
    expect(en.outcomeLabel(SessionOutcome.skipped), 'Skipped');
    expect(km.outcomeLabel(SessionOutcome.skipped), 'បានរំលង');
  });

  test('sessionsCount handles singular and plural', () {
    expect(en.sessionsCount(1), '1 session');
    expect(en.sessionsCount(3), '3 sessions');
    expect(km.sessionsCount(3), '3 វគ្គ');
  });

  test('notificationNextPhase selects on the phase name', () {
    expect(en.notificationNextPhase('work'), 'Time to focus.');
    expect(en.notificationNextPhase('shortBreak'), 'Time for a short break.');
    expect(en.notificationNextPhase('longBreak'), 'Time for a long break.');
    expect(km.notificationNextPhase('shortBreak'), 'ដល់ពេលសម្រាកខ្លី។');
  });
}
