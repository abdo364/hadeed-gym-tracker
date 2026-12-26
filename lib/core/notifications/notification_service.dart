import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int restTimerDoneId = 1001;
  static const int restTimerOngoingId = 1002;
  static const int weeklyBackupId = 2001;

  static const String _restChannelId = 'hadeed_rest_timer';
  static const String _restChannelName = 'Rest Timer';
  static const String _backupChannelId = 'hadeed_backup_reminder';
  static const String _backupChannelName = 'Backup Reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in headless/test environments
    }
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
        await androidPlugin?.requestExactAlarmsPermission();
      } else if (Platform.isIOS) {
        final iosPlugin = _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        await iosPlugin?.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        );
      }
    } catch (_) {
      // Ignore gracefully if unavailable
    }
  }

  /// Schedules the rest timer completion notification at [endTime]
  /// so it fires reliably even when the screen is locked.
  Future<void> scheduleRestTimerDone({
    required DateTime endTime,
    required String title,
    required String body,
    required String ongoingTitle,
  }) async {
    if (!_initialized || kIsWeb) return;
    await cancelRestTimer();

    final scheduled = tz.TZDateTime.from(endTime.toUtc(), tz.UTC);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.UTC))) return;

    final vibration = Int64List.fromList([0, 350, 150, 350, 150, 500]);

    final doneDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _restChannelId,
        _restChannelName,
        channelDescription: 'Alerts when your gym rest timer finishes',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        vibrationPattern: vibration,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: false,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: restTimerDoneId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: doneDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      // Fallback to inexact if exact alarm permission is denied
      try {
        await _plugin.zonedSchedule(
          id: restTimerDoneId,
          title: title,
          body: body,
          scheduledDate: scheduled,
          notificationDetails: doneDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (_) {}
    }

    // Ongoing chronometer notification on Android while counting down
    if (Platform.isAndroid) {
      try {
        await _plugin.show(
          id: restTimerOngoingId,
          title: ongoingTitle,
          body: body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'hadeed_rest_ongoing',
              'Active Rest Timer',
              importance: Importance.low,
              priority: Priority.low,
              ongoing: true,
              onlyAlertOnce: true,
              usesChronometer: true,
              chronometerCountDown: true,
              when: endTime.millisecondsSinceEpoch,
              showWhen: true,
            ),
          ),
        );
      } catch (_) {}
    }
  }

  Future<void> cancelRestTimer() async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: restTimerDoneId);
      await _plugin.cancel(id: restTimerOngoingId);
    } catch (_) {}
  }

  Future<void> scheduleWeeklyBackupReminder({
    required bool enabled,
    required String title,
    required String body,
  }) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: weeklyBackupId);
      if (!enabled) return;

      final nextDate = tz.TZDateTime.now(tz.UTC).add(const Duration(days: 7));
      final details = const NotificationDetails(
        android: AndroidNotificationDetails(
          _backupChannelId,
          _backupChannelName,
          channelDescription: 'Weekly reminder to export a workout backup',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

      await _plugin.zonedSchedule(
        id: weeklyBackupId,
        title: title,
        body: body,
        scheduledDate: nextDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }
}
