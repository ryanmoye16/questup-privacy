import 'dart:async';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';

class WidgetService {
  static const String androidWidgetName = 'QuestUpWidgetProvider';

  // Store the widget click subscription to prevent memory leaks
  static StreamSubscription<Uri?>? _widgetClickedSubscription;

  /// Save widget data that will be displayed in the home screen widget
  static Future<void> updateWidgetData({
    required int level,
    required int streak,
    required int completionsToday,
    required String nextHabitName,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Save data that widget will read
    await prefs.setInt('widget_level', level);
    await prefs.setInt('widget_streak', streak);
    await prefs.setInt('widget_completions_today', completionsToday);
    await prefs.setString('widget_next_habit', nextHabitName);

    // Update the widget via home_widget package
    await HomeWidget.saveWidgetData<Map<String, dynamic>>(
      'widget_data',
      {
        'level': level,
        'streak': streak,
        'completionsToday': completionsToday,
        'nextHabit': nextHabitName,
      },
    );

    // Tell Android to update the widget
    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
    );
  }

  /// Get data for widget from current app state
  static Future<void> refreshWidgetData(HabitProvider habitProvider, UserProvider userProvider) async {
    final habits = habitProvider.habits;
    final user = userProvider.user;

    // Find next incomplete habit
    String nextHabit = 'Add your first quest!';
    for (final habit in habits) {
      if (!habit.isArchived && !habit.isCompletedToday()) {
        nextHabit = habit.name;
        break;
      }
    }

    // Calculate today's completions
    final completionsToday = habits.where((h) => h.isCompletedToday()).length;

    // Get longest streak
    final longestStreak = habitProvider.getLongestStreak();

    await updateWidgetData(
      level: user.level,
      streak: longestStreak,
      completionsToday: completionsToday,
      nextHabitName: nextHabit,
    );
  }

  /// Clean up resources - call when shutting down the service
  static Future<void> dispose() async {
    await _widgetClickedSubscription?.cancel();
    _widgetClickedSubscription = null;
  }
}
