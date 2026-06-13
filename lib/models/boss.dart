import 'package:uuid/uuid.dart';

class UserBossProgress {
  final String? activeBossId;
  final int bossCurrentHealth;
  final DateTime? lastDamagedAt;
  /// Tracks when the boss last damaged the player (for cooldown).
  final DateTime? lastBossDamageTickDate;
  final List<String> defeatedBossIds;

  const UserBossProgress({
    this.activeBossId,
    this.bossCurrentHealth = 0,
    this.lastDamagedAt,
    this.lastBossDamageTickDate,
    this.defeatedBossIds = const [],
  });

  UserBossProgress copyWith({
    Object? activeBossId = _sentinel,
    int? bossCurrentHealth,
    DateTime? lastDamagedAt,
    DateTime? lastBossDamageTickDate,
    List<String>? defeatedBossIds,
  }) {
    return UserBossProgress(
      activeBossId: identical(activeBossId, _sentinel)
          ? this.activeBossId
          : activeBossId as String?,
      bossCurrentHealth: bossCurrentHealth ?? this.bossCurrentHealth,
      lastDamagedAt: lastDamagedAt ?? this.lastDamagedAt,
      lastBossDamageTickDate: lastBossDamageTickDate ?? this.lastBossDamageTickDate,
      defeatedBossIds: defeatedBossIds ?? this.defeatedBossIds,
    );
  }

  static const Object _sentinel = Object();

  Map<String, dynamic> toJson() => {
    'activeBossId': activeBossId,
    'bossCurrentHealth': bossCurrentHealth,
    'lastDamagedAt': lastDamagedAt?.toIso8601String(),
    'lastBossDamageTickDate': lastBossDamageTickDate?.toIso8601String(),
    'defeatedBossIds': defeatedBossIds,
  };

  factory UserBossProgress.fromJson(Map<String, dynamic> json) => UserBossProgress(
    activeBossId: json['activeBossId'],
    bossCurrentHealth: json['bossCurrentHealth'] ?? 0,
    lastDamagedAt: json['lastDamagedAt'] != null ? DateTime.parse(json['lastDamagedAt']) : null,
    lastBossDamageTickDate: json['lastBossDamageTickDate'] != null ? DateTime.parse(json['lastBossDamageTickDate']) : null,
    defeatedBossIds: List<String>.from(json['defeatedBossIds'] ?? []),
  );
}

class BossQuest {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int maxHealth;
  final int damagePerTick;
  final int xpReward;
  final int goldReward;
  final int requiredLevel;

  const BossQuest({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.maxHealth,
    required this.damagePerTick,
    required this.xpReward,
    required this.goldReward,
    required this.requiredLevel,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'icon': icon,
    'maxHealth': maxHealth,
    'damagePerTick': damagePerTick,
    'xpReward': xpReward,
    'goldReward': goldReward,
    'requiredLevel': requiredLevel,
  };

  factory BossQuest.fromJson(Map<String, dynamic> json) => BossQuest(
    id: json['id'] ?? const Uuid().v4(),
    name: json['name'] ?? 'Unknown Boss',
    description: json['description'] ?? '',
    icon: json['icon'] ?? '👿',
    maxHealth: (json['maxHealth'] as int?)?.clamp(1, 999999) ?? 100,
    damagePerTick: (json['damagePerTick'] as int?)?.clamp(0, 9999) ?? 10,
    xpReward: (json['xpReward'] as int?)?.clamp(0, 999999) ?? 0,
    goldReward: (json['goldReward'] as int?)?.clamp(0, 999999) ?? 0,
    requiredLevel: (json['requiredLevel'] as int?)?.clamp(1, 999) ?? 1,
  );
}

class BossQuestLibrary {
  static const List<BossQuest> allBosses = [
    BossQuest(
      id: 'boss_procrastination',
      name: 'Procrastination Demon',
      description: 'A shadowy creature that whispers distractions into your mind.',
      icon: '👿',
      maxHealth: 100,
      damagePerTick: 10,
      xpReward: 150,
      goldReward: 75,
      requiredLevel: 5,
    ),
    BossQuest(
      id: 'boss_lazy',
      name: 'Sloth Serpent',
      description: 'A massive serpent that coils around your motivation.',
      icon: '🐍',
      maxHealth: 200,
      damagePerTick: 15,
      xpReward: 300,
      goldReward: 150,
      requiredLevel: 10,
    ),
    BossQuest(
      id: 'boss_doubt',
      name: 'Doubt Wraith',
      description: 'An ethereal specter that haunts your every decision.',
      icon: '👻',
      maxHealth: 350,
      damagePerTick: 20,
      xpReward: 500,
      goldReward: 250,
      requiredLevel: 20,
    ),
    BossQuest(
      id: 'boss_perfectionism',
      name: 'Perfectionism Hydra',
      description: 'A multi-headed beast that demands flawless completion.',
      icon: '🐉',
      maxHealth: 500,
      damagePerTick: 25,
      xpReward: 800,
      goldReward: 400,
      requiredLevel: 30,
    ),
    BossQuest(
      id: 'boss_burnout',
      name: 'Burnout Phoenix',
      description: 'A fiery bird that burns too bright and fades fast.',
      icon: '🔥',
      maxHealth: 750,
      damagePerTick: 30,
      xpReward: 1200,
      goldReward: 600,
      requiredLevel: 45,
    ),
    BossQuest(
      id: 'boss_dread',
      name: 'The Dread Lord',
      description: 'The ultimate enemy of productivity and growth.',
      icon: '💀',
      maxHealth: 1000,
      damagePerTick: 40,
      xpReward: 2000,
      goldReward: 1000,
      requiredLevel: 60,
    ),
  ];

  static BossQuest? getBossById(String id) {
    try {
      return allBosses.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<BossQuest> availableForLevel(int level) {
    return allBosses.where((b) => b.requiredLevel <= level).toList();
  }
}