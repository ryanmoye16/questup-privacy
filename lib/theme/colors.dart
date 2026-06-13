import 'package:flutter/material.dart';

/// QuestUp Color System - "Epic Forge" Theme
/// A rich, game-inspired palette with strong RPG identity
class AppColors {
  // ===== EPIC FORGE PRIMARY PALETTE =====
  
  // Gold - Achievement, treasure, rewards (warmer, richer)
  static const Color goldPrimary = Color(0xFFFFB800);       // Rich amber gold
  static const Color goldLight = Color(0xFFFFD54F);        // Light gold
  static const Color goldDark = Color(0xFFD4920A);          // Deep gold
  static const Color goldMuted = Color(0xFFB8860B);         // Dark gold for shadows
  static const Color goldPure = Color(0xFFFFD700);          // Pure gold (legacy literals)
  
  // Royal Purple - Mystical, premium, wisdom (deeper, richer)
  static const Color royalPurple = Color(0xFF7C3AED);        // Vivid purple
  static const Color purpleLight = Color(0xFFA78BFA);        // Light purple
  static const Color purpleDeep = Color(0xFF5B21B6);         // Deep purple
  static const Color purpleMuted = Color(0xFF6D28D9);        // Muted purple
  
  // Emerald - Growth, nature, success (vibrant)
  static const Color emerald = Color(0xFF10B981);           // Rich emerald
  static const Color emeraldLight = Color(0xFF34D399);       // Light emerald
  static const Color emeraldDark = Color(0xFF059669);        // Deep emerald
  
  // Fire/Ember - Streaks, energy, warmth (gradient pair)
  static const Color fireEmber = Color(0xFFEF4444);         // Bright ember red
  static const Color fireAmber = Color(0xFFF97316);         // Warm amber
  static const Color fireGold = Color(0xFFFBBF24);          // Fire gold accent
  static const Color fireRed = Color(0xFFDC2626);          // Alias for fireEmber (backward compat)
  
  // ===== EPIC FORGE BACKGROUNDS =====
  
  // Light mode - warm parchment tones
  static const Color parchmentLight = Color(0xFFFEFAF4);    // Warm off-white
  static const Color parchmentWarm = Color(0xFFF5F0E8);      // Slightly darker warm
  static const Color parchmentCardLight = Color(0xFFFFFFFF); // Pure white cards
  static const Color parchmentCardWarm = Color(0xFFFFFBF5); // Warm white cards
  
  // Dark mode - rich dark tones (like game UI)
  static const Color obsidianDark = Color(0xFF0F0E0D);      // Near black with warmth
  static const Color obsidianSurface = Color(0xFF1A1816);    // Dark surface
  static const Color obsidianCard = Color(0xFF252220);      // Card background
  static const Color obsidianElevated = Color(0xFF302C2A);   // Elevated surfaces
  
  // ===== EPIC FORGE TEXT =====
  
  // Light mode text (warm, readable)
  static const Color textDark = Color(0xFF1C1917);           // Primary text
  static const Color textMedium = Color(0xFF57534E);         // Secondary text  
  static const Color textLight = Color(0xFF78716C);          // Tertiary text
  static const Color textMuted = Color(0xFFA8A29E);          // Muted text
  
  // Dark mode text (warm whites)
  static const Color textLightPrimary = Color(0xFFF5F5F4);   // Primary text
  static const Color textLightSecondary = Color(0xFFE7E5E4); // Secondary text
  static const Color textLightTertiary = Color(0xFFD6D3D1); // Tertiary text
  static const Color textLightMuted = Color(0xFFA8A29E);    // Muted text
  
  // ===== LEGACY MAPPINGS (for backward compatibility) =====
  static const Color limeGreen = emerald;
  static const Color limeGreenDark = emeraldLight;
  static const Color cyan = royalPurple;
  static const Color coral = fireAmber;
  
  // Legacy light mode (mapped to new palette)
  static const Color lightBackground = parchmentLight;
  static const Color lightSurface = parchmentCardLight;
  static const Color lightCard = parchmentCardLight;
  static const Color lightDivider = Color(0xFFE7E5E4);
  static const Color lightTextPrimary = textDark;
  static const Color lightTextSecondary = textMedium;
  static const Color lightTextTertiary = textLight;
  
  // Legacy dark mode
  static const Color darkTextPrimary = textLightPrimary;
  static const Color darkTextSecondary = textLightSecondary;
  static const Color darkTextTertiary = textLightTertiary;
  
  static const Color darkBackground = obsidianDark;
  static const Color darkSurface = obsidianSurface;
  static const Color darkCard = obsidianCard;
  static const Color darkDivider = Color(0xFF3D3835);
  
  // ===== EPIC FORGE SEMANTIC COLORS =====
  
  // XP & Achievement (gold tones)
  static const Color xpGold = goldPrimary;
  static const Color xpGoldLight = goldLight;
  static const Color xpGoldDark = goldDark;
  static const Color xpGoldGlow = Color(0x40FFB800);         // 25% opacity for glows
  
  // Health & Danger (ember tones)
  static const Color healthRed = fireEmber;
  static const Color healthRedSoft = Color(0xFFFEE2E2);
  static const Color dangerRed = fireEmber;
  
  // Mana & Magic (purple tones)
  static const Color manaBlue = royalPurple;
  static const Color manaBlueSoft = Color(0xFFEDE9FE);
  
  // Level & Achievement (purple-gold)
  static const Color levelPurple = royalPurple;
  static const Color levelPurpleSoft = Color(0xFFEDE9FE);
  static const Color levelGold = goldPrimary;
  
