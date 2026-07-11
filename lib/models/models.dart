import 'package:uuid/uuid.dart';
import 'inventory.dart';
import 'pets.dart';
import 'boss.dart';
import 'rewards.dart';

enum HabitType { daily, weekly, todo }

enum HabitPriority { low, medium, high }

enum HabitStatus { active, completed, failed }

// Streak tier — earned once per tier, persists even after streak breaks
enum StreakTier {
  keeper,      // 7-day streak
  burner,      // 14-day streak
  unstoppable,  // 30-day streak
  inferno,     // 60-day streak
  legendary,   // 100-day streak
  immortal,    // 365-day streak
}

extension StreakTierExtension on StreakTier {
  String get displayName {
    switch (this) {
      case StreakTier.keeper:    return 'Flame Keeper';
      case StreakTier.burner:    return 'On Fire';
      case StreakTier.unstoppable:return 'Unstoppable';
      case StreakTier.inferno:   return 'Inferno';
      case StreakTier.legendary: return 'Legendary Streak';
      case StreakTier.immortal: return 'Immortal';
    }
  }
  
  String get emoji {
    switch (this) {
      case StreakTier.keeper:    return '🔥';
      case StreakTier.burner:    return '🔥';
      case StreakTier.unstoppable:return '💫';
      case StreakTier.inferno:   return '🌟';
      case StreakTier.legendary: return '👑';
      case StreakTier.immortal: return '⚡';
    }
  }
  
  int get requiredDays {
    switch (this) {
      case StreakTier.keeper:    return 7;
      case StreakTier.burner:    return 14;
      case StreakTier.unstoppable:return 30;
      case StreakTier.inferno:   return 60;
      case StreakTier.legendary: return 100;
      case StreakTier.immortal:  return 365;
    }
  }
}

enum UserTitle {
  apprentice,  // level 1-9
  adventurer,   // level 10-24
  veteran,      // level 25-49
  legend,       // level 50-99
  immortal,     // level 100+
}

extension UserTitleExtension on UserTitle {
  String get displayName {
    switch (this) {
      case UserTitle.apprentice:  return 'Apprentice';
      case UserTitle.adventurer:  return 'Adventurer';
      case UserTitle.veteran:     return 'Veteran';
      case UserTitle.legend:       return 'Legend';
      case UserTitle.immortal:    return 'Immortal';
    }
  }
  
  String get emoji {
    switch (this) {
      case UserTitle.apprentice:  return '🌱';
      case UserTitle.adventurer:  return '⚔️';
      case UserTitle.veteran:     return '🛡️';
      case UserTitle.legend:       return '👑';
      case UserTitle.immortal:    return '⚡';
    }
  }
  
  static UserTitle forLevel(int level) {
    if (level >= 100) return UserTitle.immortal;
    if (level >= 50)  return UserTitle.legend;
    if (level >= 25)  return UserTitle.veteran;
    if (level >= 10)  return UserTitle.adventurer;
    return UserTitle.apprentice;
  }
}


/// When a habit should be performed
enum HabitScheduleType {
  /// Every day (default behavior)
  everyday,
  /// Specific days per week (e.g., 3 times a week)
  severalDaysPerWeek,
  /// Exactly these days (Mon, Wed, Fri)
  specificDays,
}

class HabitSchedule {
  final HabitScheduleType type;
  /// For severalDaysPerWeek: how many days per week (1-7)
  final int? targetDaysPerWeek;
  /// For specificDays: list of weekdays (1=Monday, 7=Sunday)
  final List<int>? specificWeekdays;

  const HabitSchedule({
    this.type = HabitScheduleType.everyday,
    this.targetDaysPerWeek,
    this.specificWeekdays,
  });

  /// Check if habit should be done today based on schedule
  bool shouldDoToday(DateTime today) {
    switch (type) {
      case HabitScheduleType.everyday:
        return true;
      case HabitScheduleType.severalDaysPerWeek:
        // For "several days" type, always return true - completion logic handles streak
        return true;
      case HabitScheduleType.specificDays:
        if (specificWeekdays == null || specificWeekdays!.isEmpty) {
          return true;
        }
        // DateTime.weekday: 1=Monday, 7=Sunday
        return specificWeekdays!.contains(today.weekday);
    }
  }

