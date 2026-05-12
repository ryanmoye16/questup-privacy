import 'package:flutter/material.dart';

/// ============================================================================
/// QUESTUP PROGRESSION SYSTEM
/// ============================================================================
/// Long-term gamification with meaningful progression at every level.
/// Designed for players to enjoy for years without hitting a wall.
/// ============================================================================

// =============================================================================
// LEVELING SYSTEM
// =============================================================================

/// XP required to reach each level
/// Starts easy, grows gradually, never becomes impossible
class XpProgression {
  /// XP needed to go from level N-1 to level N
  static int xpForLevel(int level) {
    if (level <= 1) return 100;
    
    // Gentle curve: starts at 100, increases by ~15 XP per level
    // Level 10: 130 XP | Level 30: 430 XP | Level 50: 830 XP
    // Level 100: 1580 XP | Level 200: 3080 XP
    
    return 100 + (level - 1) * 15;
  }
  
  /// Total XP needed to reach level N from level 1
  static int totalXpForLevel(int level) {
    int total = 0;
    for (int i = 1; i < level; i++) {
      total += xpForLevel(i + 1);
    }
    return total;
  }
  
  /// Get level from total XP
  static int levelFromTotalXp(int totalXp) {
    int level = 1;
    int accumulated = 0;
    
    while (accumulated + xpForLevel(level + 1) <= totalXp) {
      accumulated += xpForLevel(level + 1);
      level++;
      if (level >= 999) break; // Cap at 999
    }
    
    return level;
  }
  
  /// XP curve feels rewarding - quick early levels, steady late levels
  static double xpMultiplier(int level) {
    // Bonus XP multiplier based on how long you've played
    // Early game: 1.0x | Mid game: 1.5x | Late game: 2.0x
    if (level < 20) return 1.0;
    if (level < 50) return 1.2;
    if (level < 100) return 1.5;
    if (level < 200) return 1.8;
    return 2.0;
  }
}

// =============================================================================
// AVATAR SYSTEM - Custom illustrated characters
// =============================================================================

enum AvatarTier { basic, bronze, silver, gold, platinum, diamond, mythic }

class AvatarDefinition {
  final String id;
  final String name;
  final String description;
  final String assetPath; // Path to image asset
  final int requiredLevel;
  final AvatarTier tier;
  final Color primaryColor;
  final Color secondaryColor;
  final List<String> accessories;

  const AvatarDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.assetPath,
    required this.requiredLevel,
    required this.tier,
    required this.primaryColor,
    required this.secondaryColor,
    this.accessories = const [],
  });
}

/// All unlockable avatars - custom themed characters
class AvatarLibrary {
  static const List<AvatarDefinition> allAvatars = [
    // ========== BASIC TIER (Level 1-10) ==========
    AvatarDefinition(
      id: 'novice_wizard',
      name: 'Novice Wizard',
      description: 'A young apprentice just beginning their journey.',
      assetPath: 'assets/avatars/novice_wizard.png',
      requiredLevel: 1,
      tier: AvatarTier.basic,
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFF6D28D9),
    ),
    AvatarDefinition(
      id: 'apprentice',
      name: 'Apprentice',
      description: 'Learning the ways of the quest.',
      assetPath: 'assets/avatars/novice_wizard.png',
      requiredLevel: 5,
      tier: AvatarTier.basic,
      primaryColor: Color(0xFF06B6D4),
      secondaryColor: Color(0xFF0891B2),
    ),
    
