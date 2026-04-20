import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class HabitProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  SharedPreferences? _prefs;
  static const String _habitsKey = 'habits';

  List<Habit> get habits => _habits;
  
  List<Habit> get dailyHabits => 
      _habits.where((h) => h.type == HabitType.daily && !h.isArchived).toList();
  
  List<Habit> get weeklyHabits => 
      _habits.where((h) => h.type == HabitType.weekly && !h.isArchived).toList();
  
  List<Habit> get todos => 
      _habits.where((h) => h.type == HabitType.todo && !h.isArchived).toList();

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

  Future<void> _saveHabits() async {
    final habitsJson = jsonEncode(_habits.map((h) => h.toJson()).toList());
    await _prefs?.setString(_habitsKey, habitsJson);
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await _saveHabits();
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _saveHabits();
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await _saveHabits();
    notifyListeners();
  }

  Future<int> completeHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      final now = DateTime.now();
      
      int newStreak;
      if (_isSameDay(habit.lastCompleted, now)) {
        // Already completed today - no streak change
        newStreak = habit.streak;
      } else if (_isYesterday(habit.lastCompleted, now)) {
        // Completed yesterday, streak continues
        newStreak = habit.streak + 1;
      } else if (habit.lastCompleted == null) {
        // First completion ever
        newStreak = 1;
      } else {
        // Missed days, streak restarts
        newStreak = 1;
      }
      
      final updatedHabit = habit.copyWith(
        streak: newStreak,
        totalCompletions: habit.totalCompletions + 1,
        lastCompleted: now,
        completionHistory: [...habit.completionHistory, now],
      );
      _habits[index] = updatedHabit;
      await _saveHabits();
      notifyListeners();
      return habit.xpReward;
    }
    return 0;
  }

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isYesterday(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    final yesterday = DateTime(b.year, b.month, b.day - 1);
    return a.year == yesterday.year && a.month == yesterday.month && a.day == yesterday.day;
  }

  bool isCompletedToday(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    return _isSameDay(habit.lastCompleted, DateTime.now());
  }

  int getCompletionRate() {
    if (dailyHabits.isEmpty) return 0;
    final completedToday = dailyHabits.where((h) => isCompletedToday(h.id)).length;
    return ((completedToday / dailyHabits.length) * 100).round();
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
    final habit = _habits.firstWhere((h) => h.id == habitId);
    if (habit.lastCompleted == null) return 0;
    
    final now = DateTime.now();
    final daysSince = now.difference(habit.lastCompleted!).inDays;
    return daysSince > 0 ? daysSince - 1 : 0;
  }
}
