import 'package:uuid/uuid.dart';

enum HabitType { daily, weekly, todo }

enum HabitPriority { low, medium, high }

enum HabitStatus { active, completed, failed }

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
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        completionHistory = completionHistory ?? [],
        tags = tags ?? [];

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
    };
  }

  bool isCompletedToday() {
    final now = DateTime.now();
    return completionHistory.any((d) =>
      d.year == now.year && d.month == now.month && d.day == now.day);
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      type: HabitType.values[json['type']],
      priority: HabitPriority.values[json['priority']],
      xpReward: json['xpReward'] ?? 10,
      streak: json['streak'] ?? 0,
      totalCompletions: json['totalCompletions'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      lastCompleted: json['lastCompleted'] != null ? DateTime.parse(json['lastCompleted']) : null,
      completionHistory: (json['completionHistory'] as List?)?.map((e) => DateTime.parse(e)).toList() ?? [],
      tags: List<String>.from(json['tags'] ?? []),
      isArchived: json['isArchived'] ?? false,
      categoryId: json['categoryId'],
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
  final List<String> achievements;
  final Map<String, int> stats;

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
    List<String>? achievements,
    Map<String, int>? stats,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        achievements = achievements ?? [],
        stats = stats ?? {};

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
    List<String>? achievements,
    Map<String, int>? stats,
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
      achievements: achievements ?? this.achievements,
      stats: stats ?? this.stats,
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
      'achievements': achievements,
      'stats': stats,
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
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      achievements: List<String>.from(json['achievements'] ?? []),
      stats: Map<String, int>.from(json['stats'] ?? {}),
    );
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
      title: json['title'],
      description: json['description'] ?? '',
      habitIds: List<String>.from(json['habitIds'] ?? []),
      xpReward: json['xpReward'] ?? 50,
      coinReward: json['coinReward'] ?? 25,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}