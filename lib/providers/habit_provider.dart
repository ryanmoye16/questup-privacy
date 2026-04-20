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
      notifyListeners();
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
      final newStreak = _isSameDay(habit.lastCompleted, now) 
          ? habit.streak 
          : habit.streak + 1;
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

  bool isCompletedToday(String habitId) {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    return _isSameDay(habit.lastCompleted, DateTime.now());
  }

  int getCompletionRate() {
    if (_habits.isEmpty) return 0;
    final completedToday = dailyHabits.where((h) => isCompletedToday(h.id)).length;
    return ((completedToday / dailyHabits.length) * 100).round();
  }

  int getTotalStreak() {
    if (dailyHabits.isEmpty) return 0;
    return dailyHabits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
  }
}
