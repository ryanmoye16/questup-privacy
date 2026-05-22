import 'package:uuid/uuid.dart';

// Equipment slot types
enum EquipmentSlot {
  head,
  armor,
  weapon,
  shield,
  pet,
  mount,
  background,
  chatFrame,
}

extension EquipmentSlotExtension on EquipmentSlot {
  String get displayName {
    switch (this) {
      case EquipmentSlot.head: return 'Head';
      case EquipmentSlot.armor: return 'Armor';
      case EquipmentSlot.weapon: return 'Weapon';
      case EquipmentSlot.shield: return 'Shield';
      case EquipmentSlot.pet: return 'Pet';
      case EquipmentSlot.mount: return 'Mount';
      case EquipmentSlot.background: return 'Background';
      case EquipmentSlot.chatFrame: return 'Frame';
    }
  }

  String get icon {
    switch (this) {
      case EquipmentSlot.head: return '🪖';
      case EquipmentSlot.armor: return '🛡️';
      case EquipmentSlot.weapon: return '⚔️';
      case EquipmentSlot.shield: return '🛡️';
      case EquipmentSlot.pet: return '🐾';
      case EquipmentSlot.mount: return '🐎';
      case EquipmentSlot.background: return '🖼️';
      case EquipmentSlot.chatFrame: return '💬';
    }
  }
}

// Rarity levels for items
enum ItemRarity {
  common,
  uncommon,
  rare,
  legendary,
  mythic,
}

extension ItemRarityExtension on ItemRarity {
  String get displayName {
    switch (this) {
      case ItemRarity.common: return 'Common';
      case ItemRarity.uncommon: return 'Uncommon';
      case ItemRarity.rare: return 'Rare';
      case ItemRarity.legendary: return 'Legendary';
      case ItemRarity.mythic: return 'Mythic';
    }
  }

  int get goldMultiplier {
    switch (this) {
      case ItemRarity.common: return 1;
      case ItemRarity.uncommon: return 2;
      case ItemRarity.rare: return 5;
      case ItemRarity.legendary: return 10;
      case ItemRarity.mythic: return 25;
    }
  }

  int get dropChancePercent {
    switch (this) {
      case ItemRarity.common: return 60;
      case ItemRarity.uncommon: return 25;
      case ItemRarity.rare: return 10;
      case ItemRarity.legendary: return 4;
      case ItemRarity.mythic: return 1;
    }
  }
}

// Item types beyond equipment
enum ItemType {
  equipment,
  consumable,
  questItem,
  material,
  gem,
}

extension ItemTypeExtension on ItemType {
  String get displayName {
    switch (this) {
      case ItemType.equipment: return 'Equipment';
      case ItemType.consumable: return 'Consumable';
      case ItemType.questItem: return 'Quest Item';
      case ItemType.material: return 'Material';
      case ItemType.gem: return 'Gem';
    }
  }
}

// Stats that equipment can provide
class ItemStats {
  final int strength;
  final int intelligence;
  final int constitution;
  final int perception;
  final int speed;

  const ItemStats({
    this.strength = 0,
    this.intelligence = 0,
    this.constitution = 0,
    this.perception = 0,
    this.speed = 0,
  });

  ItemStats operator +(ItemStats other) {
    return ItemStats(
      strength: strength + other.strength,
      intelligence: intelligence + other.intelligence,
      constitution: constitution + other.constitution,
      perception: perception + other.perception,
      speed: speed + other.speed,
    );
  }

  Map<String, dynamic> toJson() => {
    'strength': strength,
    'intelligence': intelligence,
    'constitution': constitution,
    'perception': perception,
    'speed': speed,
  };

  factory ItemStats.fromJson(Map<String, dynamic> json) => ItemStats(
    strength: json['strength'] ?? 0,
    intelligence: json['intelligence'] ?? 0,
    constitution: json['constitution'] ?? 0,
    perception: json['perception'] ?? 0,
    speed: json['speed'] ?? 0,
  );

