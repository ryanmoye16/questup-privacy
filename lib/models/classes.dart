import 'package:flutter/material.dart';
import 'inventory.dart';

enum CharacterClass {
  warrior,
  mage,
  rogue,
  ranger,
  cleric,
  paladin,
}

extension CharacterClassExtension on CharacterClass {
  String get displayName {
    switch (this) {
      case CharacterClass.warrior: return 'Warrior';
      case CharacterClass.mage: return 'Mage';
      case CharacterClass.rogue: return 'Rogue';
      case CharacterClass.ranger: return 'Ranger';
      case CharacterClass.cleric: return 'Cleric';
      case CharacterClass.paladin: return 'Paladin';
    }
  }

  String get icon {
    switch (this) {
      case CharacterClass.warrior: return '⚔️';
      case CharacterClass.mage: return '🔮';
      case CharacterClass.rogue: return '🗡️';
      case CharacterClass.ranger: return '🏹';
      case CharacterClass.cleric: return '✨';
      case CharacterClass.paladin: return '🛡️';
    }
  }

  String get description {
    switch (this) {
      case CharacterClass.warrior:
        return 'Masters of combat who thrive in the heart of battle. High strength and constitution.';
      case CharacterClass.mage:
        return 'Wielders of arcane power who manipulate the fabric of reality. High intelligence.';
      case CharacterClass.rogue:
        return 'Swift and cunning fighters who strike from the shadows. High speed and perception.';
      case CharacterClass.ranger:
        return 'Loyal companions of nature who excel at ranged combat. Balanced stats.';
      case CharacterClass.cleric:
        return 'Holy warriors who channel divine energy for healing and protection.';
      case CharacterClass.paladin:
        return 'Righteous champions who combine martial prowess with holy magic.';
    }
  }

  Color get primaryColor {
    switch (this) {
      case CharacterClass.warrior: return const Color(0xFFDC2626);
      case CharacterClass.mage: return const Color(0xFF7C3AED);
      case CharacterClass.rogue: return const Color(0xFF1F2937);
      case CharacterClass.ranger: return const Color(0xFF059669);
      case CharacterClass.cleric: return const Color(0xFFFBBF24);
      case CharacterClass.paladin: return const Color(0xFF3B82F6);
    }
  }

  /// Base stat bonuses for this class
  Map<String, int> get statBonuses {
    switch (this) {
      case CharacterClass.warrior:
        return {'strength': 3, 'constitution': 2, 'speed': 0};
      case CharacterClass.mage:
        return {'intelligence': 4, 'constitution': 0, 'speed': 1};
      case CharacterClass.rogue:
        return {'speed': 3, 'perception': 2, 'strength': 0};
      case CharacterClass.ranger:
        return {'perception': 2, 'strength': 1, 'constitution': 1};
      case CharacterClass.cleric:
        return {'constitution': 2, 'intelligence': 1, 'strength': 1};
      case CharacterClass.paladin:
        return {'strength': 2, 'constitution': 2, 'intelligence': 1};
    }
  }

  /// HP bonus per level
  int get hpPerLevel {
    switch (this) {
      case CharacterClass.warrior: return 15;
      case CharacterClass.mage: return 8;
      case CharacterClass.rogue: return 10;
      case CharacterClass.ranger: return 12;
      case CharacterClass.cleric: return 11;
      case CharacterClass.paladin: return 14;
    }
  }

  /// Mana bonus per level
  int get manaPerLevel {
    switch (this) {
      case CharacterClass.warrior: return 5;
      case CharacterClass.mage: return 15;
      case CharacterClass.rogue: return 8;
      case CharacterClass.ranger: return 10;
      case CharacterClass.cleric: return 12;
      case CharacterClass.paladin: return 10;
    }
  }

  /// Abilities this class can use
  List<String> get abilities {
    switch (this) {
      case CharacterClass.warrior:
        return ['Power Strike', 'Battle Cry', 'Iron Defense'];
      case CharacterClass.mage:
        return ['Fireball', 'Ice Shield', 'Arcane Blast'];
      case CharacterClass.rogue:
        return ['Backstab', 'Stealth', 'Poison Blade'];
      case CharacterClass.ranger:
        return ['Aim Shot', 'Trap', 'Nature\'s Call'];
      case CharacterClass.cleric:
        return ['Heal', 'Divine Shield', 'Smite'];
      case CharacterClass.paladin:
        return ['Holy Strike', 'Lay on Hands', 'Aura of Protection'];
    }
  }
}

class ClassSystem {
  static const List<CharacterClass> allClasses = CharacterClass.values;

  static CharacterClass fromIndex(int index) {
    return CharacterClass.values[index.clamp(0, CharacterClass.values.length - 1)];
  }

  /// Get class recommendation based on user's dominant stats
  static CharacterClass? recommendedForStats(ItemStats stats) {
    final total = stats.strength + stats.intelligence + stats.constitution +
        stats.perception + stats.speed;

    if (total == 0) return null;

    // Find highest stat
    if (stats.strength >= stats.intelligence && stats.strength >= stats.constitution &&
        stats.strength >= stats.perception && stats.strength >= stats.speed) {
      return CharacterClass.warrior;
    }
    if (stats.intelligence >= stats.constitution && stats.intelligence >= stats.perception) {
      return CharacterClass.mage;
    }
    if (stats.speed >= stats.perception) {
      return CharacterClass.rogue;
    }
    if (stats.perception >= stats.constitution) {
      return CharacterClass.ranger;
    }
    return CharacterClass.warrior;
  }
}