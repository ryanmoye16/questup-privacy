import 'package:uuid/uuid.dart';
import 'inventory.dart';
import 'pets.dart';
import 'boss.dart';
import 'rewards.dart';

import 'habit.dart';

class UserProfile {
  final String id;
  final String displayName;
  final int level;
  final int currentXp;
  final int xpToNextLevel;
  final int totalXpEarned;
  final int health;
  final int maxHealth;
  final int mana;
  final int maxMana;
  final int totalQuestsCompleted;
  final int longestStreak;
  final DateTime createdAt;
  /// Last time user profile was updated locally (for sync conflict resolution)
  final DateTime updatedAt;
  final bool onboardingCompleted;
  final List<String> achievements;
  final Map<String, int> stats;
  /// Streak tiers earned (persists even after streak breaks)
  final List<String> streakTiers;
  /// Active season ID (null = no active season)
  final String? activeSeasonId;
  /// Seasons completed (list of season IDs)
  final List<String> seasonsCompleted;
  /// Gold currency
  final int gold;
  /// User's inventory
  final UserInventory inventory;
  /// User's pets
  final UserPets pets;
  /// Boss quest progress
  final UserBossProgress bossProgress;
  /// Daily reward progress
  final UserDailyRewardProgress dailyRewardProgress;
  /// Date when missed-habit damage was last applied (prevents repeated daily damage).
  final DateTime? lastMissedHabitDamageDate;