  // Streaks & Fire (ember-orange gradient)
  static const Color streakFire = fireEmber;
  static const Color streakAmber = fireAmber;
  static const Color streakFireSoft = Color(0xFFFEF0E7);
  static const Color streakGold = fireGold;
  
  // Success & Growth (emerald)
  static const Color success = emerald;
  static const Color successLight = emeraldLight;
  static const Color successDark = emeraldDark;
  static const Color successSoft = Color(0xFFD1FAE5);
  
  // Warning & Caution
  static const Color warning = fireAmber;
  static const Color warningSoft = Color(0xFFFEF3C7);
  
  // Error
  static const Color error = fireEmber;
  static const Color errorSoft = Color(0xFFFEE2E2);
  
  // ===== EPIC FORGE GRADIENTS =====
  
  // Primary gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [goldPrimary, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldLight, goldPrimary, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient fireGradient = LinearGradient(
    colors: [fireGold, fireAmber, fireEmber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [purpleLight, royalPurple, purpleDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [emeraldLight, emerald, emeraldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Epic specialty gradients
  static const LinearGradient treasureGradient = LinearGradient(
    colors: [goldLight, goldPrimary, goldDark, goldMuted],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient mysticalGradient = LinearGradient(
    colors: [purpleLight, royalPurple, purpleDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient forgeGradient = LinearGradient(
    colors: [fireGold, fireAmber, obsidianDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient legendaryGradient = LinearGradient(
    colors: [goldPrimary, royalPurple, fireEmber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient streakGradient = LinearGradient(
    colors: [fireGold, fireAmber, fireEmber],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient levelBadgeGradient = LinearGradient(
    colors: [goldLight, goldPrimary, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Card gradients (subtle depth)
  static const LinearGradient cardGradientLight = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFFBF5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient cardGradientDark = LinearGradient(
    colors: [obsidianCard, obsidianElevated],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // ===== CONTEXT-AWARE GETTERS =====
  
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  
  static Color forPrimary(BuildContext context) =>
      isDark(context) ? goldLight : goldPrimary;
  
  static Color forCard(BuildContext context) =>
      isDark(context) ? obsidianCard : parchmentCardLight;
  
  static Color forSurface(BuildContext context) =>
      isDark(context) ? obsidianSurface : parchmentLight;
  
  static Color forBackground(BuildContext context) =>
      isDark(context) ? obsidianDark : parchmentLight;
  
  static Color forTextPrimary(BuildContext context) =>
      isDark(context) ? textLightPrimary : textDark;
  
  static Color forTextSecondary(BuildContext context) =>
      isDark(context) ? textLightSecondary : textMedium;
  
  static Color forDivider(BuildContext context) =>
      isDark(context) ? obsidianElevated : const Color(0xFFE7E5E4);
  
  static Color forGold(BuildContext context) =>
      isDark(context) ? goldLight : goldPrimary;
  
  // ===== SEMANTIC HELPERS (RPG Theme) =====
  
  /// Switch active states
  static Color forSwitchActive(BuildContext context) => success;
  
  /// Completion checkmarks and buttons
  static Color forCompletion(BuildContext context) => emerald;
  
  /// Progress indicators (XP bars, etc.)
  static Color forProgress(BuildContext context) => forGold(context);
  
  /// Streak indicators
  static Color forStreak(BuildContext context) => streakAmber;
  
  /// Level badges
  static Color forLevel(BuildContext context) => goldPrimary;
  
  /// Boss/danger indicators  
  static Color forDanger(BuildContext context) => healthRed;
  
  /// Subtle backgrounds (completed items, etc.)
  static Color forSubtleBackground(BuildContext context) =>
      isDark(context) ? emerald.withValues(alpha: 0.15) : emerald.withValues(alpha: 0.1);
  
  /// Card borders in light mode
  static Color forCardBorder(BuildContext context) =>
      isDark(context) ? goldLight.withValues(alpha: 0.3) : goldPrimary.withValues(alpha: 0.2);
  
  /// Icon containers (small colored backgrounds for icons)
  static Color forIconContainer(BuildContext context, Color baseColor) =>
      isDark(context) ? baseColor.withValues(alpha: 0.25) : baseColor.withValues(alpha: 0.15);
  
  /// XP bar glow effect
  static Color forXpGlow(BuildContext context) =>
      isDark(context) ? goldPrimary.withValues(alpha: 0.4) : goldPrimary.withValues(alpha: 0.2);
  
  /// Shadow color for elevated elements
  static Color forShadow(BuildContext context) =>
      isDark(context) ? const Color(0xFF000000) : const Color(0x1A1C1917);
  
  /// Navigation bar background
  static Color forNavBar(BuildContext context) =>
      isDark(context) ? obsidianCard : parchmentCardLight;
  
  /// FAB gradient (always gold-ish)
  static Color forFab(BuildContext context) => goldPrimary;
  
  // ===== BACKWARD-COMPATIBILITY ALIASES =====
  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color cardBackground = lightCard;
  static const Color divider = lightDivider;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color textTertiary = lightTextTertiary;
  static const Color primary = goldPrimary;
  static const Color gold = xpGold;
  static const Color cardColor = lightCard;
  static const Color surfaceColor = lightSurface;
  
  // Backward compat for old theme names
  static const Color parchmentDark = obsidianDark;
  static const Color parchmentCardDark = obsidianCard;
  static const Color textWarmDark = textDark;
  static const Color textWarmSecondaryDark = textMedium;
  static const Color textWarmTertiaryDark = textLight;
  static const Color textWarmLight = textLightPrimary;
  static const Color textWarmSecondaryLight = textLightSecondary;
  static const Color textWarmTertiaryLight = textLightTertiary;
}