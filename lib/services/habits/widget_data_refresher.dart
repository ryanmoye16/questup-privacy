import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/storage_keys.dart';
import '../../models/models.dart';

/// Writes the small subset of habit data the home-screen widget reads
/// (longest streak, today's completions, next habit name) to
/// SharedPreferences. No-op on web (no widget).
class WidgetDataRefresher {
  const WidgetDataRefresher();

  Future<void> refresh(List<Habit> habits) async {
    try {
      if (habits.isEmpty) return;
      final prefs = await SharedPreferences.getInstance();
      final longestStreak = habits
          .map((h) => h.streak)
          .fold<int>(0, (a, b) => a > b ? a : b);
      final todayCount = habits.where((h) => h.isCompletedToday()).length;
      String nextHabit = 'Complete a quest!';
      for (final h in habits) {
        if (!h.isArchived && !h.isCompletedToday()) {
          nextHabit = h.name;
          break;
        }
      }
      await prefs.setInt(StorageKeys.widgetStreak, longestStreak);
      await prefs.setInt(StorageKeys.widgetCompletionsToday, todayCount);
      await prefs.setString(StorageKeys.widgetNextHabit, nextHabit);
    } catch (e) {
      // Widget update is non-critical.
      if (kDebugMode) {
        debugPrint('WidgetDataRefresher.refresh failed: $e');
      }
    }
  }
}
