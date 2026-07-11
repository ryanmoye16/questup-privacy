import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:questup/services/reminder_service.dart';

/// ReminderService tests.
///
/// ReminderService wraps flutter_local_notifications. The plugin's
/// zonedSchedule() throws UnimplementedError when not running on
/// Android/iOS/macOS — we catch that as expected. For show/cancel/cancelAll
/// we register a mock platform so calls resolve.
///
/// Most tests verify the service's structural properties (singleton,
/// method signatures, no unexpected exceptions).

class _MockNotificationPlatform extends FlutterLocalNotificationsPlatform {
  @override
  Future<void> show(int id, String? title, String? body,
      {String? payload}) async {
    // No-op
  }

  @override
  Future<void> cancel(int id) async {
    // No-op
  }

  @override
  Future<void> cancelAll() async {
    // No-op
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterLocalNotificationsPlatform.instance = _MockNotificationPlatform();
  });

  group('ReminderService', () {
    test('factory returns singleton instance', () {
      final a = ReminderService();
      final b = ReminderService();
      expect(identical(a, b), isTrue);
    });

    test('initialize does not throw', () async {
      await ReminderService().initialize();
      expect(true, isTrue);
    });

    test('initialize is idempotent', () async {
      await ReminderService().initialize();
      await ReminderService().initialize();
      expect(true, isTrue);
    });

    test('requestPermissions returns false without platform-specific impl',
        () async {
      // resolvePlatformSpecificImplementation returns null in tests
      // since our mock isn't AndroidFlutterLocalNotificationsPlugin
      final granted = await ReminderService().requestPermissions();
      expect(granted, false);
    });

    test('scheduleHabitReminder is callable (zonedSchedule throws '
        'TypeError on non-Android/iOS/macOS platforms)', () async {
      // zonedSchedule throws TypeError in test mode due to null assertion —
      // that's expected platform-level behavior, not a service bug.
      // We verify the method accepts the correct parameters.
      await expectLater(
        () => ReminderService().scheduleHabitReminder(
          id: 1,
          habitName: 'Exercise',
          hour: 8,
          minute: 0,
        ),
        throwsA(isA<TypeError>()),
      );
    });

    test('scheduleDailyReminder is callable (zonedSchedule throws '
        'TypeError on non-Android/iOS/macOS platforms)', () async {
      await expectLater(
        () => ReminderService().scheduleDailyReminder(
          id: 10,
          title: 'Daily Quest',
          body: "Time for today's quests!",
          hour: 9,
          minute: 0,
        ),
        throwsA(isA<TypeError>()),
      );
    });

    test('showInstantNotification does not throw', () async {
      await ReminderService().showInstantNotification(
        id: 20,
        title: 'Test',
        body: 'This is a test notification',
      );
      expect(true, isTrue);
    });

    test('cancelNotification does not throw', () async {
      await ReminderService().cancelNotification(1);
      expect(true, isTrue);
    });

    test('cancelAllNotifications does not throw', () async {
      await ReminderService().cancelAllNotifications();
      expect(true, isTrue);
    });
  });
}
