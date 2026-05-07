import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/database/app_database.dart';

class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz_data.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const windows = WindowsInitializationSettings(
      appName: 'CalorieTrack',
      appUserModelId: 'CalorieTrack',
      guid: '9fdfda50-26e5-4309-8d31-7efb08f880f2',
    );
    const initializationSettings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
      windows: windows,
    );

    await _plugin.initialize(settings: initializationSettings);
    _initialized = true;
  }

  Future<void> rescheduleReminders(UserSetting settings) async {
    await initialize();
    await _cancelReminderNotifications();

    await _scheduleIfEnabled(
      id: 1001,
      enabled: settings.breakfastReminderEnabled,
      timeText: settings.breakfastReminderTime,
      title: '早餐提醒',
      body: '记录一下早餐摄入吧。',
    );
    await _scheduleIfEnabled(
      id: 1002,
      enabled: settings.lunchReminderEnabled,
      timeText: settings.lunchReminderTime,
      title: '午餐提醒',
      body: '记录一下午餐摄入吧。',
    );
    await _scheduleIfEnabled(
      id: 1003,
      enabled: settings.dinnerReminderEnabled,
      timeText: settings.dinnerReminderTime,
      title: '晚餐提醒',
      body: '记录一下晚餐摄入吧。',
    );
    await _scheduleIfEnabled(
      id: 1004,
      enabled: settings.summaryReminderEnabled,
      timeText: settings.summaryReminderTime,
      title: '晚间总结',
      body: '看看今天的热量完成情况。',
    );
  }

  Future<void> cancelAllReminders() async {
    await initialize();
    await _cancelReminderNotifications();
  }

  Future<void> _cancelReminderNotifications() async {
    for (final id in [1001, 1002, 1003, 1004]) {
      await _plugin.cancel(id: id);
    }
  }

  Future<void> _scheduleIfEnabled({
    required int id,
    required bool enabled,
    required String timeText,
    required String title,
    required String body,
  }) async {
    if (!enabled) {
      return;
    }

    final time = _parseTime(timeText);
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(time.hour, time.minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'meal_reminders',
          '饮食提醒',
          channelDescription: '每日饮食记录和总结提醒',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  _ReminderTime _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return const _ReminderTime(8, 30);
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return const _ReminderTime(8, 30);
    }
    return _ReminderTime(hour, minute);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

class _ReminderTime {
  const _ReminderTime(this.hour, this.minute);

  final int hour;
  final int minute;
}
