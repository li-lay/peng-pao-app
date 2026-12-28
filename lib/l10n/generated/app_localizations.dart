import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Peng Pao'**
  String get appTitle;

  /// No description provided for @appTitleFull.
  ///
  /// In en, this message translates to:
  /// **'ប៉េងប៉ោះ · Peng Pao'**
  String get appTitleFull;

  /// No description provided for @brandWordmark.
  ///
  /// In en, this message translates to:
  /// **'ប៉េងប៉ោះ'**
  String get brandWordmark;

  /// No description provided for @brandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Peng Pao'**
  String get brandSubtitle;

  /// No description provided for @tabTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get tabTimer;

  /// No description provided for @tabTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tabTasks;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @appBarTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get appBarTasks;

  /// No description provided for @appBarStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get appBarStats;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @phaseWork.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get phaseWork;

  /// No description provided for @phaseShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get phaseShortBreak;

  /// No description provided for @phaseLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get phaseLongBreak;

  /// No description provided for @outcomeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get outcomeCompleted;

  /// No description provided for @outcomeCompletedEarly.
  ///
  /// In en, this message translates to:
  /// **'Completed early'**
  String get outcomeCompletedEarly;

  /// No description provided for @outcomeSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get outcomeSkipped;

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get timerStart;

  /// No description provided for @timerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get timerResume;

  /// No description provided for @timerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get timerReset;

  /// No description provided for @timerSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get timerSkip;

  /// No description provided for @timerFinishEarly.
  ///
  /// In en, this message translates to:
  /// **'Finish early'**
  String get timerFinishEarly;

  /// No description provided for @semanticsStartTimer.
  ///
  /// In en, this message translates to:
  /// **'Start focus timer'**
  String get semanticsStartTimer;

  /// No description provided for @semanticsPauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause timer'**
  String get semanticsPauseTimer;

  /// No description provided for @semanticsResumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume timer'**
  String get semanticsResumeTimer;

  /// No description provided for @cycleChip.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String cycleChip(int current, int total);

  /// No description provided for @awayBanner.
  ///
  /// In en, this message translates to:
  /// **'{phase} ({minutes}) finished at {time} while you were away.'**
  String awayBanner(String phase, String minutes, String time);

  /// No description provided for @awayDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get awayDismiss;

  /// No description provided for @rationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get rationaleTitle;

  /// No description provided for @rationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so Peng Pao can tell you when a phase ends.'**
  String get rationaleBody;

  /// No description provided for @rationaleAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get rationaleAllow;

  /// No description provided for @rationaleNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get rationaleNotNow;

  /// No description provided for @tasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmpty;

  /// No description provided for @tasksError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks'**
  String get tasksError;

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @taskAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAddTitle;

  /// No description provided for @taskAddHint.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskAddHint;

  /// No description provided for @taskAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get taskAddConfirm;

  /// No description provided for @taskAddCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get taskAddCancel;

  /// No description provided for @taskDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskDeleteTooltip;

  /// No description provided for @taskFocusTooltip.
  ///
  /// In en, this message translates to:
  /// **'Focus on task'**
  String get taskFocusTooltip;

  /// No description provided for @statsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsToday;

  /// No description provided for @statsLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get statsLast7Days;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String sessionsCount(int count);

  /// No description provided for @statsClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get statsClearHistory;

  /// No description provided for @statsClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get statsClearConfirmTitle;

  /// No description provided for @statsClearConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes all recorded sessions.'**
  String get statsClearConfirmBody;

  /// No description provided for @statsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get statsClearConfirm;

  /// No description provided for @statsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get statsCancel;

  /// No description provided for @statsRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get statsRecentSessions;

  /// No description provided for @statsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading stats'**
  String get statsLoading;

  /// No description provided for @statsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load stats'**
  String get statsError;

  /// No description provided for @statsSessionsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load sessions'**
  String get statsSessionsError;

  /// No description provided for @statsNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get statsNoSessions;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsDurations.
  ///
  /// In en, this message translates to:
  /// **'Durations'**
  String get settingsDurations;

  /// No description provided for @settingsWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get settingsWork;

  /// No description provided for @settingsShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get settingsShortBreak;

  /// No description provided for @settingsLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get settingsLongBreak;

  /// No description provided for @settingsSessionsBeforeLongBreak.
  ///
  /// In en, this message translates to:
  /// **'Sessions before long break'**
  String get settingsSessionsBeforeLongBreak;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get settingsReset;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageKhmer.
  ///
  /// In en, this message translates to:
  /// **'ខ្មែរ'**
  String get settingsLanguageKhmer;

  /// No description provided for @settingsAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Auto-start next phase'**
  String get settingsAutoStart;

  /// Settings row label that opens the About me dialog
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get settingsAbout;

  /// Settings row label that opens the app source repository
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsSourceCode;

  /// Heading at the top of the About me dialog
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutTitle;

  /// Developer name shown in the About dialog
  ///
  /// In en, this message translates to:
  /// **'LILAY'**
  String get aboutDeveloper;

  /// Label for the GitHub link in the About dialog
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get aboutGithubLabel;

  /// GitHub account name shown in the About dialog
  ///
  /// In en, this message translates to:
  /// **'li-lay'**
  String get aboutGithubHandle;

  /// Label for the Telegram link in the About dialog
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get aboutTelegramLabel;

  /// Telegram handle shown in the About dialog
  ///
  /// In en, this message translates to:
  /// **'@ImLiLay'**
  String get aboutTelegramHandle;

  /// Label for the website link in the About dialog
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsiteLabel;

  /// Website address shown in the About dialog
  ///
  /// In en, this message translates to:
  /// **'lilay.dev'**
  String get aboutWebsiteHandle;

  /// Accessibility label for the app logo at the bottom of the Settings screen
  ///
  /// In en, this message translates to:
  /// **'Peng Pao app logo'**
  String get aboutLogoLabel;

  /// Button that dismisses the About me dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get aboutClose;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @sessionsValue.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String sessionsValue(int count);

  /// No description provided for @pickerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pickerCancel;

  /// No description provided for @pickerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pickerDone;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHours(int hours);

  /// No description provided for @channelRunningName.
  ///
  /// In en, this message translates to:
  /// **'Running timer'**
  String get channelRunningName;

  /// No description provided for @channelRunningDescription.
  ///
  /// In en, this message translates to:
  /// **'Ongoing countdown while a timer phase is running'**
  String get channelRunningDescription;

  /// No description provided for @channelPhaseEndName.
  ///
  /// In en, this message translates to:
  /// **'Phase end'**
  String get channelPhaseEndName;

  /// No description provided for @channelPhaseEndDescription.
  ///
  /// In en, this message translates to:
  /// **'Alert when a timer phase finishes'**
  String get channelPhaseEndDescription;

  /// No description provided for @notificationRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'{phase} running'**
  String notificationRunningTitle(String phase);

  /// No description provided for @notificationEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at {time}'**
  String notificationEndsAt(String time);

  /// No description provided for @notificationFocusFinished.
  ///
  /// In en, this message translates to:
  /// **'Focus finished'**
  String get notificationFocusFinished;

  /// No description provided for @notificationBreakFinished.
  ///
  /// In en, this message translates to:
  /// **'Break finished'**
  String get notificationBreakFinished;

  /// No description provided for @notificationNextPhase.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, work{Time to focus.} shortBreak{Time for a short break.} longBreak{Time for a long break.} other{Time for {phase}.}}'**
  String notificationNextPhase(String phase);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
