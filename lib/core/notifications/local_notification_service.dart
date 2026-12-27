import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:peng_pao_app/core/notifications/notification_service.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/l10n/generated/app_localizations.dart';
import 'package:peng_pao_app/l10n/l10n.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// [NotificationService] backed by `flutter_local_notifications`.
///
/// Android gets an ongoing chronometer notification while a phase runs and a
/// scheduled alert at the deadline. Web gets an in-tab notification at phase
/// end only; scheduling is a no-op because the web backend cannot schedule.
class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    AppLanguage language = AppLanguage.en,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _language = language;

  static const String runningChannelId = 'peng_pao_running';
  static const String phaseEndChannelId = 'peng_pao_phase_end';

  final FlutterLocalNotificationsPlugin _plugin;
  final AppLanguage _language;

  bool _initialized = false;

  AppLocalizations get _l10n => l10nFor(_language);

  AndroidNotificationChannel get _runningChannel => AndroidNotificationChannel(
    runningChannelId,
    _l10n.channelRunningName,
    description: _l10n.channelRunningDescription,
    importance: Importance.low,
    playSound: false,
    enableVibration: false,
    showBadge: false,
  );

  AndroidNotificationChannel get _phaseEndChannel => AndroidNotificationChannel(
    phaseEndChannelId,
    _l10n.channelPhaseEndName,
    description: _l10n.channelPhaseEndDescription,
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  AndroidNotificationDetails get _phaseEndDetails => AndroidNotificationDetails(
    phaseEndChannelId,
    _l10n.channelPhaseEndName,
    channelDescription: _l10n.channelPhaseEndDescription,
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
  );

  @override
  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } on Object {
      // Keep the timezone package defaults when the platform cannot report a
      // zone; scheduling still works in UTC.
    }
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          web: WebInitializationSettings(),
        ),
      );
      await _createAndroidChannels();
      _initialized = true;
    } on Object {
      // Notifications are best-effort: never block startup on plugin init.
    }
  }

  @override
  Future<bool> ensurePermissions() async {
    if (kIsWeb) return _ensureWebPermissions();
    return _ensureAndroidPermissions();
  }

  @override
  Future<void> showRunning({
    required String title,
    required String body,
    required DateTime deadlineAt,
  }) async {
    if (kIsWeb) return;
    try {
      final details = AndroidNotificationDetails(
        runningChannelId,
        _l10n.channelRunningName,
        channelDescription: _l10n.channelRunningDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        silent: true,
        showWhen: true,
        when: deadlineAt.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: true,
        category: AndroidNotificationCategory.stopwatch,
        playSound: false,
        enableVibration: false,
      );
      await _plugin.show(
        id: NotificationIds.running,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: details),
      );
    } on Object {
      // Ignore: the running notification is informational only.
    }
  }

  @override
  Future<void> clearRunning() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: NotificationIds.running);
    } on Object {
      // Ignore: best-effort cleanup.
    }
  }

  @override
  Future<void> schedulePhaseEnd({
    required PomodoroPhase phase,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      await _plugin.zonedSchedule(
        id: NotificationIds.phaseEndFor(phase),
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: NotificationDetails(android: _phaseEndDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } on Object {
      // Ignore: a missed schedule must not break the running timer.
    }
  }

  @override
  Future<void> showPhaseEnd({
    required PomodoroPhase phase,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: NotificationIds.phaseEndFor(phase),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: _phaseEndDetails,
          web: const WebNotificationDetails(),
        ),
      );
    } on Object {
      // Ignore: on web this throws without permission; the timer continues.
    }
  }

  @override
  Future<void> cancelPhaseEnd() async {
    for (final id in NotificationIds.phaseEndIds) {
      try {
        await _plugin.cancel(id: id);
      } on Object {
        // Ignore: best-effort cleanup of whichever alert is pending.
      }
    }
  }

  Future<void> _createAndroidChannels() async {
    if (kIsWeb) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return;
      await android.createNotificationChannel(_runningChannel);
      await android.createNotificationChannel(_phaseEndChannel);
    } on Object {
      // Ignore: channels are also created from the notification details.
    }
  }

  Future<bool> _ensureWebPermissions() async {
    try {
      if (!WebFlutterLocalNotificationsPlugin.isSupported) return false;
      final web = _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >();
      if (web == null) return false;
      if (web.permissionStatus == WebNotificationPermission.granted) {
        return true;
      }
      if (web.permissionStatus == WebNotificationPermission.denied) {
        return false;
      }
      final granted = await web.requestNotificationsPermission();
      return granted ?? false;
    } on Object {
      return false;
    }
  }

  Future<bool> _ensureAndroidPermissions() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;
      final notificationsGranted =
          (await android.requestNotificationsPermission()) ?? false;
      final exactAlarmsGranted =
          (await android.requestExactAlarmsPermission()) ?? false;
      return notificationsGranted && exactAlarmsGranted;
    } on Object {
      return false;
    }
  }
}