  static const ItemStats zero = ItemStats();
}

// Base Item class
class Item {
  final String id;
  final String name;
  final String description;
  final String icon;
  final ItemType type;
  final ItemRarity rarity;
  final int buyPrice;
  final int sellPrice;
  final bool isOwned;
  final bool isEquipped;
  final EquipmentSlot? slot;
  final ItemStats stats;
  final int levelRequired;

  Item({
    String? id,
    required this.name,
    this.description = '',
    required this.icon,
    required this.type,
    this.rarity = ItemRarity.common,
    this.buyPrice = 0,
    this.sellPrice = 0,
    this.isOwned = false,
    this.isEquipped = false,
    this.slot,
    this.stats = const ItemStats(),
    this.levelRequired = 1,
  }) : id = id ?? const Uuid().v4();

  Item copyWith({
    String? name,
    String? description,
    String? icon,
    ItemType? type,
    ItemRarity? rarity,
    int? buyPrice,
    int? sellPrice,
    bool? isOwned,
    bool? isEquipped,
    EquipmentSlot? slot,
    ItemStats? stats,
    int? levelRequired,
  }) {
    return Item(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      isOwned: isOwned ?? this.isOwned,
      isEquipped: isEquipped ?? this.isEquipped,
      slot: slot ?? this.slot,
      stats: stats ?? this.stats,
      levelRequired: levelRequired ?? this.levelRequired,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'icon': icon,
    'type': type.index,
    'rarity': rarity.index,
    'buyPrice': buyPrice,
    'sellPrice': sellPrice,
    'isOwned': isOwned,
    'isEquipped': isEquipped,
    'slot': slot?.index,
    'stats': stats.toJson(),
    'levelRequired': levelRequired,
  };

  factory Item.fromJson(Map<String, dynamic> json) {
    final typeIndex = json['type'] as int? ?? 0;
    final rarityIndex = json['rarity'] as int? ?? 0;
    final slotIndex = json['slot'] as int?;
    // Bounds check to prevent RangeError if enum values change
    final safeType = typeIndex >= 0 && typeIndex < ItemType.values.length
        ? ItemType.values[typeIndex]
        : ItemType.equipment;
    final safeRarity = rarityIndex >= 0 && rarityIndex < ItemRarity.values.length
        ? ItemRarity.values[rarityIndex]
        : ItemRarity.common;
    EquipmentSlot? safeSlot;
    if (slotIndex != null && slotIndex >= 0 && slotIndex < EquipmentSlot.values.length) {
      safeSlot = EquipmentSlot.values[slotIndex];
    }

    return Item(
      id: json['id'] ?? const Uuid().v4(),
      name: json['name'] ?? 'Unknown Item',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '📦',
      type: safeType,
      rarity: safeRarity,
      buyPrice: (json['buyPrice'] as int?)?.clamp(0, 999999) ?? 0,
      sellPrice: (json['sellPrice'] as int?)?.clamp(0, 999999) ?? 0,
      isOwned: json['isOwned'] ?? false,
      isEquipped: json['isEquipped'] ?? false,
      slot: safeSlot,
      stats: json['stats'] != null ? ItemStats.fromJson(json['stats']) : const ItemStats(),
      levelRequired: (json['levelRequired'] as int?)?.clamp(1, 999) ?? 1,
    );
  }
}

// Equipment definitions - all items in the game
class ItemLibrary {
  static final List<Item> weapons = [
    Item(
      id: 'weapon_wooden_sword',
      name: 'Wooden Sword',
      description: 'A basic training sword. Every hero starts here.',
      icon: '🗡️',
      type: ItemType.equipment,
      rarity: ItemRarity.common,
      slot: EquipmentSlot.weapon,
      buyPrice: 0,
      sellPrice: 5,
      stats: ItemStats(strength: 1),
      levelRequired: 1,
    ),
    Item(
      id: 'weapon_iron_sword',
      name: 'Iron Sword',
      description: 'A sturdy iron blade. Reliable and effective.',
      icon: '⚔️',
      type: ItemType.equipment,
      rarity: ItemRarity.uncommon,
      slot: EquipmentSlot.weapon,
      buyPrice: 50,
      sellPrice: 25,
      stats: ItemStats(strength: 3, speed: 1),
      levelRequired: 5,
    ),
    Item(
      id: 'weapon_steel_blade',
      name: 'Steel Blade',
      description: 'A finely crafted steel sword with excellent balance.',
      icon: '⚔️',
      type: ItemType.equipment,
      rarity: ItemRarity.rare,
      slot: EquipmentSlot.weapon,
      buyPrice: 150,
      sellPrice: 75,
      stats: ItemStats(strength: 5, speed: 2),
      levelRequired: 10,
    ),
    Item(
      id: 'weapon_fire_sword',
      name: 'Flame Tongue',
      description: 'A sword imbued with the essence of fire.',
      icon: '🔥',
      type: ItemType.equipment,
      rarity: ItemRarity.legendary,
      slot: EquipmentSlot.weapon,
      buyPrice: 500,
      sellPrice: 250,
      stats: ItemStats(strength: 8, intelligence: 3, speed: 2),
      levelRequired: 20,
    ),
    Item(
      id: 'weapon_void_blade',
      name: 'Void Blade',
      description: 'A blade forged from the fabric of reality itself.',
      icon: '🌌',
      type: ItemType.equipment,
      rarity: ItemRarity.mythic,
      slot: EquipmentSlot.weapon,
      buyPrice: 2000,
      sellPrice: 1000,
      stats: ItemStats(strength: 15, intelligence: 10, speed: 5),
      levelRequired: 35,
    ),
  ];

