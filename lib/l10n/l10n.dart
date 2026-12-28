import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';

AppLocalizations l10nFor(AppLanguage language) =>
    lookupAppLocalizations(Locale(language.name));

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nPhase on AppLocalizations {
  String phaseLabel(PomodoroPhase phase) => switch (phase) {
    PomodoroPhase.work => phaseWork,
    PomodoroPhase.shortBreak => phaseShortBreak,
    PomodoroPhase.longBreak => phaseLongBreak,
  };

  String outcomeLabel(SessionOutcome outcome) => switch (outcome) {
    SessionOutcome.completed => outcomeCompleted,
    SessionOutcome.completedEarly => outcomeCompletedEarly,
    SessionOutcome.skipped => outcomeSkipped,
  };
}

extension L10nDuration on AppLocalizations {
  String focusDuration(Duration duration) {
    final totalMinutes = duration.inMinutes.clamp(0, 1 << 30);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      if (minutes == 0) return durationHours(hours);
      return durationHoursMinutes(hours, minutes);
    }
    return durationMinutes(minutes);
  }
}
