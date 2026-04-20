import 'package:flutter/foundation.dart';
import '../models/models.dart';

class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int xpReward;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.xpReward = 50,
  });
}

class AchievementService extends ChangeNotifier {
  static final AchievementService _instance = AchievementService._();
  factory AchievementService() => _instance;
  AchievementService._();

  final List<Achievement> _allAchievements = const [
    Achievement(
      id: 'first_quest',
      name: 'First Steps',
      description: 'Complete your first quest',
      icon: '🎯',
      xpReward: 25,
    ),
    Achievement(
      id: 'streak_3',
      name: 'Getting Warmed Up',
      description: 'Maintain a 3-day streak',
      icon: '🔥',
      xpReward: 50,
    ),
    Achievement(
      id: 'streak_7',
      name: 'Week Warrior',
      description: 'Maintain a 7-day streak',
      icon: '💪',
      xpReward: 100,
    ),
    Achievement(
      id: 'streak_30',
      name: 'Unstoppable',
      description: 'Maintain a 30-day streak',
      icon: '⚡',
      xpReward: 500,
    ),
    Achievement(
      id: 'quests_10',
      name: 'Getting Things Done',
      description: 'Complete 10 quests total',
      icon: '🏆',
      xpReward: 75,
    ),
    Achievement(
      id: 'quests_50',
      name: 'Productivity Machine',
      description: 'Complete 50 quests total',
      icon: '🚀',
      xpReward: 200,
    ),
    Achievement(
      id: 'quests_100',
      name: 'Quest Master',
      description: 'Complete 100 quests total',
      icon: '👑',
      xpReward: 500,
    ),
    Achievement(
      id: 'level_5',
      name: 'Rising Star',
      description: 'Reach level 5',
      icon: '⭐',
      xpReward: 100,
    ),
    Achievement(
      id: 'level_10',
      name: 'Adventurer',
      description: 'Reach level 10',
      icon: '🌟',
      xpReward: 250,
    ),
    Achievement(
      id: 'level_25',
      name: 'Veteran',
      description: 'Reach level 25',
      icon: '🎖️',
      xpReward: 500,
    ),
    Achievement(
      id: 'daily_5',
      name: 'Daily Devotee',
      description: 'Have 5 daily habits active',
      icon: '📅',
      xpReward: 75,
    ),
    Achievement(
      id: 'perfect_day',
      name: 'Perfect Day',
      description: 'Complete all daily quests in one day',
      icon: '✨',
      xpReward: 100,
    ),
    Achievement(
      id: 'comeback',
      name: 'Comeback Kid',
      description: 'Return after missing a day and complete a quest',
      icon: '🌈',
      xpReward: 50,
    ),
    Achievement(
      id: 'early_bird',
      name: 'Early Bird',
      description: 'Complete a quest before 9am',
      icon: '🐦',
      xpReward: 50,
    ),
    Achievement(
      id: 'night_owl',
      name: 'Night Owl',
      description: 'Complete a quest after 9pm',
      icon: '🦉',
      xpReward: 50,
    ),
  ];

  List<Achievement> get allAchievements => _allAchievements;

  List<String> checkNewAchievements({
    required UserProfile user,
    required List<Habit> habits,
    required int previousLongestStreak,
  }) {
    final newOnes = <String>[];
    final longestStreak = habits.fold<int>(0, (max, h) => h.streak > max ? h.streak : max);
    final totalCompletions = habits.fold<int>(0, (sum, h) => sum + h.totalCompletions);
    final dailyCount = habits.where((h) => h.type == HabitType.daily && !h.isArchived).length;

    // Check each achievement
    if (totalCompletions >= 1 && !user.achievements.contains('first_quest')) {
      newOnes.add('first_quest');
    }
    if (longestStreak >= 3 && !user.achievements.contains('streak_3')) {
      newOnes.add('streak_3');
    }
    if (longestStreak >= 7 && !user.achievements.contains('streak_7')) {
      newOnes.add('streak_7');
    }
    if (longestStreak >= 30 && !user.achievements.contains('streak_30')) {
      newOnes.add('streak_30');
    }
    if (totalCompletions >= 10 && !user.achievements.contains('quests_10')) {
      newOnes.add('quests_10');
    }
    if (totalCompletions >= 50 && !user.achievements.contains('quests_50')) {
      newOnes.add('quests_50');
    }
    if (totalCompletions >= 100 && !user.achievements.contains('quests_100')) {
      newOnes.add('quests_100');
    }
    if (user.level >= 5 && !user.achievements.contains('level_5')) {
      newOnes.add('level_5');
    }
    if (user.level >= 10 && !user.achievements.contains('level_10')) {
      newOnes.add('level_10');
    }
    if (user.level >= 25 && !user.achievements.contains('level_25')) {
      newOnes.add('level_25');
    }
    if (dailyCount >= 5 && !user.achievements.contains('daily_5')) {
      newOnes.add('daily_5');
    }
    if (user.longestStreak > previousLongestStreak && previousLongestStreak == 0 && longestStreak >= 1) {
      if (!user.achievements.contains('comeback')) {
        newOnes.add('comeback');
      }
    }

    return newOnes;
  }

  List<String> checkTimeBasedAchievements() {
    final newOnes = <String>[];
    final hour = DateTime.now().hour;

    if (hour < 9) {
      newOnes.add('early_bird');
    }
    if (hour >= 21) {
      newOnes.add('night_owl');
    }

    return newOnes;
  }

  List<String> checkPerfectDayAchievement(List<Habit> dailyHabits) {
    if (dailyHabits.isEmpty) return [];
    
    final allCompleted = dailyHabits.every((h) {
      final now = DateTime.now();
      return h.completionHistory.any((c) =>
          c.year == now.year && c.month == now.month && c.day == now.day);
    });

    return allCompleted ? ['perfect_day'] : [];
  }

  Achievement? getAchievementById(String id) {
    try {
      return _allAchievements.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
