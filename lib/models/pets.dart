import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum PetType {
  fire,
  water,
  earth,
  air,
  shadow,
  light,
}

extension PetTypeExtension on PetType {
  String get displayName {
    switch (this) {
      case PetType.fire: return 'Fire';
      case PetType.water: return 'Water';
      case PetType.earth: return 'Earth';
      case PetType.air: return 'Air';
      case PetType.shadow: return 'Shadow';
      case PetType.light: return 'Light';
    }
  }

  String get icon {
    switch (this) {
      case PetType.fire: return '🔥';
      case PetType.water: return '💧';
      case PetType.earth: return '🌍';
      case PetType.air: return '💨';
      case PetType.shadow: return '🌑';
      case PetType.light: return '☀️';
    }
  }
}

enum PetRarity {
  common,
  uncommon,
  rare,
  legendary,
  mythic,
}

extension PetRarityExtension on PetRarity {
  String get displayName {
    switch (this) {
      case PetRarity.common: return 'Common';
      case PetRarity.uncommon: return 'Uncommon';
      case PetRarity.rare: return 'Rare';
      case PetRarity.legendary: return 'Legendary';
      case PetRarity.mythic: return 'Mythic';
    }
  }

  int get hatchTimeSeconds {
    switch (this) {
      case PetRarity.common: return 60; // 1 minute for testing
      case PetRarity.uncommon: return 300; // 5 minutes
      case PetRarity.rare: return 900; // 15 minutes
      case PetRarity.legendary: return 1800; // 30 minutes
      case PetRarity.mythic: return 3600; // 1 hour
    }
  }

  int get feedingCost {
    switch (this) {
      case PetRarity.common: return 5;
      case PetRarity.uncommon: return 15;
      case PetRarity.rare: return 40;
      case PetRarity.legendary: return 100;
      case PetRarity.mythic: return 250;
    }
  }

  int get happinessGain {
    switch (this) {
      case PetRarity.common: return 20;
      case PetRarity.uncommon: return 25;
      case PetRarity.rare: return 35;
      case PetRarity.legendary: return 50;
      case PetRarity.mythic: return 75;
    }
  }
}

extension PetRarityColorExtension on PetRarity {
  Color get color {
    switch (this) {
      case PetRarity.common: return const Color(0xFF9CA3AF);
      case PetRarity.uncommon: return const Color(0xFF10B981);
      case PetRarity.rare: return const Color(0xFF3B82F6);
      case PetRarity.legendary: return const Color(0xFFA855F7);
      case PetRarity.mythic: return const Color(0xFFF97316);
    }
  }
}

class Pet {
  final String id;
  final String name;
  final String icon;
  final PetType type;
  final PetRarity rarity;
  final int happiness; // 0-100
  final int hunger; // 0-100, 0 = starving
  final bool isHatched;
  final DateTime? hatchTime;
  final DateTime? lastFed;
  final String? eggItemId;

  Pet({
    String? id,
    required this.name,
    required this.icon,
    required this.type,
    required this.rarity,
    this.happiness = 50,
    this.hunger = 100,
    this.isHatched = false,
    this.hatchTime,
    this.lastFed,
    this.eggItemId,
  }) : id = id ?? const Uuid().v4();

