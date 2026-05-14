import 'package:flutter/material.dart';
import 'models.dart';

enum AchievementType {
  completion,
  streak,
  level,
  quest,
  special,
}

enum AchievementRarity {
  common,
  uncommon,
  rare,
  legendary,
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final AchievementType type;
  final AchievementRarity rarity;
  final int requirement;
  final int xpReward;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.type,
    required this.rarity,
    required this.requirement,
    this.xpReward = 50,
  });

  bool isUnlocked(List<Achievement> unlocked) {
    return unlocked.any((a) => a.id == id);
  }
}

class AchievementDefinitions {
  static const List<Achievement> all = [
    // Completion achievements
    Achievement(
      id: 'first_step',
      name: 'First Step',
      description: 'Complete your first quest',
      icon: '🎯',
      type: AchievementType.completion,
      rarity: AchievementRarity.common,
      requirement: 1,
      xpReward: 25,
    ),
    Achievement(
      id: 'getting_started',
      name: 'Getting Started',
      description: 'Complete 10 quests',
      icon: '🌱',
      type: AchievementType.completion,
      rarity: AchievementRarity.common,
      requirement: 10,
      xpReward: 50,
    ),
    Achievement(
      id: 'habit_builder',
      name: 'Habit Builder',
      description: 'Complete 50 quests',
      icon: '🏗️',
      type: AchievementType.completion,
      rarity: AchievementRarity.uncommon,
      requirement: 50,
      xpReward: 100,
    ),
    Achievement(
      id: 'dedicated',
      name: 'Dedicated',
      description: 'Complete 100 quests',
      icon: '💪',
      type: AchievementType.completion,
      rarity: AchievementRarity.uncommon,
      requirement: 100,
      xpReward: 150,
    ),
    Achievement(
      id: 'quest_master',
      name: 'Quest Master',
      description: 'Complete 500 quests',
      icon: '👑',
      type: AchievementType.completion,
      rarity: AchievementRarity.rare,
      requirement: 500,
      xpReward: 500,
    ),
    Achievement(
      id: 'legendary_hero',
      name: 'Legendary Hero',
      description: 'Complete 1000 quests',
      icon: '⭐',
      type: AchievementType.completion,
      rarity: AchievementRarity.legendary,
      requirement: 1000,
      xpReward: 1000,
    ),

    // Streak achievements
    Achievement(
      id: 'streak_starter',
      name: 'Streak Starter',
      description: 'Maintain a 3-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.common,
      requirement: 3,
      xpReward: 30,
    ),
    Achievement(
      id: 'on_fire',
      name: 'On Fire',
      description: 'Maintain a 7-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.common,
      requirement: 7,
      xpReward: 75,
    ),
    Achievement(
      id: 'unstoppable',
      name: 'Unstoppable',
      description: 'Maintain a 14-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.uncommon,
      requirement: 14,
      xpReward: 150,
    ),
    Achievement(
      id: 'on_a_roll',
      name: 'On a Roll',
      description: 'Maintain a 30-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.rare,
      requirement: 30,
      xpReward: 300,
    ),
    Achievement(
      id: 'flame_keeper',
      name: 'Flame Keeper',
      description: 'Maintain a 60-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.rare,
      requirement: 60,
      xpReward: 600,
    ),
    Achievement(
      id: 'inferno',
      name: 'Inferno',
      description: 'Maintain a 100-day streak',
      icon: '🔥',
      type: AchievementType.streak,
      rarity: AchievementRarity.legendary,
      requirement: 100,
      xpReward: 1000,
    ),

    // Level achievements
    Achievement(
      id: 'level_5',
      name: 'Rising Hero',
      description: 'Reach level 5',
      icon: '⭐',
      type: AchievementType.level,
      rarity: AchievementRarity.common,
      requirement: 5,
      xpReward: 50,
    ),
    Achievement(
      id: 'level_10',
      name: 'Seasoned Adventurer',
      description: 'Reach level 10',
      icon: '⭐',
      type: AchievementType.level,
      rarity: AchievementRarity.uncommon,
      requirement: 10,
      xpReward: 100,
    ),
    Achievement(
      id: 'level_25',
      name: 'Expert',
      description: 'Reach level 25',
      icon: '⭐',
      type: AchievementType.level,
      rarity: AchievementRarity.rare,
      requirement: 25,
      xpReward: 250,
    ),
    Achievement(
      id: 'level_50',
      name: 'Master',
      description: 'Reach level 50',
      icon: '⭐',
      type: AchievementType.level,
      rarity: AchievementRarity.legendary,
      requirement: 50,
      xpReward: 500,
    ),

    // Quest chain achievements
    Achievement(
      id: 'first_chain',
      name: 'Chain Gang',
      description: 'Complete your first quest chain',
      icon: '⛓️',
      type: AchievementType.quest,
      rarity: AchievementRarity.common,
      requirement: 1,
      xpReward: 75,
    ),
    Achievement(
      id: 'chain_complete',
      name: 'Chain Breaker',
      description: 'Complete 5 quest chains',
      icon: '⛓️',
      type: AchievementType.quest,
      rarity: AchievementRarity.uncommon,
      requirement: 5,
      xpReward: 150,
    ),
    Achievement(
      id: 'chain_master',
      name: 'Chain Master',
      description: 'Complete 20 quest chains',
      icon: '⛓️',
      type: AchievementType.quest,
      rarity: AchievementRarity.rare,
      requirement: 20,
      xpReward: 400,
    ),
    // Season achievements
    Achievement(
      id: 'season_s1_dedicated',
      name: 'Season 1 Warrior',
      description: 'Complete 50 habits in Season 1',
      icon: '🎯',
      type: AchievementType.special,
      rarity: AchievementRarity.uncommon,
      requirement: 50,
      xpReward: 200,
    ),
    Achievement(
      id: 'season_s1_legend',
      name: 'Season 1 Legend',
      description: 'Complete 150 habits in Season 1',
      icon: '🏆',
      type: AchievementType.special,
      rarity: AchievementRarity.legendary,
      requirement: 150,
      xpReward: 500,
    ),
    Achievement(
      id: 'season_s2_dedicated',
      name: 'Season 2 Warrior',
      description: 'Complete 50 habits in Season 2',
      icon: '🌱',
      type: AchievementType.special,
      rarity: AchievementRarity.uncommon,
      requirement: 50,
      xpReward: 200,
    ),
    Achievement(
      id: 'season_s2_legend',
      name: 'Season 2 Legend',
      description: 'Complete 150 habits in Season 2',
      icon: '🏆',
      type: AchievementType.special,
      rarity: AchievementRarity.legendary,
      requirement: 150,
      xpReward: 500,
    ),
    Achievement(
      id: 'season_s3_dedicated',
      name: 'Season 3 Warrior',
      description: 'Complete 50 habits in Season 3',
      icon: '☀️',
      type: AchievementType.special,
      rarity: AchievementRarity.uncommon,
      requirement: 50,
      xpReward: 200,
    ),
    Achievement(
      id: 'season_s3_legend',
      name: 'Season 3 Legend',
      description: 'Complete 150 habits in Season 3',
      icon: '🏆',
      type: AchievementType.special,
      rarity: AchievementRarity.legendary,
      requirement: 150,
      xpReward: 500,
    ),
    Achievement(
      id: 'season_s4_dedicated',
      name: 'Season 4 Warrior',
      description: 'Complete 50 habits in Season 4',
      icon: '🍂',
      type: AchievementType.special,
      rarity: AchievementRarity.uncommon,
      requirement: 50,
      xpReward: 200,
    ),
    Achievement(
      id: 'season_s4_legend',
      name: 'Season 4 Legend',
      description: 'Complete 150 habits in Season 4',
      icon: '🏆',
      type: AchievementType.special,
      rarity: AchievementRarity.legendary,
      requirement: 150,
      xpReward: 500,
    ),
    // Perfect completion achievements
    Achievement(
      id: 'perfect_day',
      name: 'Perfect Day',
      description: 'Complete 100% of your habits in a single day',
      icon: '🌟',
      type: AchievementType.completion,
      rarity: AchievementRarity.uncommon,
      requirement: 1,
      xpReward: 75,
    ),
    Achievement(
      id: 'week_perfect',
      name: 'Week of Perfection',
      description: 'Achieve a perfect day 7 times',
      icon: '💎',
      type: AchievementType.completion,
      rarity: AchievementRarity.rare,
      requirement: 7,
      xpReward: 400,
    ),
    Achievement(
      id: 'habit_stack',
      name: 'Habit Stack',
      description: 'Maintain 5 active habits at once',
      icon: '📚',
      type: AchievementType.completion,
      rarity: AchievementRarity.uncommon,
      requirement: 5,
      xpReward: 100,
    ),
    Achievement(
      id: 'habit_master',
      name: 'Habit Master',
      description: 'Maintain 10 active habits at once',
      icon: '📚',
      type: AchievementType.completion,
      rarity: AchievementRarity.rare,
      requirement: 10,
      xpReward: 250,
    ),
  ];

