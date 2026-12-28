// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appTitle => 'ប៉េងប៉ោះ';

  @override
  String get appTitleFull => 'ប៉េងប៉ោះ · Peng Pao';

  @override
  String get brandWordmark => 'ប៉េងប៉ោះ';

  @override
  String get brandSubtitle => 'Peng Pao';

  @override
  String get tabTimer => 'កំណត់ម៉ោង';

  @override
  String get tabTasks => 'ភារកិច្ច';

  @override
  String get tabStats => 'ស្ថិតិ';

  @override
  String get tabSettings => 'ការកំណត់';

  @override
  String get appBarTasks => 'ភារកិច្ច';

  @override
  String get appBarStats => 'ស្ថិតិ';

  @override
  String get settingsTitle => 'ការកំណត់';

  @override
  String get phaseWork => 'ផ្តោតអារម្មណ៍';

  @override
  String get phaseShortBreak => 'សម្រាកខ្លី';

  @override
  String get phaseLongBreak => 'សម្រាកវែង';

  @override
  String get outcomeCompleted => 'បានបញ្ចប់';

  @override
  String get outcomeCompletedEarly => 'បានបញ្ចប់មុនពេល';

  @override
  String get outcomeSkipped => 'បានរំលង';

  @override
  String get timerStart => 'ចាប់ផ្តើម';

  @override
  String get timerPause => 'ផ្អាក';

  @override
  String get timerResume => 'បន្ត';

  @override
  String get timerReset => 'កំណត់ឡើងវិញ';

  @override
  String get timerSkip => 'រំលង';

  @override
  String get timerFinishEarly => 'បញ្ចប់មុនពេល';

  @override
  String get semanticsStartTimer => 'ចាប់ផ្តើមកំណត់ម៉ោងផ្តោតអារម្មណ៍';

  @override
  String get semanticsPauseTimer => 'ផ្អាកកំណត់ម៉ោង';

  @override
  String get semanticsResumeTimer => 'បន្តកំណត់ម៉ោង';

  @override
  String cycleChip(int current, int total) {
    return '$current ក្នុងចំណោម $total';
  }

  @override
  String awayBanner(String phase, String minutes, String time) {
    return '$phase ($minutes) បានបញ្ចប់នៅម៉ោង $time ខណៈអ្នកមិននៅ។';
  }

  @override
  String get awayDismiss => 'បិទ';

  @override
  String get rationaleTitle => 'បើកការជូនដំណឹង';

  @override
  String get rationaleBody =>
      'អនុញ្ញាតការជូនដំណឹង ដើម្បីឱ្យប៉េងប៉ោះអាចជូនដំណឹងអ្នកនៅពេលដំណាក់កាលបញ្ចប់។';

  @override
  String get rationaleAllow => 'អនុញ្ញាត';

  @override
  String get rationaleNotNow => 'មិនមែនឥឡូវទេ';

  @override
  String get tasksEmpty => 'មិនទាន់មានភារកិច្ចនៅឡើយទេ';

  @override
  String get tasksError => 'មិនអាចផ្ទុកភារកិច្ចបានទេ';

  @override
  String get taskAdd => 'បន្ថែមភារកិច្ច';

  @override
  String get taskAddTitle => 'បន្ថែមភារកិច្ច';

  @override
  String get taskAddHint => 'ចំណងជើងភារកិច្ច';

  @override
  String get taskAddConfirm => 'បន្ថែម';

  @override
  String get taskAddCancel => 'បោះបង់';

  @override
  String get taskDeleteTooltip => 'លុបភារកិច្ច';

  @override
  String get taskFocusTooltip => 'ផ្តោតលើភារកិច្ច';

  @override
  String get statsToday => 'ថ្ងៃនេះ';

  @override
  String get statsLast7Days => '7 ថ្ងៃចុងក្រោយ';

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count វគ្គ',
      one: '1 វគ្គ',
    );
    return '$_temp0';
  }

  @override
  String get statsClearHistory => 'សម្អាតប្រវត្តិ';

  @override
  String get statsClearConfirmTitle => 'សម្អាតប្រវត្តិមែនទេ?';

  @override
  String get statsClearConfirmBody =>
      'សកម្មភាពនេះនឹងលុបវគ្គដែលបានកត់ត្រាទាំងអស់។';

  @override
  String get statsClearConfirm => 'សម្អាត';

  @override
  String get statsCancel => 'បោះបង់';

  @override
  String get statsRecentSessions => 'វគ្គថ្មីៗ';

  @override
  String get statsLoading => 'កំពុងផ្ទុកស្ថិតិ';

  @override
  String get statsError => 'មិនអាចផ្ទុកស្ថិតិបានទេ';

  @override
  String get statsSessionsError => 'មិនអាចផ្ទុកវគ្គបានទេ';

  @override
  String get statsNoSessions => 'មិនទាន់មានវគ្គនៅឡើយទេ';

  @override
  String get settingsTheme => 'ប្រធានបទ';

  @override
  String get settingsThemeSystem => 'ប្រព័ន្ធ';

  @override
  String get settingsThemeLight => 'ពន្លឺ';

  @override
  String get settingsThemeDark => 'ងងឹត';

  @override
  String get settingsDurations => 'រយៈពេល';

  @override
  String get settingsWork => 'ការងារ';

  @override
  String get settingsShortBreak => 'សម្រាកខ្លី';

  @override
  String get settingsLongBreak => 'សម្រាកវែង';

  @override
  String get settingsSessionsBeforeLongBreak => 'វគ្គមុនសម្រាកវែង';

  @override
  String get settingsReset => 'កំណត់ទៅលំនាំដើមវិញ';

  @override
  String get settingsLanguage => 'ភាសា';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageKhmer => 'ខ្មែរ';

  @override
  String get settingsAutoStart => 'ចាប់ផ្តើមដំណាក់កាលបន្ទាប់ដោយស្វ័យប្រវត្តិ';

  @override
  String get settingsAbout => 'អំពីខ្ញុំ';

  @override
  String get settingsSourceCode => 'កូដប្រភព';

  @override
  String get aboutTitle => 'អំពីខ្ញុំ';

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
  String get aboutWebsiteLabel => 'គេហទំព័រ';

  @override
  String get aboutWebsiteHandle => 'lilay.dev';

  @override
  String get aboutLogoLabel => 'ឡូហ្គោកម្មវិធីប៉េងប៉ោះ';

  @override
  String get aboutClose => 'បិទ';

  @override
  String minutesValue(int minutes) {
    return '$minutes នាទី';
  }

  @override
  String sessionsValue(int count) {
    return '$count វគ្គ';
  }

  @override
  String get pickerCancel => 'បោះបង់';

  @override
  String get pickerDone => 'រួចរាល់';

  @override
  String durationMinutes(int minutes) {
    return '$minutes នាទី';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ម៉ោង $minutes នាទី';
  }

  @override
  String durationHours(int hours) {
    return '$hours ម៉ោង';
  }

  @override
  String get channelRunningName => 'កំណត់ម៉ោងកំពុងដំណើរការ';

  @override
  String get channelRunningDescription =>
      'ការរាប់ថយក្រោយបន្តរហូតពេលដំណាក់កាលកំណត់ម៉ោងកំពុងដំណើរការ';

  @override
  String get channelPhaseEndName => 'ចុងបញ្ចប់ដំណាក់កាល';

  @override
  String get channelPhaseEndDescription =>
      'ការជូនដំណឹងនៅពេលដំណាក់កាលកំណត់ម៉ោងបញ្ចប់';

  @override
  String notificationRunningTitle(String phase) {
    return '$phase កំពុងដំណើរការ';
  }

  @override
  String notificationEndsAt(String time) {
    return 'បញ្ចប់នៅម៉ោង $time';
  }

  @override
  String get notificationFocusFinished => 'ការផ្តោតអារម្មណ៍បានបញ្ចប់';

  @override
  String get notificationBreakFinished => 'ការសម្រាកបានបញ្ចប់';

  @override
  String notificationNextPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'work': 'ដល់ពេលផ្តោតអារម្មណ៍។',
      'shortBreak': 'ដល់ពេលសម្រាកខ្លី។',
      'longBreak': 'ដល់ពេលសម្រាកវែង។',
      'other': 'ដល់ពេល $phase។',
    });
    return '$_temp0';
  }
}