  Pet copyWith({
    String? name,
    String? icon,
    PetType? type,
    PetRarity? rarity,
    int? happiness,
    int? hunger,
    bool? isHatched,
    DateTime? hatchTime,
    DateTime? lastFed,
    String? eggItemId,
  }) {
    return Pet(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      happiness: happiness ?? this.happiness,
      hunger: hunger ?? this.hunger,
      isHatched: isHatched ?? this.isHatched,
      hatchTime: hatchTime ?? this.hatchTime,
      lastFed: lastFed ?? this.lastFed,
      eggItemId: eggItemId ?? this.eggItemId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'type': type.index,
    'rarity': rarity.index,
    'happiness': happiness,
    'hunger': hunger,
    'isHatched': isHatched,
    'hatchTime': hatchTime?.toIso8601String(),
    'lastFed': lastFed?.toIso8601String(),
    'eggItemId': eggItemId,
  };

  factory Pet.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    final rarityIndex = json['rarity'] as int? ?? 0;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < PetType.values.length
        ? PetType.values[typeIndex]
        : PetType.fire;
    final safeRarity = rarityIndex >= 0 && rarityIndex < PetRarity.values.length
        ? PetRarity.values[rarityIndex]
        : PetRarity.common;

    return Pet(
      id: json['id'] ?? const Uuid().v4(),
      name: json['name'] ?? 'Unknown Pet',
      icon: json['icon'] ?? '🐾',
      type: safeType,
      rarity: safeRarity,
      happiness: (json['happiness'] as int?)?.clamp(0, 100) ?? 50,
      hunger: (json['hunger'] as int?)?.clamp(0, 100) ?? 100,
      isHatched: json['isHatched'] ?? false,
      hatchTime: json['hatchTime'] != null ? DateTime.tryParse(json['hatchTime']) : null,
      lastFed: json['lastFed'] != null ? DateTime.tryParse(json['lastFed']) : null,
      eggItemId: json['eggItemId'],
    );
  }

  String get statusEmoji {
    if (hunger <= 0) return '💀';
    if (happiness >= 80) return '😄';
    if (happiness >= 50) return '😊';
    if (happiness >= 20) return '😢';
    return '😫';
  }

  bool get canHatch {
    if (isHatched) return false;
    if (hatchTime == null) return false;
    return DateTime.now().isAfter(hatchTime!);
  }
}

// Pet eggs that can be purchased and hatched
class PetEgg {
  final String id;
  final String name;
  final String icon;
  final PetType type;
  final PetRarity rarity;
  final int buyPrice;

  const PetEgg({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.rarity,
    required this.buyPrice,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'type': type.index,
    'rarity': rarity.index,
    'buyPrice': buyPrice,
  };

  factory PetEgg.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    final rarityIndex = json['rarity'] as int? ?? 0;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < PetType.values.length
        ? PetType.values[typeIndex]
        : PetType.fire;
    final safeRarity = rarityIndex >= 0 && rarityIndex < PetRarity.values.length
        ? PetRarity.values[rarityIndex]
        : PetRarity.common;

    return PetEgg(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Egg',
      icon: json['icon'] ?? '🥚',
      type: safeType,
      rarity: safeRarity,
      buyPrice: (json['buyPrice'] as int?)?.clamp(0, 999999) ?? 0,
    );
  }
}

class PetLibrary {
  static final List<PetEgg> eggs = [
    // Common eggs
    PetEgg(id: 'egg_fire_common', name: 'Fire Egg', icon: '🥚🔥', type: PetType.fire, rarity: PetRarity.common, buyPrice: 25),
    PetEgg(id: 'egg_water_common', name: 'Water Egg', icon: '🥚💧', type: PetType.water, rarity: PetRarity.common, buyPrice: 25),
    PetEgg(id: 'egg_earth_common', name: 'Earth Egg', icon: '🥚🌍', type: PetType.earth, rarity: PetRarity.common, buyPrice: 25),
    PetEgg(id: 'egg_air_common', name: 'Air Egg', icon: '🥚💨', type: PetType.air, rarity: PetRarity.common, buyPrice: 25),

    // Uncommon eggs
    PetEgg(id: 'egg_shadow_uncommon', name: 'Shadow Egg', icon: '🥚🌑', type: PetType.shadow, rarity: PetRarity.uncommon, buyPrice: 75),
    PetEgg(id: 'egg_light_uncommon', name: 'Light Egg', icon: '🥚☀️', type: PetType.light, rarity: PetRarity.uncommon, buyPrice: 75),

    // Rare eggs
    PetEgg(id: 'egg_fire_rare', name: 'Phoenix Egg', icon: '🥚🔥', type: PetType.fire, rarity: PetRarity.rare, buyPrice: 200),
    PetEgg(id: 'egg_water_rare', name: 'Ocean Egg', icon: '🥚💧', type: PetType.water, rarity: PetRarity.rare, buyPrice: 200),

    // Legendary eggs
    PetEgg(id: 'egg_legendary', name: 'Dragon Egg', icon: '🥚🐉', type: PetType.fire, rarity: PetRarity.legendary, buyPrice: 500),
    PetEgg(id: 'egg_unicorn_legendary', name: 'Unicorn Egg', icon: '🥚🦄', type: PetType.light, rarity: PetRarity.legendary, buyPrice: 500),

    // Mythic egg
    PetEgg(id: 'egg_mythic', name: 'Mythical Egg', icon: '🥚✨', type: PetType.shadow, rarity: PetRarity.mythic, buyPrice: 1000),
  ];