  /// Check if a completion on given date is valid for this schedule
  bool isValidCompletion(DateTime completionDate) {
    switch (type) {
      case HabitScheduleType.everyday:
        return true;
      case HabitScheduleType.severalDaysPerWeek:
        return true;
      case HabitScheduleType.specificDays:
        if (specificWeekdays == null || specificWeekdays!.isEmpty) {
          return true;
        }
        return specificWeekdays!.contains(completionDate.weekday);
    }
  }

  String get description {
    switch (type) {
      case HabitScheduleType.everyday:
        return 'Every day';
      case HabitScheduleType.severalDaysPerWeek:
        return 'Several days a week';
      case HabitScheduleType.specificDays:
        if (specificWeekdays == null || specificWeekdays!.isEmpty) {
          return 'Some days';
        }
        const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final days = specificWeekdays!.map((d) => dayNames[d - 1]).join(', ');
        return days;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.index,
      'targetDaysPerWeek': targetDaysPerWeek,
      'specificWeekdays': specificWeekdays,
    };
  }

  factory HabitSchedule.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < HabitScheduleType.values.length
        ? HabitScheduleType.values[typeIndex]
        : HabitScheduleType.everyday;
    return HabitSchedule(
      type: safeType,
      targetDaysPerWeek: json['targetDaysPerWeek'],
      specificWeekdays: json['specificWeekdays'] != null
          ? List<int>.from(json['specificWeekdays'])
          : null,
    );
  }

  HabitSchedule copyWith({
    HabitScheduleType? type,
    int? targetDaysPerWeek,
    List<int>? specificWeekdays,
  }) {
    return HabitSchedule(
      type: type ?? this.type,
      targetDaysPerWeek: targetDaysPerWeek ?? this.targetDaysPerWeek,
      specificWeekdays: specificWeekdays ?? this.specificWeekdays,
    );
  }
}

