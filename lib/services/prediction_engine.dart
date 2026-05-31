import '../models/models.dart';

/// Advanced prediction engine for habit streaks and completion forecasting
/// Uses simple statistical models - no external APIs
class PredictionEngine {
  static final PredictionEngine _instance = PredictionEngine._();
  factory PredictionEngine() => _instance;
  PredictionEngine._();

  /// Predict probability of completing a habit today (0.0 - 1.0).
  /// Pass [forDate] to predict for a specific date (defaults to today).
  double predictTodayCompletion(Habit habit, {DateTime? forDate}) {
    if (habit.completionHistory.isEmpty) {
      // New habit - use schedule to estimate
      return habit.schedule.type == HabitScheduleType.everyday ? 0.7 : 0.5;
    }

    // Calculate base probability from historical data
    final pattern = _analyzeWeeklyPattern(habit);
    final targetDate = forDate ?? DateTime.now();
    final weekday = targetDate.weekday;
    final weekdayCompletions = pattern[weekday] ?? [];
    
    // If we've completed this weekday before, use that rate
    if (weekdayCompletions.isNotEmpty) {
      final completionRate = weekdayCompletions.where((c) => c).length / weekdayCompletions.length;
      // Boost if currently on streak, reduce if risk is high
      return (completionRate * 0.8 + 0.2).clamp(0.0, 1.0);
    }
    
    // Default to 70% for habits with history but no specific weekday data
    return 0.7;
  }

  /// Predict the likelihood of breaking a streak in the next N days
  List<StreakPrediction> predictStreakRisk(Habit habit, {int daysAhead = 7}) {
    final predictions = <StreakPrediction>[];
    final pattern = _analyzeWeeklyPattern(habit);
    
    if (habit.streak == 0) {
      // No streak to break
      return [];
    }

    for (int dayOffset = 1; dayOffset <= daysAhead; dayOffset++) {
      final futureDate = DateTime.now().add(Duration(days: dayOffset));
      final weekday = futureDate.weekday;
      
      // Calculate risk based on historical skip rate for this weekday
      final weekdayCompletions = pattern[weekday] ?? [];
      double skipRisk;
      
      if (weekdayCompletions.isEmpty) {
        // No specific data - use overall rate
        skipRisk = 0.15;
      } else {
        final skips = weekdayCompletions.where((c) => !c).length;
        skipRisk = skips / weekdayCompletions.length;
      }
      
      // Increase risk for longer streaks (pressure to maintain)
      final streakBonus = (habit.streak / 100 * 0.1).clamp(0.0, 0.15);
      skipRisk = (skipRisk + streakBonus).clamp(0.0, 1.0);
      
      predictions.add(StreakPrediction(
        date: futureDate,
        streakAtRisk: habit.streak,
        breakProbability: skipRisk,
        dayName: _getDayName(weekday),
        isWeekend: weekday == 6 || weekday == 7,
      ));
    }
    
    return predictions;
  }

  /// Predict XP you'll earn in the next N days based on current habits
  int predictWeeklyXp(List<Habit> habits, {int daysAhead = 7}) {
    int totalXp = 0;
    final now = DateTime.now();
    
    for (final habit in habits) {
      if (habit.isArchived) continue;
      
      for (int i = 0; i < daysAhead; i++) {
        final futureDate = now.add(Duration(days: i));
        if (!habit.schedule.shouldDoToday(futureDate)) continue;
        
        // Use probability weighted for this specific day
        final prob = predictTodayCompletion(habit, forDate: futureDate);
        totalXp += (habit.xpReward * prob).round();
      }
    }
    
    return totalXp;
  }

  /// Group habits by similarity in completion patterns
  List<HabitCluster> clusterHabits(List<Habit> habits) {
    final clusters = <HabitCluster>[];
    final morning = <Habit>[];
    final evening = <Habit>[];
    final inconsistent = <Habit>[];
    
    for (final habit in habits) {
      if (habit.isArchived || habit.completionHistory.isEmpty) continue;
      
      final pattern = _analyzeCompletionTime(habit);
      if (pattern == null) {
        inconsistent.add(habit);
      } else if (pattern >= 6 && pattern <= 11) {
        morning.add(habit);
      } else if (pattern >= 18 || pattern <= 2) {
        evening.add(habit);
      } else {
        inconsistent.add(habit);
      }
    }
    
    if (morning.isNotEmpty) {
      clusters.add(HabitCluster(
        name: 'Early Bird Habits',
        icon: '☀️',
        habits: morning,
        description: 'Habits typically completed in the morning',
      ));
    }
    
    if (evening.isNotEmpty) {
      clusters.add(HabitCluster(
        name: 'Night Owl Habits',
        icon: '🌙',
        habits: evening,
        description: 'Habits typically completed in the evening',
      ));
    }
    
    if (inconsistent.isNotEmpty) {
      clusters.add(HabitCluster(
        name: 'Flexible Timing',
        icon: '🔄',
        habits: inconsistent,
        description: 'Habits with varied completion times',
      ));
    }
    
    return clusters;
  }

