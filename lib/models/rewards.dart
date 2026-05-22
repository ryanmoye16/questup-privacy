import 'package:uuid/uuid.dart';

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

class DailyReward {
  final int dayNumber;
  final String icon;
  final String title;
  final int goldAmount;
  final int xpAmount;
  final bool isPremium;

  const DailyReward({
    required this.dayNumber,
    required this.icon,
    required this.title,
    required this.goldAmount,
    required this.xpAmount,
    this.isPremium = false,
  });
}

class DailyRewardSystem {
  static const List<DailyReward> weekRewards = [
    DailyReward(dayNumber: 1, icon: '📦', title: 'Starter Crate', goldAmount: 25, xpAmount: 20),
    DailyReward(dayNumber: 2, icon: '🎁', title: 'Mystery Box', goldAmount: 35, xpAmount: 30),
    DailyReward(dayNumber: 3, icon: '💎', title: 'Gem Pouch', goldAmount: 50, xpAmount: 45),
    DailyReward(dayNumber: 4, icon: '🎀', title: 'Lucky Charm', goldAmount: 65, xpAmount: 60),
    DailyReward(dayNumber: 5, icon: '🏆', title: 'Victory Trophy', goldAmount: 85, xpAmount: 80),
    DailyReward(dayNumber: 6, icon: '⭐', title: 'Star Chest', goldAmount: 110, xpAmount: 100),
    DailyReward(dayNumber: 7, icon: '👑', title: 'Royal Treasury', goldAmount: 150, xpAmount: 150, isPremium: true),
  ];

  static DailyReward getRewardForDay(int day) {
    return weekRewards[(day - 1) % 7];
  }
}

class UserDailyRewardProgress {
  final int currentStreak;
  final DateTime? lastClaimedDate;
  final int totalLifetimeClaims;

  const UserDailyRewardProgress({
    this.currentStreak = 0,
    this.lastClaimedDate,
    this.totalLifetimeClaims = 0,
  });

  UserDailyRewardProgress copyWith({
    int? currentStreak,
    DateTime? lastClaimedDate,
    int? totalLifetimeClaims,
  }) {
    return UserDailyRewardProgress(
      currentStreak: currentStreak ?? this.currentStreak,
      lastClaimedDate: lastClaimedDate ?? this.lastClaimedDate,
      totalLifetimeClaims: totalLifetimeClaims ?? this.totalLifetimeClaims,
    );
  }

  bool get canClaimToday {
    if (lastClaimedDate == null) return true;
    final now = DateTime.now();
    final lastClaimed = DateTime(lastClaimedDate!.year, lastClaimedDate!.month, lastClaimedDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    return !lastClaimed.isAtSameMomentAs(today);
  }

  /// Returns true if the streak is broken (more than 1 day gap)
  bool get isStreakBroken {
    if (lastClaimedDate == null) return false;
    final now = DateTime.now();
    final lastClaimed = DateTime(lastClaimedDate!.year, lastClaimedDate!.month, lastClaimedDate!.day);
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(lastClaimed).inDays;
    return difference > 1;
  }

  Map<String, dynamic> toJson() => {
    'currentStreak': currentStreak,
    'lastClaimedDate': lastClaimedDate?.toIso8601String(),
    'totalLifetimeClaims': totalLifetimeClaims,
  };

  factory UserDailyRewardProgress.fromJson(Map<String, dynamic> json) => UserDailyRewardProgress(
    currentStreak: json['currentStreak'] ?? 0,
    lastClaimedDate: json['lastClaimedDate'] != null ? DateTime.parse(json['lastClaimedDate']) : null,
    totalLifetimeClaims: json['totalLifetimeClaims'] ?? 0,
  );
}

enum MountType {
  horse,
  dragon,
  pegasus,
  unicorn,
  phoenix,
  wolf,
}

extension MountTypeExtension on MountType {
  String get displayName {
    switch (this) {
      case MountType.horse: return 'Horse';
      case MountType.dragon: return 'Dragon';
      case MountType.pegasus: return 'Pegasus';
      case MountType.unicorn: return 'Unicorn';
      case MountType.phoenix: return 'Phoenix';
      case MountType.wolf: return 'Wolf';
    }
  }