class Habit {
  final String id;
  final String name;
  final String description;
  final HabitType type;
  final HabitPriority priority;
  final int xpReward;
  final int streak;
  final int totalCompletions;
  final DateTime createdAt;
  final DateTime? lastCompleted;
  final List<DateTime> completionHistory;
  final List<String> tags;
  final bool isArchived;
  final String? categoryId;
  /// Flexible scheduling for habits
  final HabitSchedule schedule;
  /// Daily reminder time
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  Habit({
    String? id,
    required this.name,
    this.description = '',
    this.type = HabitType.daily,
    this.priority = HabitPriority.medium,
    this.xpReward = 10,
    this.streak = 0,
    this.totalCompletions = 0,
    DateTime? createdAt,
    this.lastCompleted,
    List<DateTime>? completionHistory,
    List<String>? tags,
    this.isArchived = false,
    this.categoryId,
    HabitSchedule? schedule,
    this.reminderEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        completionHistory = completionHistory ?? [],
        tags = tags ?? [],
        schedule = schedule ?? const HabitSchedule();

  Habit copyWith({
    String? name,
    String? description,
    HabitType? type,
    HabitPriority? priority,
    int? xpReward,
    int? streak,
    int? totalCompletions,
    DateTime? lastCompleted,
    List<DateTime>? completionHistory,
    List<String>? tags,
    bool? isArchived,
    String? categoryId,
    HabitSchedule? schedule,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      xpReward: xpReward ?? this.xpReward,
      streak: streak ?? this.streak,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      createdAt: createdAt,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      completionHistory: completionHistory ?? this.completionHistory,
      tags: tags ?? this.tags,
      isArchived: isArchived ?? this.isArchived,
      categoryId: categoryId ?? this.categoryId,
      schedule: schedule ?? this.schedule,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'priority': priority.index,
      'xpReward': xpReward,
      'streak': streak,
      'totalCompletions': totalCompletions,
      'createdAt': createdAt.toIso8601String(),
      'lastCompleted': lastCompleted?.toIso8601String(),
      'completionHistory': completionHistory.map((e) => e.toIso8601String()).toList(),
      'tags': tags,
      'isArchived': isArchived,
      'categoryId': categoryId,
      'schedule': schedule.toJson(),
      'reminderEnabled': reminderEnabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    };
  }

  bool isCompletedToday() {
    final now = DateTime.now();
    // Normalize to local date to avoid timezone issues
    final todayNormalized = DateTime(now.year, now.month, now.day);
    return completionHistory.any((d) {
      final completionNormalized = DateTime(d.year, d.month, d.day);
      return completionNormalized.isAtSameMomentAs(todayNormalized);
    });
  }

  /// Check if habit should be shown today (considering schedule)
  bool shouldShowToday() {
    if (isArchived) return false;
    final now = DateTime.now();
    return schedule.shouldDoToday(now);
  }

  /// Get completions for current week (for flexible scheduling).
  /// `now` is injectable for testing.
  List<DateTime> getCompletionsThisWeek({DateTime? now}) {
    final ref = now ?? DateTime.now();
    final startOfWeek = ref.subtract(Duration(days: ref.weekday - 1));
    final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

    return completionHistory
        .where((d) => d.isAfter(startDate) || d.isAtSameMomentAs(startDate))
        .toList();
  }

  /// Check if habit is "on track" for flexible schedule
  bool isOnTrack() {
    if (schedule.type == HabitScheduleType.everyday) {
      return isCompletedToday();
    }
    
    final thisWeek = getCompletionsThisWeek();
    
    if (schedule.type == HabitScheduleType.severalDaysPerWeek) {
      final target = schedule.targetDaysPerWeek ?? 3;
      return thisWeek.length >= target;
    }
    
    if (schedule.type == HabitScheduleType.specificDays) {
      // Check if all scheduled days this week have been completed
      final today = DateTime.now();
      for (final weekday in schedule.specificWeekdays ?? []) {
        if (weekday > today.weekday) continue; // Future days don't count
        final dayCompletion = thisWeek.any((d) => d.weekday == weekday);
        if (!dayCompletion) return false;
      }
      return true;
    }
    
    return isCompletedToday();
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    final priorityIndex = json['priority'] as int? ?? 1;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < HabitType.values.length
        ? HabitType.values[typeIndex]
        : HabitType.daily;
    final safePriority = priorityIndex >= 0 && priorityIndex < HabitPriority.values.length
        ? HabitPriority.values[priorityIndex]
        : HabitPriority.medium;

    return Habit(
      id: json['id'],
      name: json['name'] ?? 'Unknown Habit',
      description: json['description'] ?? '',
      type: safeType,
      priority: safePriority,
      xpReward: json['xpReward'] ?? 10,
      streak: json['streak'] ?? 0,
      totalCompletions: json['totalCompletions'] ?? 0,
      createdAt: UserProfile._parseDateTime(json['createdAt']),
      lastCompleted: json['lastCompleted'] != null ? DateTime.parse(json['lastCompleted']) : null,
      completionHistory: (json['completionHistory'] as List?)?.map((e) {
        if (e is String) return DateTime.parse(e);
        return DateTime.now();
      }).toList() ?? [],
      tags: List<String>.from(json['tags'] ?? []),
      isArchived: json['isArchived'] ?? false,
      categoryId: json['categoryId'],
      schedule: json['schedule'] != null
          ? HabitSchedule.fromJson(json['schedule'])
          : const HabitSchedule(),
      reminderEnabled: json['reminderEnabled'] ?? false,
      reminderHour: json['reminderHour'] ?? 9,
      reminderMinute: json['reminderMinute'] ?? 0,
    );
  }
}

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
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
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

  static DateTime _parseDateTime(dynamic value) {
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

class Quest {
  final String id;
  final String title;
  final String description;
  final List<String> habitIds;
  final int xpReward;
  final int coinReward;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;

  Quest({
    String? id,
    required this.title,
    this.description = '',
    this.habitIds = const [],
    this.xpReward = 50,
    this.coinReward = 25,
    required this.startDate,
    required this.endDate,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'habitIds': habitIds,
      'xpReward': xpReward,
      'coinReward': coinReward,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Quest.fromJson(Map<String, dynamic> json) {
    return Quest(
      id: json['id'],
      title: json['title'] ?? 'Unknown Quest',
      description: json['description'] ?? '',
      habitIds: List<String>.from(json['habitIds'] ?? []),
      xpReward: json['xpReward'] ?? 50,
      coinReward: json['coinReward'] ?? 25,
      startDate: UserProfile._parseDateTime(json['startDate']),
      endDate: UserProfile._parseDateTime(json['endDate']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}
