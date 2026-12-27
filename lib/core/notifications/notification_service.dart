class NotificationIds {
  const NotificationIds._();

  static const int running = 1001;
  static const int phaseEnd = 1002;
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

  /// Schedules the phase-end alert at [at] (Android only; no-op on web).
  Future<void> schedulePhaseEnd({
    required DateTime at,
    required String title,
    required String body,
  });

  /// Shows the phase-end alert right away (Android and web).
  Future<void> showPhaseEnd({required String title, required String body});

  /// Cancels the scheduled phase-end alert.
  Future<void> cancelPhaseEnd();
}
