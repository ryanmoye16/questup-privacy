import '../models/models.dart';

/// On-device habit insights engine
/// Uses pattern analysis to provide smart suggestions and streak predictions
/// NO external API calls - all analysis is local
class InsightsEngine {
  static final InsightsEngine _instance = InsightsEngine._();
  factory InsightsEngine() => _instance;
  InsightsEngine._();

  /// Analyze habits and generate insights
  List<HabitInsight> generateInsights(List<Habit> habits) {
    final insights = <HabitInsight>[];
    
    for (final habit in habits) {
      if (habit.type != HabitType.daily || habit.isArchived) continue;
      
      // Streak risk analysis
      final risk = calculateStreakRisk(habit);
      if (risk > 0.3) {
        insights.add(HabitInsight(
          type: InsightType.streakRisk,
          habitId: habit.id,
          habitName: habit.name,
          message: _getRiskMessage(habit, risk),
          severity: risk > 0.7 ? InsightSeverity.high : (risk > 0.5 ? InsightSeverity.medium : InsightSeverity.low),
          data: {'riskScore': risk},
        ));
      }
      
      // Pattern analysis
      final pattern = analyzeCompletionPattern(habit);
      if (pattern.weakDays.isNotEmpty) {
        insights.add(HabitInsight(
          type: InsightType.patternDetected,
          habitId: habit.id,
          habitName: habit.name,
          message: 'You skip "${habit.name}" ${pattern.skipRate}% of ${pattern.weakDaysLabel}',
          severity: pattern.skipRate > 50 ? InsightSeverity.medium : InsightSeverity.low,
          data: pattern.toMap(),
        ));
      }
      
      // Best time analysis
      if (pattern.avgCompletionHour != null) {
        insights.add(HabitInsight(
          type: InsightType.timeInsight,
          habitId: habit.id,
          habitName: habit.name,
          message: 'You usually complete "${habit.name}" around ${_formatHour(pattern.avgCompletionHour!)}',
          severity: InsightSeverity.low,
          data: {'hour': pattern.avgCompletionHour},
        ));
      }
    }
    
    // Overall habit health
    final overallHealth = _calculateOverallHealth(habits);
    if (overallHealth < 0.5) {
      insights.add(HabitInsight(
        type: InsightType.generalHealth,
        habitId: null,
        habitName: null,
        message: 'Your habit completion rate is ${(overallHealth * 100).round()}%. Consider focusing on fewer habits for better streaks.',
        severity: InsightSeverity.medium,
        data: {'healthScore': overallHealth},
      ));
    }
    
    return insights;
  }

  /// Calculate risk score (0.0 - 1.0) for breaking a streak
  double calculateStreakRisk(Habit habit) {
    if (habit.streak == 0) return 0.0;
    if (habit.completionHistory.isEmpty) return 0.0;
    
    final pattern = analyzeCompletionPattern(habit);
    
    // Higher skip rate = higher risk
    final skipRisk = pattern.skipRate / 100;
    
    // Recent completion pattern matters more
    final recentCompletions = _getRecentCompletions(habit);
    final recentRate = recentCompletions.isEmpty 
        ? 0.5 
        : _calculateCompletionRate(recentCompletions);
    final recentRisk = 1 - recentRate;
    
    // Weight recent behavior more heavily
    return (skipRisk * 0.3 + recentRisk * 0.7).clamp(0.0, 1.0);
  }

  /// Get personalized tip for a habit
  String? getSmartTip(Habit habit) {
    if (habit.completionHistory.length < 5) {
      return 'Keep going! Need ${5 - habit.completionHistory.length} more completions for smart insights.';
    }
    
    final pattern = analyzeCompletionPattern(habit);
    final risk = calculateStreakRisk(habit);
    
    if (risk > 0.7) {
      return '⚠️ Your "${habit.name}" streak is at risk! Try completing it earlier today.';
    }
    
    if (pattern.weakDays.isNotEmpty && pattern.skipRate > 40) {
      return '💡 "${habit.name}" is hardest on ${pattern.weakDaysLabel}. Plan ahead for those days.';
    }
    
    if (habit.streak > 7 && risk < 0.3) {
      return '🔥 ${habit.streak}-day streak! You\'re in the habit zone.';
    }
    
    if (pattern.avgCompletionHour != null) {
      final hour = pattern.avgCompletionHour!;
      if (hour > 20) {
        return '🌙 You do "${habit.name}" late at night. Consider moving it earlier for better sleep.';
      } else if (hour < 8) {
        return '☀️ You\'re an early bird for "${habit.name}"! Consistency is key.';
      }
    }
    
    return null;
  }

