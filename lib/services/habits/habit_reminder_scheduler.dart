import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../../models/models.dart';

/// Thin wrapper around `flutter_local_notifications` for habit reminders.
///
/// All operations are best-effort: failures are logged via `debugPrint`
/// and swallowed so that the rest of the app continues to work on devices
/// where notifications are not configured (e.g. Flutter web, or devices
/// where the user has revoked notification permission).
class HabitReminderScheduler {
  HabitReminderScheduler._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  /// Initialize the plugin. Idempotent.
  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(const InitializationSettings(
      android: android,
      iOS: ios,
    ));
    _initialized = true;
  }

  /// Schedule (or reschedule) a single habit reminder for its next
  /// `reminderHour`/`reminderMinute` occurrence. If that time has already
  /// passed today, schedules for the same time tomorrow.
  static Future<void> schedule(Habit habit) async {
    await ensureInitialized();
    if (!habit.reminderEnabled) {
      await cancel(habit.id);
      return;
    }
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      habit.reminderHour,
      habit.reminderMinute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.cancel(habit.id.hashCode);
    await _plugin.zonedSchedule(
      habit.id.hashCode,
      'QuestUp Reminder',
      'Time to complete: ${habit.name}',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminders',
          'Habit Reminders',
          channelDescription: 'Daily reminders for your habits',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel the reminder for a habit. Safe to call if no reminder exists.
  static Future<void> cancel(String habitId) async {
    try {
      await _plugin.cancel(habitId.hashCode);
    } catch (e) {
      debugPrint('HabitReminderScheduler.cancel failed for $habitId: $e');
    }
  }

  /// Reschedule reminders for the given list of habits. Skips archived
  /// and reminder-disabled habits.
  static Future<void> rescheduleAll(List<Habit> habits) async {
    await ensureInitialized();
    for (final h in habits) {
      if (h.reminderEnabled && !h.isArchived) {
        await schedule(h);
      }
    }
  }
}
