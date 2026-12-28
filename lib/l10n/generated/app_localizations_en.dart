// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Peng Pao';

  @override
  String get appTitleFull => 'ប៉េងប៉ោះ · Peng Pao';

  @override
  String get brandWordmark => 'ប៉េងប៉ោះ';

  @override
  String get brandSubtitle => 'Peng Pao';

  @override
  String get tabTimer => 'Timer';

  @override
  String get tabTasks => 'Tasks';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String get appBarTasks => 'Tasks';

  @override
  String get appBarStats => 'Stats';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get phaseWork => 'Focus';

  @override
  String get phaseShortBreak => 'Short break';

  @override
  String get phaseLongBreak => 'Long break';

  @override
  String get outcomeCompleted => 'Completed';

  @override
  String get outcomeCompletedEarly => 'Completed early';

  @override
  String get outcomeSkipped => 'Skipped';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerReset => 'Reset';

  @override
  String get timerSkip => 'Skip';

  @override
  String get timerFinishEarly => 'Finish early';

  @override
  String get semanticsStartTimer => 'Start focus timer';

  @override
  String get semanticsPauseTimer => 'Pause timer';

  @override
  String get semanticsResumeTimer => 'Resume timer';

  @override
  String cycleChip(int current, int total) {
    return '$current of $total';
  }

  @override
  String awayBanner(String phase, String minutes, String time) {
    return '$phase ($minutes) finished at $time while you were away.';
  }

  @override
  String get awayDismiss => 'Dismiss';

  @override
  String get rationaleTitle => 'Enable notifications';

  @override
  String get rationaleBody =>
      'Allow notifications so Peng Pao can tell you when a phase ends.';

  @override
  String get rationaleAllow => 'Allow';

  @override
  String get rationaleNotNow => 'Not now';

  @override
  String get tasksEmpty => 'No tasks yet';

  @override
  String get tasksError => 'Could not load tasks';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskAddTitle => 'Add task';

  @override
  String get taskAddHint => 'Task title';

  @override
  String get taskAddConfirm => 'Add';

  @override
  String get taskAddCancel => 'Cancel';

  @override
  String get taskDeleteTooltip => 'Delete task';

  @override
  String get taskFocusTooltip => 'Focus on task';

  @override
  String get statsToday => 'Today';

  @override
  String get statsLast7Days => 'Last 7 days';

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String get statsClearHistory => 'Clear history';

  @override
  String get statsClearConfirmTitle => 'Clear history?';

  @override
  String get statsClearConfirmBody => 'This deletes all recorded sessions.';

  @override
  String get statsClearConfirm => 'Clear';

  @override
  String get statsCancel => 'Cancel';

  @override
  String get statsRecentSessions => 'Recent sessions';

  @override
  String get statsLoading => 'Loading stats';

  @override
  String get statsError => 'Could not load stats';

  @override
  String get statsSessionsError => 'Could not load sessions';

  @override
  String get statsNoSessions => 'No sessions yet';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDurations => 'Durations';

  @override
  String get settingsWork => 'Work';

  @override
  String get settingsShortBreak => 'Short break';

  @override
  String get settingsLongBreak => 'Long break';

  @override
  String get settingsSessionsBeforeLongBreak => 'Sessions before long break';

  @override
  String get settingsReset => 'Reset to defaults';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageKhmer => 'ខ្មែរ';

  @override
  String get settingsAutoStart => 'Auto-start next phase';

  @override
  String get settingsAbout => 'About me';

  @override
  String get settingsSourceCode => 'Source code';

  @override
  String get aboutTitle => 'About me';

  @override
  String get aboutDeveloper => 'LILAY';

  @override
  String get aboutGithubLabel => 'GitHub';

  @override
  String get aboutGithubHandle => 'li-lay';

  @override
  String get aboutTelegramLabel => 'Telegram';

  @override
  String get aboutTelegramHandle => '@ImLiLay';

  @override
  String get aboutWebsiteLabel => 'Website';

  @override
  String get aboutWebsiteHandle => 'lilay.dev';

  @override
  String get aboutLogoLabel => 'Peng Pao app logo';

  @override
  String get aboutClose => 'Close';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String sessionsValue(int count) {
    return '$count sessions';
  }

  @override
  String get pickerCancel => 'Cancel';

  @override
  String get pickerDone => 'Done';

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationHours(int hours) {
    return '${hours}h';
  }

  @override
  String get channelRunningName => 'Running timer';

  @override
  String get channelRunningDescription =>
      'Ongoing countdown while a timer phase is running';

  @override
  String get channelPhaseEndName => 'Phase end';

  @override
  String get channelPhaseEndDescription => 'Alert when a timer phase finishes';

  @override
  String notificationRunningTitle(String phase) {
    return '$phase running';
  }

  @override
  String notificationEndsAt(String time) {
    return 'Ends at $time';
  }

  @override
  String get notificationFocusFinished => 'Focus finished';

  @override
  String get notificationBreakFinished => 'Break finished';

  @override
  String notificationNextPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'work': 'Time to focus.',
      'shortBreak': 'Time for a short break.',
      'longBreak': 'Time for a long break.',
      'other': 'Time for $phase.',
    });
    return '$_temp0';
  }
}