  UserProfile({
    String? id,
    this.displayName = 'Adventurer',
    this.level = 1,
    this.currentXp = 0,
    this.xpToNextLevel = 100,
    this.totalXpEarned = 0,
    this.health = 100,
    this.maxHealth = 100,
    this.mana = 50,
    this.maxMana = 50,
    this.totalQuestsCompleted = 0,
    this.longestStreak = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.onboardingCompleted = false,
    List<String>? achievements,
    Map<String, int>? stats,
    List<String>? streakTiers,
    this.activeSeasonId,
    List<String>? seasonsCompleted,
    this.gold = 100,
    UserInventory? inventory,
    UserPets? pets,
    UserBossProgress? bossProgress,
    UserDailyRewardProgress? dailyRewardProgress,
    this.lastMissedHabitDamageDate,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        achievements = achievements ?? [],
        stats = stats ?? {},
        streakTiers = streakTiers ?? [],
        seasonsCompleted = seasonsCompleted ?? [],
        inventory = inventory ?? const UserInventory(),
        pets = pets ?? const UserPets(),
        bossProgress = bossProgress ?? const UserBossProgress(),
        dailyRewardProgress = dailyRewardProgress ?? const UserDailyRewardProgress();

  /// Title based on current level
  UserTitle get title => UserTitleExtension.forLevel(level);

  String get titleDisplay => title.displayName;
  String get titleEmoji  => title.emoji;

  int get xpProgress => ((currentXp / xpToNextLevel) * 100).round();

  UserProfile copyWith({
    String? displayName,
    int? level,
    int? currentXp,
    int? xpToNextLevel,
    int? totalXpEarned,
    int? health,
    int? maxHealth,
    int? mana,
    int? maxMana,
    int? totalQuestsCompleted,
    int? longestStreak,
    DateTime? updatedAt,
    bool? onboardingCompleted,
    List<String>? achievements,
    Map<String, int>? stats,
    List<String>? streakTiers,
    String? activeSeasonId,
    List<String>? seasonsCompleted,
    int? gold,
    UserInventory? inventory,
    UserPets? pets,
    UserBossProgress? bossProgress,
    UserDailyRewardProgress? dailyRewardProgress,
    DateTime? lastMissedHabitDamageDate,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      xpToNextLevel: xpToNextLevel ?? this.xpToNextLevel,
      totalXpEarned: totalXpEarned ?? this.totalXpEarned,
      health: health ?? this.health,
      maxHealth: maxHealth ?? this.maxHealth,
      mana: mana ?? this.mana,
      maxMana: maxMana ?? this.maxMana,
      totalQuestsCompleted: totalQuestsCompleted ?? this.totalQuestsCompleted,
      longestStreak: longestStreak ?? this.longestStreak,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      achievements: achievements ?? this.achievements,
      stats: stats ?? this.stats,
      streakTiers: streakTiers ?? this.streakTiers,
      activeSeasonId: activeSeasonId ?? this.activeSeasonId,
      seasonsCompleted: seasonsCompleted ?? this.seasonsCompleted,
      gold: gold ?? this.gold,
      inventory: inventory ?? this.inventory,
      pets: pets ?? this.pets,
      bossProgress: bossProgress ?? this.bossProgress,
      dailyRewardProgress: dailyRewardProgress ?? this.dailyRewardProgress,
      lastMissedHabitDamageDate: lastMissedHabitDamageDate ?? this.lastMissedHabitDamageDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'level': level,
      'currentXp': currentXp,
      'xpToNextLevel': xpToNextLevel,
      'totalXpEarned': totalXpEarned,
      'health': health,
      'maxHealth': maxHealth,
      'mana': mana,
      'maxMana': maxMana,
      'totalQuestsCompleted': totalQuestsCompleted,
      'longestStreak': longestStreak,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'onboardingCompleted': onboardingCompleted,
      'achievements': achievements,
      'stats': stats,
      'streakTiers': streakTiers,
      'activeSeasonId': activeSeasonId,
      'seasonsCompleted': seasonsCompleted,
      'gold': gold,
      'inventory': inventory.toJson(),
      'pets': pets.toJson(),
      'bossProgress': bossProgress.toJson(),
      'dailyRewardProgress': dailyRewardProgress.toJson(),
      'lastMissedHabitDamageDate': lastMissedHabitDamageDate?.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      displayName: json['displayName'] ?? 'Adventurer',
      level: json['level'] ?? 1,
      currentXp: json['currentXp'] ?? 0,
      xpToNextLevel: json['xpToNextLevel'] ?? 100,
      totalXpEarned: json['totalXpEarned'] ?? 0,
      health: json['health'] ?? 100,
      maxHealth: json['maxHealth'] ?? 100,
      mana: json['mana'] ?? 50,
      maxMana: json['maxMana'] ?? 50,
      totalQuestsCompleted: json['totalQuestsCompleted'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      createdAt: parseDateTime(json['createdAt']),
      updatedAt: parseDateTime(json['updatedAt']),
      onboardingCompleted: json['onboardingCompleted'] ?? false,
      achievements: List<String>.from(json['achievements'] ?? []),
      stats: Map<String, int>.from(json['stats'] ?? {}),
      streakTiers: List<String>.from(json['streakTiers'] ?? []),
      activeSeasonId: json['activeSeasonId'],
      seasonsCompleted: List<String>.from(json['seasonsCompleted'] ?? []),
      gold: json['gold'] ?? 100,
      inventory: json['inventory'] != null
          ? UserInventory.fromJson(json['inventory'])
          : const UserInventory(),
      pets: json['pets'] != null
          ? UserPets.fromJson(json['pets'])
          : const UserPets(),
      bossProgress: json['bossProgress'] != null
          ? UserBossProgress.fromJson(json['bossProgress'])
          : const UserBossProgress(),
      dailyRewardProgress: json['dailyRewardProgress'] != null
          ? UserDailyRewardProgress.fromJson(json['dailyRewardProgress'])
          : const UserDailyRewardProgress(),
      lastMissedHabitDamageDate: json['lastMissedHabitDamageDate'] != null
          ? DateTime.parse(json['lastMissedHabitDamageDate'])
          : null,
    );
  }

  static DateTime parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    // Firestore Timestamp - validate structure before accessing
    if (value is Map) {
      final seconds = value['seconds'];
      if (seconds is int) {
        final nanos = value['nanoseconds'];
        final nanosVal = nanos is int ? nanos : 0;
        return DateTime.fromMillisecondsSinceEpoch(
          seconds * 1000 + nanosVal ~/ 1000000,
        );
      }
    }
    return DateTime.now();
  }
}