    // ========== BRONZE TIER (Level 10-25) ==========
    AvatarDefinition(
      id: 'forest_ranger',
      name: 'Forest Ranger',
      description: 'A skilled tracker who knows the wilderness.',
      assetPath: 'assets/avatars/forest_ranger.png',
      requiredLevel: 10,
      tier: AvatarTier.bronze,
      primaryColor: Color(0xFF10B981),
      secondaryColor: Color(0xFF059669),
    ),
    AvatarDefinition(
      id: 'battle_mage',
      name: 'Battle Mage',
      description: 'Combines might with magic.',
      assetPath: 'assets/avatars/dragon_knight.png',
      requiredLevel: 15,
      tier: AvatarTier.bronze,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFDC2626),
    ),
    AvatarDefinition(
      id: 'shadow_rogue',
      name: 'Shadow Rogue',
      description: 'Strikes from the darkness.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 20,
      tier: AvatarTier.bronze,
      primaryColor: Color(0xFF1F2937),
      secondaryColor: Color(0xFF374151),
    ),
    
    // ========== SILVER TIER (Level 25-50) ==========
    AvatarDefinition(
      id: 'knight_errant',
      name: 'Knight Errant',
      description: 'A wandering knight seeking glory.',
      assetPath: 'assets/avatars/dragon_knight.png',
      requiredLevel: 25,
      tier: AvatarTier.silver,
      primaryColor: Color(0xFF9CA3AF),
      secondaryColor: Color(0xFF6B7280),
    ),
    AvatarDefinition(
      id: 'nature_spirit',
      name: 'Nature Spirit',
      description: 'Connected to the ancient forests.',
      assetPath: 'assets/avatars/forest_ranger.png',
      requiredLevel: 30,
      tier: AvatarTier.silver,
      primaryColor: Color(0xFF22C55E),
      secondaryColor: Color(0xFF16A34A),
    ),
    AvatarDefinition(
      id: 'storm_lord',
      name: 'Storm Lord',
      description: 'Commands the power of lightning.',
      assetPath: 'assets/avatars/celestial_guardian.png',
      requiredLevel: 40,
      tier: AvatarTier.silver,
      primaryColor: Color(0xFF3B82F6),
      secondaryColor: Color(0xFF2563EB),
    ),
    
    // ========== GOLD TIER (Level 50-100) ==========
    AvatarDefinition(
      id: 'dragon_knight',
      name: 'Dragon Knight',
      description: 'Rides with the ancient dragons.',
      assetPath: 'assets/avatars/dragon_knight.png',
      requiredLevel: 50,
      tier: AvatarTier.gold,
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFD97706),
    ),
    AvatarDefinition(
      id: 'phoenix_ranger',
      name: 'Phoenix Ranger',
      description: 'Born from the ashes, forever rising.',
      assetPath: 'assets/avatars/dragon_knight.png',
      requiredLevel: 65,
      tier: AvatarTier.gold,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFF97316),
    ),
    AvatarDefinition(
      id: 'arcane_sage',
      name: 'Arcane Sage',
      description: 'Master of all magical arts.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 75,
      tier: AvatarTier.gold,
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFFA855F7),
    ),
    
    // ========== PLATINUM TIER (Level 100-200) ==========
    AvatarDefinition(
      id: 'celestial_guardian',
      name: 'Celestial Guardian',
      description: 'Blessed by the stars themselves.',
      assetPath: 'assets/avatars/celestial_guardian.png',
      requiredLevel: 100,
      tier: AvatarTier.platinum,
      primaryColor: Color(0xFF60A5FA),
      secondaryColor: Color(0xFF3B82F6),
    ),
    AvatarDefinition(
      id: 'void_walker',
      name: 'Void Walker',
      description: 'Traverses the space between worlds.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 125,
      tier: AvatarTier.platinum,
      primaryColor: Color(0xFF1E1B4B),
      secondaryColor: Color(0xFF312E81),
    ),
    AvatarDefinition(
      id: 'time_keeper',
      name: 'Time Keeper',
      description: 'Wields the flow of time itself.',
      assetPath: 'assets/avatars/celestial_guardian.png',
      requiredLevel: 150,
      tier: AvatarTier.platinum,
      primaryColor: Color(0xFFA855F7),
      secondaryColor: Color(0xFF9333EA),
    ),
    
    // ========== DIAMOND TIER (Level 200-500) ==========
    AvatarDefinition(
      id: 'cosmic_champion',
      name: 'Cosmic Champion',
      description: 'Champion of the cosmos itself.',
      assetPath: 'assets/avatars/celestial_guardian.png',
      requiredLevel: 200,
      tier: AvatarTier.diamond,
      primaryColor: Color(0xFFFBBF24),
      secondaryColor: Color(0xFFF59E0B),
    ),
    AvatarDefinition(
      id: 'eternal_guardian',
      name: 'Eternal Guardian',
      description: 'Has stood watch since the beginning.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 300,
      tier: AvatarTier.diamond,
      primaryColor: Color(0xFFE5E7EB),
      secondaryColor: Color(0xFFD1D5DB),
    ),
    AvatarDefinition(
      id: 'dimensional_hero',
      name: 'Dimensional Hero',
      description: 'Exists across all realities.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 400,
      tier: AvatarTier.diamond,
      primaryColor: Color(0xFF14B8A6),
      secondaryColor: Color(0xFF0D9488),
    ),
    
    // ========== MYTHIC TIER (Level 500+) ==========
    AvatarDefinition(
      id: 'infinite_ones',
      name: 'The Infinite One',
      description: 'Beyond mortal comprehension.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 500,
      tier: AvatarTier.mythic,
      primaryColor: Color(0xFFFFD700),
      secondaryColor: Color(0xFFEF4444),
    ),
    AvatarDefinition(
      id: 'cosmic_deity',
      name: 'Cosmic Deity',
      description: 'Ascended beyond all mortal limits.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 750,
      tier: AvatarTier.mythic,
      primaryColor: Color(0xFFFFD700),
      secondaryColor: Color(0xFF8B5CF6),
    ),
    AvatarDefinition(
      id: 'transcendent',
      name: 'The Transcendent',
      description: 'Ultimate mastery of self and universe.',
      assetPath: 'assets/avatars/infinite_one.png',
      requiredLevel: 1000,
      tier: AvatarTier.mythic,
      primaryColor: Color(0xFFFFFFFF),
      secondaryColor: Color(0xFFFFD700),
    ),
  ];

  static List<AvatarDefinition> unlockedForLevel(int level) {
    return allAvatars.where((a) => a.requiredLevel <= level).toList();
  }

  static AvatarDefinition? nextUnlockForLevel(int level) {
    final next = allAvatars.where((a) => a.requiredLevel > level).toList();
    if (next.isEmpty) return null;
    next.sort((a, b) => a.requiredLevel.compareTo(b.requiredLevel));
    return next.first;
  }

  static String tierDisplayName(AvatarTier tier) {
    switch (tier) {
      case AvatarTier.basic: return 'Basic';
      case AvatarTier.bronze: return 'Bronze';
      case AvatarTier.silver: return 'Silver';
      case AvatarTier.gold: return 'Gold';
      case AvatarTier.platinum: return 'Platinum';
      case AvatarTier.diamond: return 'Diamond';
      case AvatarTier.mythic: return 'Mythic';
    }
  }

  static Color tierColor(AvatarTier tier) {
    switch (tier) {
      case AvatarTier.basic: return const Color(0xFF6B7280);
      case AvatarTier.bronze: return const Color(0xFFCD7F32);
      case AvatarTier.silver: return const Color(0xFFC0C0C0);
      case AvatarTier.gold: return const Color(0xFFFFD700);
      case AvatarTier.platinum: return const Color(0xFFE5E4E2);
      case AvatarTier.diamond: return const Color(0xFFB9F2FF);
      case AvatarTier.mythic: return const Color(0xFFFF6B6B);
    }
  }
}

