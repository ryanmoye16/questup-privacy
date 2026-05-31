import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/models.dart';
import '../services/cloud_sync_service.dart';

class HabitProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  SharedPreferences? _prefs;
  static const String _habitsKey = 'habits';
  static const int _freeHabitLimit = 3; // Free users can have up to 3 habits
  Completer<void>? _loadCompleter;

  List<Habit> get habits => _habits;

  /// Waits for habits to finish loading
  Future<void> waitForLoad() async {
    if (_loadCompleter != null) return _loadCompleter!.future;
    // If already loaded (_prefs != null), return immediately
    if (_prefs != null) return Future.value();
    // Otherwise wait for the next load completion
    _loadCompleter = Completer<void>();
    return _loadCompleter!.future;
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
    _loadCompleter?.complete();
    _loadCompleter = null;
  }

  void _checkStreaks() {
    final now = DateTime.now();
    bool anyBroke = false;
    
    for (int i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (habit.type == HabitType.daily && habit.lastCompleted != null) {
        final daysSinceCompletion = now.difference(habit.lastCompleted!).inDays;
        if (daysSinceCompletion > 1) {
          _habits[i] = habit.copyWith(streak: 0);
          anyBroke = true;
        }
      }
    }
    
    if (anyBroke) {
      _saveHabits();
    }
  }

  /// Get count of missed daily habits (not completed yesterday).
  /// Called when app resumes to calculate health damage.
  /// A habit must have been created BEFORE today to be eligible
  /// (habits created today cannot be "missed" for yesterday).
  int getMissedDailyHabitsCount() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    int missed = 0;

    for (final habit in _habits) {
      if (habit.type == HabitType.daily && !habit.isArchived && habit.shouldShowToday()) {
        // Skip habits created today — they haven't had a full day to be "missed" yet
        final createdDate = DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day);
        if (!createdDate.isBefore(today)) continue;

        // Check if habit was completed yesterday
        bool completedYesterday = false;
        for (final completion in habit.completionHistory) {
          final completionDate = DateTime(completion.year, completion.month, completion.day);
          if (completionDate.isAtSameMomentAs(yesterday)) {
            completedYesterday = true;
            break;
          }
        }
        // Also check lastCompleted
        if (!completedYesterday && habit.lastCompleted != null) {
          final lastDate = DateTime(habit.lastCompleted!.year, habit.lastCompleted!.month, habit.lastCompleted!.day);
          // If last completion was before yesterday, it's missed
          if (lastDate.isBefore(yesterday)) {
            missed++;
          }
        } else if (!completedYesterday && habit.lastCompleted == null) {
          // Never completed — counts as missed only if it was created before today
          missed++;
        }
      }
    }
    return missed;
  }

  Future<void> _saveHabits() async {
    final habitsJson = jsonEncode(_habits.map((h) => h.toJson()).toList());
    await _prefs?.setString(_habitsKey, habitsJson);
    // Also sync to cloud
    await CloudSyncService.saveHabits(_habits);
  }

  static final FlutterLocalNotificationsPlugin _notifPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _notifInitialized = false;

  static Future<void> _ensureNotifInitialized() async {
    if (_notifInitialized) return;
    tz_data.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _notifPlugin.initialize(const InitializationSettings(
      android: android,
      iOS: ios,
    ));
    _notifInitialized = true;
  }

  /// Reschedule all habit reminders (call on app startup)
  static Future<void> rescheduleAllReminders(List<Habit> habits) async {
    await _ensureNotifInitialized();
    for (final h in habits) {
      if (h.reminderEnabled && !h.isArchived) {
        await _scheduleHabitReminder(h);
      }
    }
  }

  static Future<void> _scheduleHabitReminder(Habit h) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, h.reminderHour, h.reminderMinute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _notifPlugin.cancel(h.id.hashCode);
    await _notifPlugin.zonedSchedule(
      h.id.hashCode,
      'QuestUp Reminder',
      'Time to complete: ${h.name}',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_reminders', 'Habit Reminders',
          channelDescription: 'Daily reminders for your habits',
          importance: Importance.high, priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true, presentBadge: true, presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> _cancelHabitReminder(String habitId) async {
    await _notifPlugin.cancel(habitId.hashCode);
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await _saveHabits();
    if (habit.reminderEnabled) {
      try {
        await _scheduleHabitReminder(habit);
      } catch (e) {
        debugPrint('addHabit: failed to schedule reminder for ${habit.id}: $e');
      }
    }
    await _refreshWidgetData();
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
    
    for (final habit in sampleHabits) {
      _habits.add(habit);
    }
    await _saveHabits();
    notifyListeners();
  }

  /// Adds habits with realistic completion history for screenshots/demo.
  /// Safe to call multiple times — won't add if habits already exist.
  Future<void> addScreenshotHabits() async {
    if (_habits.isNotEmpty) return;
    final now = DateTime.now();

    // Generate completion history ending TODAY (so screenshots show activity)
    List<DateTime> makeHistory(int streakDays) {
      return List.generate(streakDays, (i) {
        // Last entry is today, work backwards
        final daysAgo = streakDays - 1 - i;
        return DateTime(now.year, now.month, now.day - daysAgo);
      });
    }

    final screenshotHabits = [
      Habit(
        name: 'Morning Workout',
        description: '30-minute workout to start the day strong',
        type: HabitType.daily,
        priority: HabitPriority.high,
        xpReward: 25,
        createdAt: now.subtract(const Duration(days: 30)),
        tags: ['health', 'fitness'],
        streak: 14,
        totalCompletions: 14,
        lastCompleted: now,
        completionHistory: makeHistory(14),
      ),
      Habit(
        name: 'Read 30 Minutes',
        description: 'Read a book or article for at least 30 minutes',
        type: HabitType.daily,
        priority: HabitPriority.medium,
        xpReward: 20,
        createdAt: now.subtract(const Duration(days: 20)),
        tags: ['learning', 'mind'],
        streak: 8,
        totalCompletions: 8,
        lastCompleted: now,
        completionHistory: makeHistory(8),
      ),
      Habit(
        name: 'Drink 8 Glasses of Water',
        description: 'Stay hydrated throughout the day',
        type: HabitType.daily,
        priority: HabitPriority.low,
        xpReward: 10,
        createdAt: now.subtract(const Duration(days: 15)),
        tags: ['health', 'wellness'],
        streak: 10,
        totalCompletions: 10,
        lastCompleted: now,
        completionHistory: makeHistory(10),
      ),
      Habit(
        name: 'Meditate',
        description: '10-minute mindfulness or meditation session',
        type: HabitType.daily,
        priority: HabitPriority.medium,
        xpReward: 15,
        createdAt: now.subtract(const Duration(days: 7)),
        tags: ['mind', 'wellness'],
        streak: 4,
        totalCompletions: 4,
        lastCompleted: now,
        completionHistory: makeHistory(4),
      ),
      Habit(
        name: 'Weekly Review',
        description: 'Review the week and plan ahead',
        type: HabitType.weekly,
        priority: HabitPriority.high,
        xpReward: 30,
        createdAt: now.subtract(const Duration(days: 60)),
        tags: ['productivity', 'planning'],
        streak: 3,
        totalCompletions: 3,
        lastCompleted: now,
        completionHistory: makeHistory(3),
      ),
    ];

    for (final habit in screenshotHabits) {
      _habits.add(habit);
    }
    await _saveHabits();
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _saveHabits();
      try {
        if (habit.reminderEnabled) {
          await _scheduleHabitReminder(habit);
        } else {
          await _cancelHabitReminder(habit.id);
        }
      } catch (e) {
        debugPrint('updateHabit: notification operation failed for ${habit.id}: $e');
      }
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String id) async {
    // Reminder cancellation is best-effort — deletion must proceed even if it fails
    // (e.g. MissingPluginException on devices where notifications aren't set up).
    try {
      await _cancelHabitReminder(id);
    } catch (e) {
      debugPrint('deleteHabit: failed to cancel reminder for $id: $e');
    }
    _habits.removeWhere((h) => h.id == id);
    await _saveHabits();
    notifyListeners();
  }

  Future<int> completeHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final now = DateTime.now();
      
      // Check if this completion is valid for the schedule
      if (!habit.schedule.isValidCompletion(now)) {
        // Still allow completion, but don't reward XP or streak for invalid days
        // This is a soft fail - user is doing the habit but on a non-scheduled day
        return 0;
      }
      
      // Check if already completed today (on same scheduled day type)
      if (_isSameDay(habit.lastCompleted, now)) {
        // Already completed today - no streak change, but still grant XP for engagement
        return habit.xpReward ~/ 2;
      }
      
      // Calculate new streak based on flexible scheduling
      int newStreak = _calculateStreak(habit, now);
      
      final updatedHabit = habit.copyWith(
        streak: newStreak,
        totalCompletions: habit.totalCompletions + 1,
        lastCompleted: now,
        completionHistory: [...habit.completionHistory, now],
      );
      _habits[index] = updatedHabit;
      await _saveHabits();
      notifyListeners();
      // Refresh home screen widget if used
      _refreshWidgetData();
      return habit.xpReward;
    }
    return 0;
  }

  Future<void> _refreshWidgetData() async {
    // Skip on web where widgets don't exist
    try {
      if (_habits.isEmpty) return;
      final prefs = await SharedPreferences.getInstance();
      final longestStreak = getLongestStreak();
      final todayCount = _habits.where((h) => h.isCompletedToday()).length;
      String nextHabit = 'Complete a quest!';
      for (final h in _habits) {
        if (!h.isArchived && !h.isCompletedToday()) {
          nextHabit = h.name;
          break;
        }
      }
      await prefs.setInt('widget_streak', longestStreak);
      await prefs.setInt('widget_completions_today', todayCount);
      await prefs.setString('widget_next_habit', nextHabit);
    } catch (e) {
      // Widget update is non-critical
    }
  }

  int _calculateStreak(Habit habit, DateTime now) {
    if (habit.lastCompleted == null) {
      return 1;
    }
    
    // For everyday habits, use traditional streak logic
    if (habit.schedule.type == HabitScheduleType.everyday) {
      if (_isYesterday(habit.lastCompleted, now)) {
        return habit.streak + 1;
      } else if (_isSameDay(habit.lastCompleted, now)) {
        return habit.streak;
      } else {
        return 1; // Streak broken
      }
    }
    
    // For flexible schedules, track based on schedule-specific logic
    final thisWeek = habit.getCompletionsThisWeek();
    
    if (habit.schedule.type == HabitScheduleType.severalDaysPerWeek) {
      // Check if we completed the target days this week
      final target = habit.schedule.targetDaysPerWeek ?? 3;
      // If we hit target yesterday, streak continues
      if (thisWeek.length >= target) {
        return habit.streak + 1;
      }
      return habit.streak; // Still building
    }
    
    if (habit.schedule.type == HabitScheduleType.specificDays) {
      // Check if all scheduled days up to today were completed
      final today = DateTime.now();
      int scheduledDaysUpToToday = 0;
      int completedDaysUpToToday = 0;
      
      for (final weekday in habit.schedule.specificWeekdays ?? []) {
        if (weekday > today.weekday) continue;
        scheduledDaysUpToToday++;
        if (thisWeek.any((d) => d.weekday == weekday)) {
          completedDaysUpToToday++;
        }
      }
      
      // If we've completed all scheduled days up to today, streak continues
      if (scheduledDaysUpToToday > 0 && 
          scheduledDaysUpToToday == completedDaysUpToToday) {
        return habit.streak + 1;
      }
      return habit.streak;
    }
    
    return 1;
  }

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isYesterday(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    final yesterday = b.subtract(const Duration(days: 1));
    return a.year == yesterday.year && a.month == yesterday.month && a.day == yesterday.day;
  }

  bool isCompletedToday(String habitId) {
    try {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      return _isSameDay(habit.lastCompleted, DateTime.now());
    } catch (_) {
      return false;
    }
  }

  /// Check if habit is on track for flexible schedule this week
  bool isHabitOnTrack(String habitId) {
    try {
      final habit = _habits.firstWhere((h) => h.id == habitId);
      return habit.isOnTrack();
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

  List<DateTime> getCompletionHistoryForDays(int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - days);
    final history = <DateTime>[];
    
    for (final habit in _habits) {
      for (final completion in habit.completionHistory) {
        if (completion.isAfter(start)) {
          history.add(completion);
        }
      }
    }
    
    return history;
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
      'rate': habitsForDay.isEmpty ? 100 : ((completions / habitsForDay.length) * 100).round(),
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
}