  static final List<Item> armor = [
    Item(
      id: 'armor_leather',
      name: 'Leather Armor',
      description: 'Basic protection made from treated leather.',
      icon: '🦺',
      type: ItemType.equipment,
      rarity: ItemRarity.common,
      slot: EquipmentSlot.armor,
      buyPrice: 0,
      sellPrice: 8,
      stats: ItemStats(constitution: 2),
      levelRequired: 1,
    ),
    Item(
      id: 'armor_chain',
      name: 'Chain Mail',
      description: 'Interlocking metal rings provide solid defense.',
      icon: '⛓️',
      type: ItemType.equipment,
      rarity: ItemRarity.uncommon,
      slot: EquipmentSlot.armor,
      buyPrice: 75,
      sellPrice: 38,
      stats: ItemStats(constitution: 5, speed: -1),
      levelRequired: 8,
    ),
    Item(
      id: 'armor_plate',
      name: 'Steel Plate',
      description: 'Heavy plate armor offering maximum protection.',
      icon: '🛡️',
      type: ItemType.equipment,
      rarity: ItemRarity.rare,
      slot: EquipmentSlot.armor,
      buyPrice: 200,
      sellPrice: 100,
      stats: ItemStats(constitution: 8, strength: 2),
      levelRequired: 15,
    ),
    Item(
      id: 'armor_dragon',
      name: 'Dragonscale Armor',
      description: 'Armor crafted from the scales of a fallen dragon.',
      icon: '🐉',
      type: ItemType.equipment,
      rarity: ItemRarity.legendary,
      slot: EquipmentSlot.armor,
      buyPrice: 800,
      sellPrice: 400,
      stats: ItemStats(constitution: 12, strength: 5, speed: 3),
      levelRequired: 25,
    ),
  ];

