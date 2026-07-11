import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/services/widget_service.dart';
import 'package:questup/constants/storage_keys.dart';

/// WidgetService tests.
///
/// WidgetService wraps the home_widget package (platform channel) and
/// SharedPreferences. We stub SharedPreferences and register a mock
/// platform channel for 'home_widget' so calls don't throw
/// MissingPluginException.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    // Stub the home_widget channel so it doesn't throw MissingPluginException
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      (MethodCall methodCall) async {
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      null,
    );
  });

  group('WidgetService', () {
    test('updateWidgetData saves data to SharedPreferences', () async {
      await WidgetService.updateWidgetData(
        level: 5,
        streak: 10,
        completionsToday: 3,
        nextHabitName: 'Exercise',
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(StorageKeys.widgetLevel), 5);
      expect(prefs.getInt(StorageKeys.widgetStreak), 10);
      expect(prefs.getInt(StorageKeys.widgetCompletionsToday), 3);
      expect(prefs.getString(StorageKeys.widgetNextHabit), 'Exercise');
    });

    test('updateWidgetData handles zero values', () async {
      await WidgetService.updateWidgetData(
        level: 0,
        streak: 0,
        completionsToday: 0,
        nextHabitName: 'Add your first quest!',
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(StorageKeys.widgetLevel), 0);
      expect(prefs.getInt(StorageKeys.widgetStreak), 0);
      expect(prefs.getInt(StorageKeys.widgetCompletionsToday), 0);
      expect(prefs.getString(StorageKeys.widgetNextHabit),
          'Add your first quest!');
    });

    test('dispose does not throw', () async {
      await WidgetService.dispose();
      expect(true, isTrue);
    });
  });
}