  String get icon {
    switch (this) {
      case MountType.horse: return '🐎';
      case MountType.dragon: return '🐉';
      case MountType.pegasus: return '🦄';
      case MountType.unicorn: return '🦄';
      case MountType.phoenix: return '🔥';
      case MountType.wolf: return '🐺';
    }
  }

  int get speedBonus {
    switch (this) {
      case MountType.horse: return 5;
      case MountType.dragon: return 15;
      case MountType.pegasus: return 10;
      case MountType.unicorn: return 12;
      case MountType.phoenix: return 18;
      case MountType.wolf: return 8;
    }
  }

  int get buyPrice {
    switch (this) {
      case MountType.horse: return 100;
      case MountType.dragon: return 1000;
      case MountType.pegasus: return 500;
      case MountType.unicorn: return 750;
      case MountType.phoenix: return 1500;
      case MountType.wolf: return 300;
    }
  }
}

class Mount {
  final String id;
  final String name;
  final MountType type;
  final int speedBonus;
  final bool isOwned;
  final bool isEquipped;

  const Mount({
    required this.id,
    required this.name,
    required this.type,
    required this.speedBonus,
    this.isOwned = false,
    this.isEquipped = false,
  });

  Mount copyWith({
    String? name,
    MountType? type,
    int? speedBonus,
    bool? isOwned,
    bool? isEquipped,
  }) {
    return Mount(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      speedBonus: speedBonus ?? this.speedBonus,
      isOwned: isOwned ?? this.isOwned,
      isEquipped: isEquipped ?? this.isEquipped,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.index,
    'speedBonus': speedBonus,
    'isOwned': isOwned,
    'isEquipped': isEquipped,
  };

  factory Mount.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < MountType.values.length
        ? MountType.values[typeIndex]
        : MountType.horse;

    return Mount(
      id: json['id'] ?? const Uuid().v4(),
      name: json['name'] ?? 'Unknown Mount',
      type: safeType,
      speedBonus: (json['speedBonus'] as int?)?.clamp(0, 100) ?? 5,
      isOwned: json['isOwned'] ?? false,
      isEquipped: json['isEquipped'] ?? false,
    );
  }
}

class MountLibrary {
  static final List<Mount> allMounts = [
    Mount(id: 'mount_horse', name: 'Sturdy Steed', type: MountType.horse, speedBonus: 5, isOwned: true),
    Mount(id: 'mount_wolf', name: 'Swift Wolf', type: MountType.wolf, speedBonus: 8),
    Mount(id: 'mount_pegasus', name: 'Cloud Pegasus', type: MountType.pegasus, speedBonus: 10),
    Mount(id: 'mount_unicorn', name: 'Rainbow Unicorn', type: MountType.unicorn, speedBonus: 12),
    Mount(id: 'mount_dragon', name: 'Ancient Dragon', type: MountType.dragon, speedBonus: 15),
    Mount(id: 'mount_phoenix', name: 'Ember Phoenix', type: MountType.phoenix, speedBonus: 18),
  ];

  static Mount? getMountById(String id) {
    try {
      return allMounts.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}

class UserMounts {
  final List<Mount> ownedMounts;
  final String? equippedMountId;

  const UserMounts({
    this.ownedMounts = const [],
    this.equippedMountId,
  });

  UserMounts copyWith({
    List<Mount>? ownedMounts,
    String? equippedMountId,
  }) {
    return UserMounts(
      ownedMounts: ownedMounts ?? this.ownedMounts,
      equippedMountId: equippedMountId ?? this.equippedMountId,
    );
  }

  Mount? get equippedMount {
    if (equippedMountId == null) return null;
    try {
      return ownedMounts.firstWhere((m) => m.id == equippedMountId);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
    'ownedMounts': ownedMounts.map((m) => m.toJson()).toList(),
    'equippedMountId': equippedMountId,
  };

  factory UserMounts.fromJson(Map<String, dynamic> json) => UserMounts(
    ownedMounts: (json['ownedMounts'] as List?)?.map((m) => Mount.fromJson(m)).toList() ?? [],
    equippedMountId: json['equippedMountId'],
  );
}