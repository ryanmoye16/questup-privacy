import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/cloud_sync_service.dart';
import '../services/habits/streak_calculator.dart';
import '../services/habits/habit_reminder_scheduler.dart';
import '../services/habits/missed_habits_counter.dart';
import '../services/habits/widget_data_refresher.dart';
import '../constants/storage_keys.dart';
import '../constants/game_balance.dart';

class HabitProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  SharedPreferences? _prefs;
  static const String _habitsKey = StorageKeys.habits;
  static const int _freeHabitLimit = GameBalance.freeHabitLimit;
  Completer<void>? _loadCompleter;

  final StreakCalculator _streak = const StreakCalculator();
  final MissedHabitsCounter _missed = const MissedHabitsCounter();
  final WidgetDataRefresher _widgetData = const WidgetDataRefresher();

  List<Habit> get habits => _habits;

  /// Waits for habits to finish loading.
  ///
  /// If loading is already complete, returns immediately. Otherwise waits
  /// for the in-flight [_loadHabits] call to finish.
  Future<void> waitForLoad() async {
    if (_loadCompleter != null) return _loadCompleter!.future;
    // Create a completer so callers can await it.
    _loadCompleter = Completer<void>();
    // If loading already finished, complete immediately.
    if (_prefs != null) {
      _loadCompleter!.complete();
    }
    return _loadCompleter!.future;
  }

  /// Completes the load completer if it exists, then clears it.
  void _completeLoad() {
    if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
      _loadCompleter!.complete();
    }
    _loadCompleter = null;
  }

  /// Habits that should show today based on schedule
  List<Habit> get habitsForToday =>
      _habits.where((h) => h.shouldShowToday()).toList();

  /// Daily habits (type=daily, not archived) that should show today
  List<Habit> get dailyHabits =>
      habitsForToday.where((h) => h.type == HabitType.daily).toList();

  /// Weekly habits that should show today
  List<Habit> get weeklyHabits =>
      habitsForToday.where((h) => h.type == HabitType.weekly).toList();

  /// Todo items that should show today
  List<Habit> get todos =>
      habitsForToday.where((h) => h.type == HabitType.todo).toList();

  /// Number of active (non-archived) habits
  int get activeHabitCount => _habits.where((h) => !h.isArchived).length;

  /// True if free user has hit their habit limit
  bool get isAtHabitLimit => activeHabitCount >= _freeHabitLimit;

  HabitProvider() {
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    _prefs = await SharedPreferences.getInstance();
    final habitsJson = _prefs?.getString(_habitsKey);
    if (habitsJson != null) {
      final List<dynamic> decoded = jsonDecode(habitsJson);
      _habits = decoded.map((e) => Habit.fromJson(e)).toList();
      _checkStreaks();
      notifyListeners();
    }
    _completeLoad();
  }

  void _checkStreaks() {
    final now = DateTime.now();
    bool anyBroke = false;

    for (int i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (_streak.shouldResetForBrokenStreak(habit: habit, now: now)) {
        _habits[i] = habit.copyWith(streak: 0);
        anyBroke = true;
      }
    }

    if (anyBroke) {
      _saveHabits();
    }
  }

  /// Get count of missed daily habits (not completed yesterday).
  /// Called when app resumes to calculate health damage.
  int getMissedDailyHabitsCount() {
    return _missed.count(habits: _habits, now: DateTime.now());
  }

  Future<void> _saveHabits() async {
    final habitsJson = jsonEncode(_habits.map((h) => h.toJson()).toList());
    await _prefs?.setString(_habitsKey, habitsJson);
    // Also sync to cloud
    await CloudSyncService.saveHabits(_habits);
  }

  /// Reschedule all habit reminders (call on app startup)
  static Future<void> rescheduleAllReminders(List<Habit> habits) {
    return HabitReminderScheduler.rescheduleAll(habits);
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await _saveHabits();
    if (habit.reminderEnabled) {
      try {
        await HabitReminderScheduler.schedule(habit);
      } catch (e) {
        debugPrint('addHabit: failed to schedule reminder for ${habit.id}: $e');
      }
    }
    await _widgetData.refresh(_habits);
    notifyListeners();
  }

  Future<void> addSampleHabitsIfEmpty() async {
    if (_habits.isNotEmpty) return;

    // Add 3 sample habits to help new users get started
    final now = DateTime.now();
    final sampleHabits = [
      Habit(
        name: 'Morning Walk',
        description: 'Take a 10-minute walk to start your day',
        type: HabitType.daily,
        xpReward: 15,
        createdAt: now,
        tags: ['health', 'morning'],
      ),
      Habit(
        name: 'Read 10 Pages',
        description: 'Read any book for at least 10 minutes',
        type: HabitType.daily,
        xpReward: 20,
        createdAt: now,
        tags: ['learning', 'evening'],
      ),
      Habit(
        name: 'Drink Water',
        description: 'Drink at least 8 glasses of water today',
        type: HabitType.daily,
        xpReward: 10,
        createdAt: now,
        tags: ['health', 'hydration'],
      ),
    ];

    _habits.addAll(sampleHabits);
    await _saveHabits();
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    await _saveHabits();
    try {
      if (habit.reminderEnabled) {
        await HabitReminderScheduler.schedule(habit);
      } else {
        await HabitReminderScheduler.cancel(habit.id);
      }
    } catch (e) {
      debugPrint('updateHabit: notification operation failed for ${habit.id}: $e');
    }
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    // Reminder cancellation is best-effort — deletion must proceed even if it fails.
    try {
      await HabitReminderScheduler.cancel(id);
    } catch (e) {
      debugPrint('deleteHabit: failed to cancel reminder for $id: $e');
    }
    _habits.removeWhere((h) => h.id == id);
    await _saveHabits();
    notifyListeners();
  }

  Future<int> completeHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return 0;
    final habit = _habits[index];
    final now = DateTime.now();

    // Check if this completion is valid for the schedule
    if (!habit.schedule.isValidCompletion(now)) {
      // Still allow completion, but don't reward XP or streak for invalid days.
      // This is a soft fail — user is doing the habit but on a non-scheduled day.
      return 0;
    }

    // Already completed today → no streak change, but still grant XP for engagement
    if (_isSameDay(habit.lastCompleted, now)) {
      return habit.xpReward ~/ 2;
    }

    final newStreak = _streak.calculateStreak(habit: habit, now: now);
    _habits[index] = habit.copyWith(
      streak: newStreak,
      totalCompletions: habit.totalCompletions + 1,
      lastCompleted: now,
      completionHistory: [...habit.completionHistory, now],
    );
    await _saveHabits();
    notifyListeners();
    await _widgetData.refresh(_habits);
    return habit.xpReward;
  }

  bool isCompletedToday(String habitId) {
    try {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      return _isSameDay(habit.lastCompleted, DateTime.now());
    } catch (_) {
      return false;
    }
  }

  int getCompletionRate() {
    if (dailyHabits.isEmpty) return 0;
    final completedToday = dailyHabits.where((h) => isCompletedToday(h.id)).length;
    return ((completedToday / dailyHabits.length) * 100).round();
  }

  /// Get overall progress for today considering flexible schedules
  /// Returns percentage of scheduled completions done today
  int getTodayProgress() {
    final todayHabits = habitsForToday.where((h) => h.type == HabitType.daily).toList();
    if (todayHabits.isEmpty) return 0;

    int completed = 0;
    int scheduled = 0;

    for (final habit in todayHabits) {
      if (habit.schedule.shouldDoToday(DateTime.now())) {
        scheduled++;
        if (isCompletedToday(habit.id)) {
          completed++;
        }
      }
    }

    if (scheduled == 0) return 100; // No habits scheduled today
    return ((completed / scheduled) * 100).round();
  }

  int getTotalStreak() {
    if (dailyHabits.isEmpty) return 0;
    return dailyHabits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
  }

  int getLongestStreak() {
    if (_habits.isEmpty) return 0;
    return _habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
  }

  int getTotalCompletions() {
    return _habits.fold(0, (sum, h) => sum + h.totalCompletions);
  }

  int getMissedDaysCount(String habitId) {
    try {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      if (habit.lastCompleted == null) return 0;

      final now = DateTime.now();
      final daysSince = now.difference(habit.lastCompleted!).inDays;
      return daysSince > 0 ? daysSince - 1 : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Get habit completion stats for a specific day
  Map<String, dynamic> getDayStats(DateTime day) {
    final habitsForDay = _habits.where((h) => h.schedule.shouldDoToday(day)).toList();
    final completions = habitsForDay.where((h) {
      return h.completionHistory.any((d) => _isSameDay(d, day));
    }).length;

    return {
      'total': habitsForDay.length,
      'completed': completions,
      'rate': habitsForDay.isEmpty
          ? 100
          : ((completions / habitsForDay.length) * 100).round(),
    };
  }

  /// Get weekly summary with completion rates per day
  List<Map<String, dynamic>> getWeeklySummary() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return List.generate(7, (index) {
      final day = startOfWeek.add(Duration(days: index));
      return getDayStats(day);
    });
  }

  /// Count total habit completions within a date range (for season tracking).
  int getSeasonCompletionCount(DateTime seasonStart, DateTime seasonEnd) {
    int count = 0;
    final now = DateTime.now();
    for (final habit in _habits) {
      for (final completed in habit.completionHistory) {
        if ((completed.isAfter(seasonStart) || completed.isAtSameMomentAs(seasonStart)) &&
            (completed.isBefore(seasonEnd) || completed.isAtSameMomentAs(seasonEnd)) &&
            completed.isBefore(now)) {
          count++;
        }
      }
    }
    return count;
  }

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
