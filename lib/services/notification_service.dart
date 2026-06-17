import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_models.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  Future<bool> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final notificationGranted = await android?.requestNotificationsPermission() ?? true;
    await android?.requestExactAlarmsPermission();
    return notificationGranted;
  }

  Future<void> scheduleReminders(ReminderSettings settings) async {
    await cancelReminderNotifications();
    if (!settings.notificationsEnabled) return;
    if (settings.waterEnabled) {
      for (var hour = 9; hour <= 21; hour += settings.waterIntervalHours.clamp(1, 6)) {
        await _scheduleDaily(
          id: 1000 + hour,
          hour: hour,
          minute: 0,
          title: 'Su zamanı',
          body: 'Bir bardak su eklemek hedefini yaklaştırır.',
          channelId: 'nova_fit_reminders',
          channelName: 'NOVA FIT Hatırlatıcılar',
        );
      }
    }
    if (settings.mealEnabled) {
      await _scheduleDaily(id: 1101, hour: settings.breakfastHour, minute: 0, title: 'Kahvaltı hatırlatması', body: 'İlk öğününü kaydetmeyi unutma.', channelId: 'nova_fit_reminders', channelName: 'NOVA FIT Hatırlatıcılar');
      await _scheduleDaily(id: 1102, hour: settings.lunchHour, minute: 0, title: 'Öğle hatırlatması', body: 'Öğle öğününü ve suyunu kontrol et.', channelId: 'nova_fit_reminders', channelName: 'NOVA FIT Hatırlatıcılar');
      await _scheduleDaily(id: 1103, hour: settings.dinnerHour, minute: 0, title: 'Akşam hatırlatması', body: 'Günün son öğününü dengeli kapat.', channelId: 'nova_fit_reminders', channelName: 'NOVA FIT Hatırlatıcılar');
    }
    if (settings.weightEnabled) {
      await _scheduleDaily(id: 1201, hour: settings.weightHour, minute: 0, title: 'Kilo kaydı', body: 'Bugünkü kilo kaydını ekleyebilirsin.', channelId: 'nova_fit_reminders', channelName: 'NOVA FIT Hatırlatıcılar');
    }
    if (settings.dailySummaryEnabled) {
      await _scheduleDaily(id: 1301, hour: settings.summaryHour, minute: 0, title: 'Günlük özet', body: 'Kalori, su ve protein durumunu kontrol et.', channelId: 'nova_fit_reminders', channelName: 'NOVA FIT Hatırlatıcılar');
    }
  }

  Future<void> scheduleAlarm(AlarmSchedule alarm) async {
    await cancelAlarm(alarm);
    if (!alarm.enabled) return;
    final days = alarm.days.isEmpty ? <int>[DateTime.now().weekday] : alarm.days;
    for (final day in days) {
      await _plugin.zonedSchedule(
        alarm.id + day,
        alarm.label,
        'Alarm zamanı geldi.',
        _nextInstanceOfWeekday(alarm.hour, alarm.minute, day),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'nova_fit_alarms',
            'NOVA FIT Alarmlar',
            channelDescription: 'Alarm ve uyandırma bildirimleri',
            importance: Importance.max,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
            enableVibration: alarm.vibration,
            playSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> cancelAlarm(AlarmSchedule alarm) async {
    for (var day = 1; day <= 7; day++) {
      await _plugin.cancel(alarm.id + day);
    }
  }

  Future<void> cancelReminderNotifications() async {
    for (var id = 1000; id <= 1310; id++) {
      await _plugin.cancel(id);
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
  }) {
    return _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'NOVA FIT günlük hatırlatmaları',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekday(int hour, int minute, int weekday) {
    var scheduled = _nextInstanceOfTime(hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