  static Pet createPetFromEgg(PetEgg egg) {
    final petNames = _petNamesForType(egg.type, egg.rarity);
    return Pet(
      name: petNames[DateTime.now().millisecond % petNames.length],
      icon: _petIconForType(egg.type),
      type: egg.type,
      rarity: egg.rarity,
      hatchTime: DateTime.now().add(Duration(seconds: egg.rarity.hatchTimeSeconds)),
      eggItemId: egg.id,
    );
  }

  static List<String> _petNamesForType(PetType type, PetRarity rarity) {
    if (rarity == PetRarity.mythic) {
      return ['Luna', 'Phoenix', 'Titan', 'Nova'];
    }
    if (rarity == PetRarity.legendary) {
      return ['Ember', 'Storm', 'Rocky', 'Breeze', 'Shadow', 'Sparkle'];
    }
    switch (type) {
      case PetType.fire:
        return ['Flame', 'Blaze', 'Cinder', 'Ember'];
      case PetType.water:
        return ['Splash', 'Bubble', 'Wave', 'Droplet'];
      case PetType.earth:
        return ['Pebble', 'Boulder', 'Stone', 'Terra'];
      case PetType.air:
        return ['Breeze', 'Gust', 'Zephyr', 'Nimbus'];
      case PetType.shadow:
        return ['Shade', 'Phantom', 'Wisp', 'Gloom'];
      case PetType.light:
        return ['Glow', 'Radiance', 'Shimmer', 'Beam'];
    }
  }

  static String _petIconForType(PetType type) {
    switch (type) {
      case PetType.fire: return '🔥';
      case PetType.water: return '💧';
      case PetType.earth: return '🌱';
      case PetType.air: return '🦋';
      case PetType.shadow: return '👻';
      case PetType.light: return '✨';
    }
  }
}

// User's pet collection
class UserPets {
  final List<Pet> pets;
  final List<String> ownedEggIds;

  const UserPets({
    this.pets = const [],
    this.ownedEggIds = const [],
  });

  UserPets copyWith({
    List<Pet>? pets,
    List<String>? ownedEggIds,
  }) {
    return UserPets(
      pets: pets ?? this.pets,
      ownedEggIds: ownedEggIds ?? this.ownedEggIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'pets': pets.map((p) => p.toJson()).toList(),
    'ownedEggIds': ownedEggIds,
  };

  factory UserPets.fromJson(Map<String, dynamic> json) => UserPets(
    pets: (json['pets'] as List?)?.map((p) => Pet.fromJson(p)).toList() ?? [],
    ownedEggIds: List<String>.from(json['ownedEggIds'] ?? []),
  );

  Pet? getHatchedPet() {
    try {
      return pets.firstWhere((p) => p.isHatched);
    } catch (_) {
      return null;
    }
  }

  Pet? get incubatingPet {
    try {
      return pets.firstWhere((p) => !p.isHatched);
    } catch (_) {
      return null;
    }
  }
}