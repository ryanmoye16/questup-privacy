import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:questup/services/notification_service.dart';

/// NotificationService tests.
///
/// NotificationService delegates to ReminderService for initialize,
/// requestPermissions, and scheduleDailyReminder. We register a mock
/// platform so the plugin's state is initialized. zonedSchedule throws
/// UnimplementedError in test mode (expected).

class _MockNotificationPlatform extends FlutterLocalNotificationsPlatform {
  @override
  Future<void> show(int id, String? title, String? body,
      {String? payload,}) async {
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

  group('NotificationService', () {
    test('factory returns singleton instance', () {
      final a = NotificationService();
      final b = NotificationService();
      expect(identical(a, b), isTrue);
    });

    test('initialize does not throw', () async {
      await NotificationService().initialize();
      expect(true, isTrue);
    });

    test('initialize is idempotent', () async {
      await NotificationService().initialize();
      await NotificationService().initialize();
      expect(true, isTrue);
    });

    test('requestPermissions returns false without platform-specific impl',
        () async {
      final granted = await NotificationService().requestPermissions();
      expect(granted, false);
    });

    test('cancelAllNotifications does not throw', () async {
      await NotificationService().cancelAllNotifications();
      expect(true, isTrue);
    });

    test('cancelNotification does not throw', () async {
      await NotificationService().cancelNotification(42);
      expect(true, isTrue);
    });

    test('showInstantNotification does not throw', () async {
      await NotificationService().showInstantNotification(
        id: 1,
        title: 'Test',
        body: 'Test notification body',
      );
      expect(true, isTrue);
    });

    test('scheduleDailyReminder delegates to ReminderService '
        '(throws TypeError in test mode)', () async {
      // Like ReminderService.scheduleDailyReminder, this calls zonedSchedule
      // which throws TypeError on non-Android/iOS/macOS.
      await expectLater(
        () => NotificationService().scheduleDailyReminder(
          id: 1,
          title: 'Reminder',
          body: 'Time to quest!',
          hour: 8,
          minute: 0,
        ),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
