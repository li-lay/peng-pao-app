import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class NotificationIds {
  const NotificationIds._();

  static const int running = 1001;
  static const int phaseEndWork = 1002;
  static const int phaseEndBreak = 1003;

  /// Work phase end uses 1002, break phase end (short or long) uses 1003.
  ///
  /// Separate ids keep an auto-started next phase from replacing the pending
  /// alarm of the phase that just ended.
  static int phaseEndFor(PomodoroPhase phase) =>
      phase == PomodoroPhase.work ? phaseEndWork : phaseEndBreak;

  static const List<int> phaseEndIds = [phaseEndWork, phaseEndBreak];
}

/// Platform side effects the timer needs for its alerts.
///
/// Every method is best-effort: implementations swallow platform failures so a
/// notification problem never breaks the timer.
abstract class NotificationService {
  Future<void> init();

  /// Requests the permissions needed to show and schedule notifications.
  ///
  /// Returns whether every required permission was granted. Never throws.
  Future<bool> ensurePermissions();

  /// Shows the ongoing countdown notification (Android only; no-op on web).
  ///
  /// [title] and [body] are already localised by the caller.
  Future<void> showRunning({
    required String title,
    required String body,
    required DateTime deadlineAt,
  });

  /// Removes the ongoing countdown notification.
  Future<void> clearRunning();

  /// Schedules the phase-end alert for [phase] at [at] (Android only; no-op
  /// on web).
  Future<void> schedulePhaseEnd({
    required PomodoroPhase phase,
    required DateTime at,
    required String title,
    required String body,
  });

  /// Shows the phase-end alert for [phase] right away (Android and web).
  Future<void> showPhaseEnd({
    required PomodoroPhase phase,
    required String title,
    required String body,
  });

  /// Cancels the pending phase-end alerts for every phase.
  Future<void> cancelPhaseEnd();
}
