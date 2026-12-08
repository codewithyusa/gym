import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Local (on-device) reminders. No server or Firebase needed.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _workoutId = 1;
  static const _streakId = 2;
  static const _weeklyId = 3;
  static const _testId = 99;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'yusagym_reminders',
      'Reminders',
      channelDescription: 'Workout reminders and weekly summary',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final dynamic info = await FlutterTimezone.getLocalTimezone();
        final name = info is String ? info : info.identifier as String;
        tz.setLocalLocation(tz.getLocation(name));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Africa/Addis_Ababa'));
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final a = await android?.requestNotificationsPermission();
    final i = await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return a ?? i ?? true;
  }

  /// Re-creates all reminders from the saved settings.
  /// Pass [workedOutToday] when you know it (history), so the streak alert
  /// starts tomorrow once today's workout is done.
  Future<void> rescheduleAll({bool? workedOutToday}) async {
    await init();
    if (!_ready) return;
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month}-${now.day}';
      if (workedOutToday == true) {
        await p.setString('notif_worked_day', todayKey);
      } else if (workedOutToday == false) {
        await p.remove('notif_worked_day');
      }
      final skipStreakToday = p.getString('notif_worked_day') == todayKey;

      await _plugin.cancel(id: _workoutId);
      await _plugin.cancel(id: _streakId);
      await _plugin.cancel(id: _weeklyId);

      if (p.getBool('notif_workout') ?? true) {
        await _daily(
          _workoutId,
          'Time to train',
          "Your workout is waiting. Let's go!",
          p.getInt('notif_hour') ?? 18,
          p.getInt('notif_minute') ?? 0,
        );
      }
      if (p.getBool('notif_streak') ?? true) {
        await _daily(
          _streakId,
          "Don't lose your streak",
          'Log a workout today to keep it going.',
          20,
          30,
          skipToday: skipStreakToday,
        );
      }
      if (p.getBool('notif_weekly') ?? false) {
        await _weekly(
          _weeklyId,
          'Your week in numbers',
          'Open YUSAGYM to see this week\'s progress.',
        );
      }
    } catch (e) {
      debugPrint('Reschedule failed: $e');
    }
  }

  Future<void> showTest() async {
    await init();
    if (!_ready) return;
    await _plugin.show(
      id: _testId,
      title: 'YUSAGYM',
      body: 'Notifications are working.',
      notificationDetails: _details,
    );
  }

  Future<void> _daily(int id, String title, String body, int hour, int minute,
      {bool skipToday = false}) {
    final now = tz.TZDateTime.now(tz.local);
    var when =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (skipToday || !when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _weekly(int id, String title, String body) {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, 19, 0);
    while (when.weekday != DateTime.sunday || !when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}