  CompletionPattern analyzeCompletionPattern(Habit habit) {
    if (habit.completionHistory.isEmpty) {
      return CompletionPattern();
    }
    
    // Analyze by weekday
    final weekdayCounts = <int, int>{};
    final weekdayCompletions = <int, List<DateTime>>{};
    for (int i = 1; i <= 7; i++) {
      weekdayCounts[i] = 0;
      weekdayCompletions[i] = [];
    }
    
    int totalCompletions = 0;
    int sumHour = 0;
    int hourCount = 0;
    
    for (final completion in habit.completionHistory) {
      final weekday = completion.weekday;
      weekdayCounts[weekday] = (weekdayCounts[weekday] ?? 0) + 1;
      weekdayCompletions[weekday]!.add(completion);
      totalCompletions++;
      
      if (completion.hour >= 0) {
        sumHour += completion.hour;
        hourCount++;
      }
    }
    
    // Find weak days (skipped more than expected)
    final weakDays = <int>[];
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayLabels = <String>[];
    
    for (int i = 1; i <= 7; i++) {
      final count = weekdayCounts[i] ?? 0;
      // If this weekday appears in <30% of weeks with this habit
      if (count > 0) {
        // Calculate actual weeks of data from the date range
        final earliest = habit.completionHistory
            .reduce((a, b) => a.isBefore(b) ? a : b);
        final daysSpan = DateTime.now().difference(earliest).inDays + 1;
        final weeksSpan = (daysSpan / 7).ceil().toDouble();
        final expectedPerWeek =
            weeksSpan > 0 ? totalCompletions / weeksSpan : totalCompletions.toDouble();
        if (count < expectedPerWeek * 0.3) {
          weakDays.add(i);
          dayLabels.add(dayNames[i - 1]);
        }
      }
    }
    
    // Calculate skip rate
    final skipRate = habit.streak > 0 
        ? ((habit.totalCompletions - habit.streak) / habit.totalCompletions * 100).round()
        : 0;
    
    return CompletionPattern(
      totalCompletions: totalCompletions,
      skipRate: skipRate,
      weakDays: weakDays,
      weakDaysLabel: dayLabels.join(', '),
      avgCompletionHour: hourCount > 0 ? (sumHour / hourCount).round() : null,
    );
  }

  List<DateTime> _getRecentCompletions(Habit habit) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return habit.completionHistory
        .where((d) => d.isAfter(weekAgo))
        .toList();
  }

  double _calculateCompletionRate(List<DateTime> completions) {
    if (completions.isEmpty) return 0.0;
    final uniqueDays = <String>{};
    for (final c in completions) {
      uniqueDays.add('${c.year}-${c.month}-${c.day}');
    }
    // Assume roughly daily habit
    final daysCovered = uniqueDays.length;
    final daysSinceFirst = DateTime.now().difference(completions.first).inDays + 1;
    return (daysCovered / daysSinceFirst).clamp(0.0, 1.0);
  }

  double _calculateOverallHealth(List<Habit> habits) {
    final dailyHabits = habits.where((h) => h.type == HabitType.daily && !h.isArchived).toList();
    if (dailyHabits.isEmpty) return 1.0;
    
    double totalHealth = 0;
    for (final habit in dailyHabits) {
      if (habit.totalCompletions == 0) {
        totalHealth += 0.5; // New habit neutral
      } else {
        // Higher streak ratio = healthier
        final ratio = habit.streak / habit.totalCompletions;
        totalHealth += ratio;
      }
    }
    
    return totalHealth / dailyHabits.length;
  }

  String _getRiskMessage(Habit habit, double risk) {
    if (risk > 0.8) {
      return '🚨 "${habit.name}" is in serious danger of a streak break!';
    } else if (risk > 0.6) {
      return '⚠️ Your ${habit.streak}-day streak on "${habit.name}" needs attention.';
    } else {
      return '📊 "${habit.name}" has some variability — ${(risk * 100).round()}% break risk.';
    }
  }

  String _formatHour(int hour) {
    if (hour == 0 || hour == 24) return 'midnight';
    if (hour == 12) return 'noon';
    if (hour < 12) return '$hour AM';
    return '${hour - 12} PM';
  }
}

enum InsightType { streakRisk, patternDetected, timeInsight, generalHealth }

enum InsightSeverity { low, medium, high }

class HabitInsight {
  final InsightType type;
  final String? habitId;
  final String? habitName;
  final String message;
  final InsightSeverity severity;
  final Map<String, dynamic> data;

  HabitInsight({
    required this.type,
    required this.habitId,
    required this.habitName,
    required this.message,
    required this.severity,
    required this.data,
  });
}

class CompletionPattern {
  final int totalCompletions;
  final int skipRate;
  final List<int> weakDays;
  final String weakDaysLabel;
  final int? avgCompletionHour;

  CompletionPattern({
    this.totalCompletions = 0,
    this.skipRate = 0,
    this.weakDays = const [],
    this.weakDaysLabel = '',
    this.avgCompletionHour,
  });

  Map<String, dynamic> toMap() => {
    'totalCompletions': totalCompletions,
    'skipRate': skipRate,
    'weakDays': weakDays,
    'avgCompletionHour': avgCompletionHour,
  };
}