// =============================================================================
// PRESTIGE SYSTEM - Infinite progression
// =============================================================================

class PrestigeSystem {
  /// How many total completions needed per prestige level
  static const int completionsPerPrestige = 1000;
  
  /// Bonus XP multiplier per prestige level
  static double xpMultiplierPerPrestige(int prestigeLevel) {
    return 1.0 + (prestigeLevel * 0.25); // +25% XP per prestige level
  }
  
  /// Bonus streak preservation per prestige level
  static int streakPreservationPerPrestige(int prestigeLevel) {
    return prestigeLevel; // Keep N days of streak after break
  }
  
  /// Get prestige level from total completions
  static int prestigeLevel(int totalCompletions) {
    return totalCompletions ~/ completionsPerPrestige;
  }
  
  /// Completions needed for next prestige
  static int completionsToNextPrestige(int totalCompletions) {
    final current = prestigeLevel(totalCompletions);
    return ((current + 1) * completionsPerPrestige) - totalCompletions;
  }
}

// =============================================================================
// MILESTONE REWARDS
// =============================================================================

class MilestoneReward {
  final int level;
  final String title;
  final String description;
  final String icon;
  final String type; // 'avatar', 'title', 'badge', 'frame', 'theme'

  const MilestoneReward({
    required this.level,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
  });
}