  static List<Achievement> getByType(AchievementType type) {
    return all.where((a) => a.type == type).toList();
  }

  static List<Achievement> getByRarity(AchievementRarity rarity) {
    return all.where((a) => a.rarity == rarity).toList();
  }

  static Achievement? getById(String id) {
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  static Color getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return const Color(0xFF94A3B8); // Gray
      case AchievementRarity.uncommon:
        return const Color(0xFF10B981); // Green
      case AchievementRarity.rare:
        return const Color(0xFF3B82F6); // Blue
      case AchievementRarity.legendary:
        return const Color(0xFFF59E0B); // Gold
    }
  }

  // Stub methods for compatibility with old service
  static List<String> checkNewAchievements({
    required UserProfile user,
    required List habits,
    required int previousLongestStreak,
  }) {
    final List<String> newAchievements = [];
    final totalCompletions = user.totalXpEarned ~/ 10;
    final longestStreak = user.longestStreak;

    // Check completion achievements
    for (final achievement in all.where((a) => a.type == AchievementType.completion)) {
      if (!user.achievements.contains(achievement.id)) {
        if (totalCompletions >= achievement.requirement) {
          newAchievements.add(achievement.id);
        }
      }
    }

    // Check streak achievements
    for (final achievement in all.where((a) => a.type == AchievementType.streak)) {
      if (!user.achievements.contains(achievement.id)) {
        if (longestStreak >= achievement.requirement) {
          newAchievements.add(achievement.id);
        }
      }
    }

    // Check level achievements
    for (final achievement in all.where((a) => a.type == AchievementType.level)) {
      if (!user.achievements.contains(achievement.id)) {
        if (user.level >= achievement.requirement) {
          newAchievements.add(achievement.id);
        }
      }
    }

    return newAchievements;
  }

  static Achievement? getAchievementById(String id) {
    return getById(id);
  }

  static List<String> checkTimeBasedAchievements() {
    return [];
  }
}