  static final List<Item> helmets = [
    Item(
      id: 'helm_leather',
      name: 'Leather Cap',
      description: 'A simple leather cap for basic head protection.',
      icon: '🧢',
      type: ItemType.equipment,
      rarity: ItemRarity.common,
      slot: EquipmentSlot.head,
      buyPrice: 0,
      sellPrice: 5,
      stats: ItemStats(constitution: 1),
      levelRequired: 1,
    ),
    Item(
      id: 'helm_iron',
      name: 'Iron Helm',
      description: 'A sturdy iron helmet that protects the skull.',
      icon: '🪖',
      type: ItemType.equipment,
      rarity: ItemRarity.uncommon,
      slot: EquipmentSlot.head,
      buyPrice: 45,
      sellPrice: 23,
      stats: ItemStats(constitution: 3, perception: 1),
      levelRequired: 6,
    ),
    Item(
      id: 'helm_wizard',
      name: 'Wizard Hat',
      description: 'A pointed hat that enhances magical abilities.',
      icon: '🎩',
      type: ItemType.equipment,
      rarity: ItemRarity.rare,
      slot: EquipmentSlot.head,
      buyPrice: 180,
      sellPrice: 90,
      stats: ItemStats(intelligence: 6, constitution: 2),
      levelRequired: 12,
    ),
  ];

  static final List<Item> shields = [
    Item(
      id: 'shield_wooden',
      name: 'Wooden Shield',
      description: 'A basic wooden shield. Better than nothing.',
      icon: '🪵',
      type: ItemType.equipment,
      rarity: ItemRarity.common,
      slot: EquipmentSlot.shield,
      buyPrice: 0,
      sellPrice: 4,
      stats: ItemStats(constitution: 1),
      levelRequired: 1,
    ),
    Item(
      id: 'shield_iron',
      name: 'Iron Shield',
      description: 'A sturdy iron shield that can deflect blows.',
      icon: '🛡️',
      type: ItemType.equipment,
      rarity: ItemRarity.uncommon,
      slot: EquipmentSlot.shield,
      buyPrice: 60,
      sellPrice: 30,
      stats: ItemStats(constitution: 4, strength: 1),
      levelRequired: 7,
    ),
  ];

  static final List<Item> consumables = [
    Item(
      id: 'potion_health',
      name: 'Health Potion',
      description: 'Restores 25 HP when consumed.',
      icon: '❤️',
      type: ItemType.consumable,
      rarity: ItemRarity.common,
      buyPrice: 10,
      sellPrice: 5,
      levelRequired: 1,
    ),
    Item(
      id: 'potion_mana',
      name: 'Mana Potion',
      description: 'Restores 20 mana when consumed.',
      icon: '💙',
      type: ItemType.consumable,
      rarity: ItemRarity.common,
      buyPrice: 15,
      sellPrice: 8,
      levelRequired: 1,
    ),
    Item(
      id: 'potion_xp',
      name: 'XP Elixir',
      description: 'Grants 25 bonus XP. Must be used before level up.',
      icon: '⭐',
      type: ItemType.consumable,
      rarity: ItemRarity.uncommon,
      buyPrice: 30,
      sellPrice: 15,
      levelRequired: 5,
    ),
    Item(
      id: 'pet_food',
      name: 'Pet Food',
      description: 'Feeds your pet and increases happiness.',
      icon: '🍖',
      type: ItemType.consumable,
      rarity: ItemRarity.common,
      buyPrice: 5,
      sellPrice: 2,
      levelRequired: 1,
    ),
  ];

  static final List<Item> backgrounds = [
    Item(
      id: 'bg_default',
      name: 'Stone Walls',
      description: 'Simple stone walls. Cozy, if minimalist.',
      icon: '🧱',
      type: ItemType.equipment,
      rarity: ItemRarity.common,
      slot: EquipmentSlot.background,
      buyPrice: 0,
      sellPrice: 5,
      levelRequired: 1,
    ),
    Item(
      id: 'bg_forest',
      name: 'Enchanted Forest',
      description: 'A mystical forest with towering trees.',
      icon: '🌲',
      type: ItemType.equipment,
      rarity: ItemRarity.uncommon,
      slot: EquipmentSlot.background,
      buyPrice: 75,
      sellPrice: 38,
      levelRequired: 5,
    ),
    Item(
      id: 'bg_castle',
      name: 'Castle Interior',
      description: 'A grand castle room with tapestries.',
      icon: '🏰',
      type: ItemType.equipment,
      rarity: ItemRarity.rare,
      slot: EquipmentSlot.background,
      buyPrice: 200,
      sellPrice: 100,
      levelRequired: 15,
    ),
    Item(
      id: 'bg_space',
      name: 'Cosmic Void',
      description: 'The infinite expanse of space.',
      icon: '🌌',
      type: ItemType.equipment,
      rarity: ItemRarity.legendary,
      slot: EquipmentSlot.background,
      buyPrice: 600,
      sellPrice: 300,
      levelRequired: 25,
    ),
  ];