class MilestoneRewards {
  static const List<MilestoneReward> levelMilestones = [
    // Level 1-10: Basics
    MilestoneReward(level: 1, title: 'First Steps', description: 'Created your first quest!', icon: '🎯', type: 'badge'),
    MilestoneReward(level: 3, title: 'Getting Started', description: 'Reached level 3', icon: '⭐', type: 'badge'),
    MilestoneReward(level: 5, title: 'Apprentice', description: 'Reached level 5', icon: '🌟', type: 'title'),
    MilestoneReward(level: 7, title: 'Week Warrior', description: '7 day streak achieved!', icon: '🔥', type: 'badge'),
    MilestoneReward(level: 10, title: 'Double Digits', description: 'Reached level 10', icon: '💫', type: 'avatar'),
    
    // Level 10-25: Bronze Era
    MilestoneReward(level: 15, title: 'Halfway There', description: 'Reached level 15', icon: '⚔️', type: 'badge'),
    MilestoneReward(level: 20, title: 'Dedicated', description: 'Reached level 20', icon: '🏆', type: 'badge'),
    MilestoneReward(level: 25, title: 'Quarter Century', description: 'Reached level 25', icon: '👑', type: 'frame'),
    
    // Level 25-50: Silver Era
    MilestoneReward(level: 30, title: 'Champion', description: 'Reached level 30', icon: '🎖️', type: 'title'),
    MilestoneReward(level: 35, title: 'Veteran', description: 'Reached level 35', icon: '🎖️', type: 'badge'),
    MilestoneReward(level: 40, title: 'Expert', description: 'Reached level 40', icon: '💎', type: 'badge'),
    MilestoneReward(level: 45, title: 'Elite', description: 'Reached level 45', icon: '💎', type: 'badge'),
    MilestoneReward(level: 50, title: 'Halfway Master', description: 'Reached level 50', icon: '🌟', type: 'avatar'),
    
    // Level 50-100: Gold Era
    MilestoneReward(level: 60, title: 'Master', description: 'Reached level 60', icon: '🔥', type: 'title'),
    MilestoneReward(level: 70, title: 'Grandmaster', description: 'Reached level 70', icon: '⚡', type: 'badge'),
    MilestoneReward(level: 80, title: 'Legend', description: 'Reached level 80', icon: '⚡', type: 'badge'),
    MilestoneReward(level: 90, title: 'Mythic', description: 'Reached level 90', icon: '🌟', type: 'badge'),
    MilestoneReward(level: 100, title: 'Century', description: 'Reached level 100!', icon: '👑', type: 'avatar'),
    
    // Level 100+: Diamond Era
    MilestoneReward(level: 125, title: 'Immortal', description: 'Reached level 125', icon: '⚔️', type: 'title'),
    MilestoneReward(level: 150, title: 'Eternal', description: 'Reached level 150', icon: '✨', type: 'badge'),
    MilestoneReward(level: 175, title: 'Divine', description: 'Reached level 175', icon: '✨', type: 'badge'),
    MilestoneReward(level: 200, title: 'Double Century', description: 'Reached level 200!', icon: '👑', type: 'avatar'),
    MilestoneReward(level: 250, title: 'Ascended', description: 'Reached level 250', icon: '🌟', type: 'badge'),
    MilestoneReward(level: 300, title: 'Transcendent', description: 'Reached level 300', icon: '⭐', type: 'title'),
    MilestoneReward(level: 400, title: 'Beyond Limits', description: 'Reached level 400', icon: '💫', type: 'badge'),
    MilestoneReward(level: 500, title: 'Infinite', description: 'Reached level 500!', icon: '🌟', type: 'avatar'),
    MilestoneReward(level: 750, title: 'Transcendent One', description: 'Reached level 750', icon: '⚡', type: 'title'),
    MilestoneReward(level: 1000, title: 'Ultimate', description: 'Reached level 1000! You are eternal.', icon: '👑', type: 'avatar'),
  ];

  static MilestoneReward? getRewardForLevel(int level) {
    try {
      return levelMilestones.firstWhere((m) => m.level == level);
    } catch (_) {
      return null;
    }
  }

  static bool hasRewardAtLevel(int level) {
    return levelMilestones.any((m) => m.level == level);
  }
}

// =============================================================================
// PLAYER TITLES
// =============================================================================

class PlayerTitle {
  final int level;
  final String title;
  final String prefix; // Shows before name: "Champion Ryan"

  const PlayerTitle({
    required this.level,
    required this.title,
    required this.prefix,
  });
}

class PlayerTitles {
  static const List<PlayerTitle> allTitles = [
    // Early game titles
    PlayerTitle(level: 1, title: 'Novice', prefix: ''),
    PlayerTitle(level: 5, title: 'Apprentice', prefix: 'Apprentice'),
    PlayerTitle(level: 10, title: 'Journeyman', prefix: 'Journeyman'),
    PlayerTitle(level: 15, title: 'Adept', prefix: 'Adept'),
    PlayerTitle(level: 20, title: 'Expert', prefix: 'Expert'),
    
    // Mid game titles
    PlayerTitle(level: 30, title: 'Master', prefix: 'Master'),
    PlayerTitle(level: 40, title: 'Grandmaster', prefix: 'Grandmaster'),
    PlayerTitle(level: 50, title: 'Champion', prefix: 'Champion'),
    PlayerTitle(level: 65, title: 'Hero', prefix: 'Hero'),
    PlayerTitle(level: 75, title: 'Legend', prefix: 'Legend'),
    
    // Late game titles
    PlayerTitle(level: 100, title: 'Mythic', prefix: 'Mythic'),
    PlayerTitle(level: 150, title: 'Immortal', prefix: 'Immortal'),
    PlayerTitle(level: 200, title: 'Eternal', prefix: 'Eternal'),
    PlayerTitle(level: 300, title: 'Divine', prefix: 'Divine'),
    PlayerTitle(level: 500, title: 'Cosmic', prefix: 'Cosmic'),
    PlayerTitle(level: 1000, title: 'Infinite', prefix: 'The Infinite'),
  ];

  static String titleForLevel(int level) {
    String current = 'Novice';
    for (final t in allTitles) {
      if (t.level <= level) {
        current = t.title;
      }
    }
    return current;
  }

  static String prefixForLevel(int level) {
    String current = '';
    for (final t in allTitles) {
      if (t.level <= level) {
        current = t.prefix;
      }
    }
    return current;
  }
}