  /// Find habits that tend to be completed together
  List<HabitGroup> findHabitGroups(List<Habit> habits) {
    // Simple correlation: habits completed on same days
    final groups = <HabitGroup>[];
    final processed = <String>{};
    
    for (final habitA in habits) {
      if (habitA.isArchived || processed.contains(habitA.id)) continue;
      
      final group = <Habit>[habitA];
      processed.add(habitA.id);
      
      for (final habitB in habits) {
        if (habitB.isArchived || habitA.id == habitB.id || processed.contains(habitB.id)) continue;
        
        // Check if they share completion days
        if (_habitsCorrelated(habitA, habitB)) {
          group.add(habitB);
          processed.add(habitB.id);
        }
      }
      
      if (group.length > 1) {
        groups.add(HabitGroup(
          name: 'Quest Combo',
          icon: '⚔️',
          habits: group,
          tip: 'Try linking these in a quest chain for bonus XP!',
        ));
      }
    }
    
    return groups;
  }

  /// Predict optimal habit difficulty balance
  HabitBalanceSuggestion getHabitBalanceSuggestion(List<Habit> habits) {
    final dailyHabits = habits.where((h) => h.type == HabitType.daily && !h.isArchived).toList();
    
    if (dailyHabits.isEmpty) {
      return HabitBalanceSuggestion(
        status: BalanceStatus.empty,
        message: 'Add some daily habits to get balance suggestions',
        suggestion: null,
      );
    }
    
    // Categorize by XP reward (proxy for difficulty)
    final easy = dailyHabits.where((h) => h.xpReward <= 15).length;
    final medium = dailyHabits.where((h) => h.xpReward > 15 && h.xpReward <= 30).length;
    final hard = dailyHabits.where((h) => h.xpReward > 30).length;
    
    if (easy > medium && easy > hard) {
      return HabitBalanceSuggestion(
        status: BalanceStatus.tooEasy,
        message: 'Your habits are mostly easy. Time to level up!',
        suggestion: 'Try adding some medium-difficulty habits for better XP growth.',
      );
    }
    
    if (hard > medium && hard > easy) {
      return HabitBalanceSuggestion(
        status: BalanceStatus.tooHard,
        message: 'Whoa, you\'ve got some challenging habits!',
        suggestion: 'Balance them with easier habits to maintain streaks under pressure.',
      );
    }
    
    if (dailyHabits.length > 7) {
      return HabitBalanceSuggestion(
        status: BalanceStatus.tooMany,
        message: 'You have ${dailyHabits.length} daily habits - that\'s a lot!',
        suggestion: 'Consider archiving some to focus on your most important ones.',
      );
    }
    
    return HabitBalanceSuggestion(
      status: BalanceStatus.good,
      message: 'Your habit mix looks solid 👍',
      suggestion: null,
    );
  }

  // Helper: Analyze completion pattern by weekday (returns map of weekday -> [completions per week])
  Map<int, List<bool>> _analyzeWeeklyPattern(Habit habit) {
    if (habit.completionHistory.isEmpty) return {};
    
    final now = DateTime.now();
    final weeksOfData = 8; // Look at last 8 weeks
    final pattern = <int, List<bool>>{};
    
    for (int w = 0; w < weeksOfData; w++) {
      final weekStart = now.subtract(Duration(days: w * 7 + now.weekday - 1));
      
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final day = weekStart.add(Duration(days: dayOffset));
        if (day.isAfter(now)) continue;
        
        final weekday = day.weekday;
        pattern.putIfAbsent(weekday, () => []);
        
        // Check if habit was completed on this day
        final completed = habit.completionHistory.any((c) =>
            c.year == day.year && c.month == day.month && c.day == day.day);
        pattern[weekday]!.add(completed);
      }
    }
    
    return pattern;
  }

  int? _analyzeCompletionTime(Habit habit) {
    if (habit.completionHistory.length < 5) return null;
    
    final hours = habit.completionHistory.map((c) => c.hour).toList();
    final sum = hours.reduce((a, b) => a + b);
    return (sum / hours.length).round();
  }

  bool _habitsCorrelated(Habit a, Habit b) {
    // Check if they tend to be completed on same days
    final aDays = <String>{};
    for (final c in a.completionHistory) {
      aDays.add('${c.year}-${c.month}-${c.day}');
    }
    
    int sameDays = 0;
    for (final c in b.completionHistory) {
      final key = '${c.year}-${c.month}-${c.day}';
      if (aDays.contains(key)) sameDays++;
    }
    
    // If they share >50% of b's completions, consider them correlated
    final correlationThreshold = b.completionHistory.length * 0.5;
    return sameDays > correlationThreshold && sameDays >= 2;
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}

class StreakPrediction {
  final DateTime date;
  final int streakAtRisk;
  final double breakProbability;
  final String dayName;
  final bool isWeekend;

  StreakPrediction({
    required this.date,
    required this.streakAtRisk,
    required this.breakProbability,
    required this.dayName,
    required this.isWeekend,
  });

  String get riskLabel {
    if (breakProbability < 0.2) return 'Low';
    if (breakProbability < 0.5) return 'Medium';
    if (breakProbability < 0.75) return 'High';
    return 'Critical';
  }
}

class HabitCluster {
  final String name;
  final String icon;
  final List<Habit> habits;
  final String description;

  HabitCluster({
    required this.name,
    required this.icon,
    required this.habits,
    required this.description,
  });
}

class HabitGroup {
  final String name;
  final String icon;
  final List<Habit> habits;
  final String tip;

  HabitGroup({
    required this.name,
    required this.icon,
    required this.habits,
    required this.tip,
  });
}

enum BalanceStatus { good, tooEasy, tooHard, tooMany, empty }

class HabitBalanceSuggestion {
  final BalanceStatus status;
  final String message;
  final String? suggestion;

  HabitBalanceSuggestion({
    required this.status,
    required this.message,
    required this.suggestion,
  });
}