  static final List<Item> gems = [
    Item(
      id: 'gem_bronze',
      name: 'Bronze Gem',
      description: 'A common gem with faint magical energy.',
      icon: '🟤',
      type: ItemType.gem,
      rarity: ItemRarity.common,
      buyPrice: 25,
      sellPrice: 12,
      levelRequired: 1,
    ),
    Item(
      id: 'gem_silver',
      name: 'Silver Gem',
      description: 'A shimmering silver gem.',
      icon: '🪙',
      type: ItemType.gem,
      rarity: ItemRarity.uncommon,
      buyPrice: 75,
      sellPrice: 38,
      levelRequired: 5,
    ),
    Item(
      id: 'gem_gold',
      name: 'Gold Gem',
      description: 'A radiant golden gem worth collecting.',
      icon: '💎',
      type: ItemType.gem,
      rarity: ItemRarity.rare,
      buyPrice: 200,
      sellPrice: 100,
      levelRequired: 10,
    ),
  ];

  static List<Item> get allItems => [
    ...weapons,
    ...armor,
    ...helmets,
    ...shields,
    ...consumables,
    ...backgrounds,
    ...gems,
  ];

  static Item? getById(String id) {
    try {
      return allItems.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<Item> getBySlot(EquipmentSlot slot) {
    return allItems.where((item) => item.slot == slot).toList();
  }

  static List<Item> getByRarity(ItemRarity rarity) {
    return allItems.where((item) => item.rarity == rarity).toList();
  }

  static List<Item> getShopItems({int? maxPrice, int? minLevel}) {
    return allItems.where((item) {
      if (maxPrice != null && item.buyPrice > maxPrice) return false;
      if (minLevel != null && item.levelRequired < minLevel) return false;
      return item.buyPrice > 0; // Only items that can be bought
    }).toList();
  }
}

// User inventory and gold
class UserInventory {
  final int gold;
  final List<String> ownedItemIds;
  final Map<String, bool> equippedItems; // itemId -> isEquipped

  const UserInventory({
    this.gold = 100,
    this.ownedItemIds = const [],
    this.equippedItems = const {},
  });

  UserInventory copyWith({
    int? gold,
    List<String>? ownedItemIds,
    Map<String, bool>? equippedItems,
  }) {
    return UserInventory(
      gold: gold ?? this.gold,
      ownedItemIds: ownedItemIds ?? this.ownedItemIds,
      equippedItems: equippedItems ?? this.equippedItems,
    );
  }

  bool ownsItem(String itemId) => ownedItemIds.contains(itemId);
  bool isEquipped(String itemId) => equippedItems[itemId] ?? false;

  Map<String, dynamic> toJson() => {
    'gold': gold,
    'ownedItemIds': ownedItemIds,
    'equippedItems': equippedItems,
  };

  factory UserInventory.fromJson(Map<String, dynamic> json) => UserInventory(
    gold: json['gold'] ?? 100,
    ownedItemIds: List<String>.from(json['ownedItemIds'] ?? []),
    equippedItems: Map<String, bool>.from(json['equippedItems'] ?? {}),
  );

  // Calculate total stats from equipped items
  ItemStats get totalEquipmentStats {
    ItemStats total = ItemStats.zero;
    for (final entry in equippedItems.entries) {
      if (entry.value) {
        final item = ItemLibrary.getById(entry.key);
        if (item != null) {
          total = total + item.stats;
        }
      }
    }
    return total;
  }
}