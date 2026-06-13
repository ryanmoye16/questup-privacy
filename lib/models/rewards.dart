/// Daily login reward definition.
class DailyReward {
  final int day;
  final String type; // 'gold', 'gems', 'consumable', 'special'
  final int amount;
  final String? itemId;
  final String emoji;

  const DailyReward({
    required this.day,
    required this.type,
    required this.amount,
    this.itemId,
    required this.emoji,
  });

  int get goldAmount {
    if (type == 'gold') return amount;
    return 0;
  }

  int get xpAmount {
    if (type == 'gold') return amount ~/ 4;
    if (type == 'special') return amount * 50;
    return 0;
  }
}

/// Daily login reward progression (28-day cycle).
class DailyRewardSystem {
  static const List<DailyReward> rewards = [
    DailyReward(day: 1, type: 'gold', amount: 50, emoji: '💰'),
    DailyReward(day: 2, type: 'gold', amount: 75, emoji: '💰'),
    DailyReward(day: 3, type: 'consumable', amount: 1, itemId: 'potion_health', emoji: '🧪'),
    DailyReward(day: 4, type: 'gold', amount: 100, emoji: '💰'),
    DailyReward(day: 5, type: 'gems', amount: 5, emoji: '💎'),
    DailyReward(day: 6, type: 'gold', amount: 125, emoji: '💰'),
    DailyReward(day: 7, type: 'special', amount: 1, itemId: 'chest_rare', emoji: '🎁'),
    DailyReward(day: 8, type: 'gold', amount: 150, emoji: '💰'),
    DailyReward(day: 9, type: 'consumable', amount: 2, itemId: 'potion_health', emoji: '🧪'),
    DailyReward(day: 10, type: 'gems', amount: 10, emoji: '💎'),
    DailyReward(day: 11, type: 'gold', amount: 175, emoji: '💰'),
    DailyReward(day: 12, type: 'gold', amount: 200, emoji: '💰'),
    DailyReward(day: 13, type: 'consumable', amount: 1, itemId: 'potion_xp', emoji: '⚗️'),
    DailyReward(day: 14, type: 'special', amount: 1, itemId: 'chest_epic', emoji: '🎁'),
    DailyReward(day: 15, type: 'gold', amount: 250, emoji: '💰'),
    DailyReward(day: 16, type: 'gems', amount: 15, emoji: '💎'),
    DailyReward(day: 17, type: 'gold', amount: 300, emoji: '💰'),
    DailyReward(day: 18, type: 'consumable', amount: 2, itemId: 'potion_health', emoji: '🧪'),
    DailyReward(day: 19, type: 'gold', amount: 350, emoji: '💰'),
    DailyReward(day: 20, type: 'gems', amount: 20, emoji: '💎'),
    DailyReward(day: 21, type: 'special', amount: 1, itemId: 'chest_legendary', emoji: '🎁'),
    DailyReward(day: 22, type: 'gold', amount: 400, emoji: '💰'),
    DailyReward(day: 23, type: 'gems', amount: 25, emoji: '💎'),
    DailyReward(day: 24, type: 'gold', amount: 450, emoji: '💰'),
    DailyReward(day: 25, type: 'consumable', amount: 3, itemId: 'potion_health', emoji: '🧪'),
    DailyReward(day: 26, type: 'gold', amount: 500, emoji: '💰'),
    DailyReward(day: 27, type: 'gems', amount: 30, emoji: '💎'),
    DailyReward(day: 28, type: 'special', amount: 1, itemId: 'chest_mythic', emoji: '🌟'),
  ];

  static DailyReward? getRewardForDay(int day) {
    try {
      return rewards.firstWhere((r) => r.day == day);
    } catch (_) {
      return null;
    }
  }
}

/// Tracks a user's daily reward claim state.
class DailyRewardProgress {
  final int currentDay;
  final int currentStreak;
  final DateTime? lastClaimedDate;
  final int totalLifetimeClaims;

  const DailyRewardProgress({
    this.currentDay = 0,
    this.currentStreak = 0,
    this.lastClaimedDate,
    this.totalLifetimeClaims = 0,
  });

  bool get canClaimToday {
    if (lastClaimedDate == null) return true;
    final now = DateTime.now();
    final last = lastClaimedDate!;
    return !(now.year == last.year && now.month == last.month && now.day == last.day);
  }

  bool get isStreakBroken {
    if (lastClaimedDate == null) return true;
    final now = DateTime.now();
    final last = lastClaimedDate!;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return !(
      last.year == yesterday.year &&
      last.month == yesterday.month &&
      last.day == yesterday.day
    );
  }

  DailyRewardProgress copyWith({
    int? currentDay,
    int? currentStreak,
    DateTime? lastClaimedDate,
    int? totalLifetimeClaims,
  }) {
    return DailyRewardProgress(
      currentDay: currentDay ?? this.currentDay,
      currentStreak: currentStreak ?? this.currentStreak,
      lastClaimedDate: lastClaimedDate ?? this.lastClaimedDate,
      totalLifetimeClaims: totalLifetimeClaims ?? this.totalLifetimeClaims,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentDay': currentDay,
        'currentStreak': currentStreak,
        'lastClaimedDate': lastClaimedDate?.toIso8601String(),
        'totalLifetimeClaims': totalLifetimeClaims,
      };

  factory DailyRewardProgress.fromJson(Map<String, dynamic> json) => DailyRewardProgress(
        currentDay: json['currentDay'] ?? 0,
        currentStreak: json['currentStreak'] ?? 0,
        lastClaimedDate: json['lastClaimedDate'] != null ? DateTime.parse(json['lastClaimedDate']) : null,
        totalLifetimeClaims: json['totalLifetimeClaims'] ?? 0,
      );
}

/// Alias used by the `UserProfile` serialization layer. Keeps the rename local
/// to the model without forcing the rest of the app to change.
typedef UserDailyRewardProgress = DailyRewardProgress;

/// Result of a character death — used to show the game-over dialog.
class DeathResult {
  final int xpLost;
  final int goldLost;
  final int newLevel;
  final bool leveledDown;
  final int streakLost;
  final bool bossWiped;

  const DeathResult({
    required this.xpLost,
    required this.goldLost,
    required this.newLevel,
    required this.leveledDown,
    required this.streakLost,
    required this.bossWiped,
  });
}

/// Result of a boss counter-attack tick — the boss deals damage back to the user.
class BossDamageResult {
  final int healthLost;
  final String bossName;
  final DeathResult? deathResult;

  const BossDamageResult({
    required this.healthLost,
    required this.bossName,
    this.deathResult,
  });
}
