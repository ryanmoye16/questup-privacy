import 'package:flutter/material.dart';

class AppColors {
  // ===== EPIC THEME (NEW) =====
  
  // Primary - Warm Gold (treasure, achievement)
  static const Color goldPrimary = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFE066);
  static const Color goldDark = Color(0xFFD4A400);
  
  // Secondary - Deep Royal Purple (mystical, premium)
  static const Color royalPurple = Color(0xFF6B46C1);
  static const Color purpleLight = Color(0xFF9F7AEA);
  static const Color purpleDeep = Color(0xFF553C9A);
  
  // Accent - Emerald Green (nature, growth, success)
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldLight = Color(0xFF34D399);
  static const Color emeraldDark = Color(0xFF059669);
  
  // Accent 2 - Warm Amber (fire, streaks)
  static const Color fireAmber = Color(0xFFEF8354);
  static const Color fireRed = Color(0xFFDC2626);
  
  // New Background Colors - Parchment/Tan tones
  static const Color parchmentLight = Color(0xFFFAF6F0);
  static const Color parchmentDark = Color(0xFF1C1917);
  static const Color parchmentCardLight = Color(0xFFFFFFFF);
  static const Color parchmentCardDark = Color(0xFF292524);
  
  // Text Colors - Warm tones
  static const Color textWarmDark = Color(0xFF1C1917);
  static const Color textWarmSecondaryDark = Color(0xFF57534E);
  static const Color textWarmTertiaryDark = Color(0xFF78716C);
  static const Color textWarmLight = Color(0xFFF5F5F4);
  static const Color textWarmSecondaryLight = Color(0xFFE7E5E4);
  static const Color textWarmTertiaryLight = Color(0xFFA8A29E);

  // ===== LEGACY COLORS (mapped to epic theme for compatibility) =====
  // Old primary - mapped to new epic theme equivalents
  static const Color limeGreen = emerald;        // Was (0xFFB8FF00) → mapped to emerald for success
  static const Color limeGreenDark = emeraldLight;
  static const Color cyan = royalPurple;         // Was (0xFF22D3EE) → mapped to purple
  static const Color coral = fireAmber;         // Was (0xFFFF6B6B) → mapped to warm amber

  // Legacy light mode
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE5E7EB);
  static const Color lightTextPrimary = Color(0xFF1F2937);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightTextTertiary = Color(0xFF9CA3AF);

  // Dark mode text - brighter for better contrast
  static const Color darkTextPrimary = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFFE5E5E5);
  static const Color darkTextTertiary = Color(0xFFB8B8B8);

  // Dark mode backgrounds (kept for backward compat)
  static const Color darkBackground = parchmentDark;
  static const Color darkSurface = parchmentDark;
  static const Color darkCard = parchmentCardDark;
  static const Color darkDivider = Color(0xFF44403C);

  // ===== SEMANTIC COLORS (updated with new palette) =====
  static const Color xpGold = goldPrimary;           // XP/Gold achievement
  static const Color xpGoldSoft = Color(0xFFFEF3C7);
  static const Color healthRed = fireRed;             // Health/life
  static const Color healthRedSoft = Color(0xFFFEE2E2);
  static const Color manaBlue = royalPurple;          // Mana/magic
  static const Color manaBlueSoft = Color(0xFFEDE9FE);
  static const Color levelPurple = royalPurple;       // Level badges
  static const Color levelPurpleSoft = Color(0xFFEDE9FE);
  static const Color streakFire = fireAmber;          // Streaks
  static const Color streakFireSoft = Color(0xFFFFE4D6);
  static const Color success = emerald;               // Completion
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = fireRed;
  static const Color errorSoft = Color(0xFFFEE2E2);

  // Alias for clarity - dangerRed is same as fireRed for destructive actions
  static const Color dangerRed = fireRed;

  // ===== BACKWARD-COMPAT =====
  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color cardBackground = lightCard;
  static const Color divider = lightDivider;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color textTertiary = lightTextTertiary;
  static const Color primary = goldPrimary;  // Changed from limeGreen
  static const Color gold = xpGold;
  static const Color cardColor = lightCard;
  static const Color surfaceColor = lightSurface;

  // ===== EPIC GRADIENTS =====
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [goldPrimary, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldPrimary, goldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient fireGradient = LinearGradient(
    colors: [fireAmber, fireRed],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [royalPurple, purpleDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [emerald, emeraldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // NEW: Epic adventure gradients
  static const LinearGradient treasureGradient = LinearGradient(
    colors: [goldPrimary, goldDark, Color(0xFFB8860B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient mysticalGradient = LinearGradient(
    colors: [royalPurple, Color(0xFF4C1D95)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient forestGradient = LinearGradient(
    colors: [emerald, emeraldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===== CONTEXT-AWARE GETTERS (updated) =====
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color forPrimary(BuildContext context) =>
      isDark(context) ? goldLight : goldPrimary;

  static Color forCard(BuildContext context) =>
      isDark(context) ? parchmentCardDark : parchmentCardLight;

  static Color forSurface(BuildContext context) =>
      isDark(context) ? parchmentDark : parchmentLight;

  static Color forBackground(BuildContext context) =>
      isDark(context) ? parchmentDark : parchmentLight;

  static Color forTextPrimary(BuildContext context) =>
      isDark(context) ? textWarmLight : textWarmDark;

  static Color forTextSecondary(BuildContext context) =>
      isDark(context) ? textWarmSecondaryLight : textWarmSecondaryDark;

  static Color forDivider(BuildContext context) =>
      isDark(context) ? const Color(0xFF44403C) : const Color(0xFFE7E5E4);

  static Color forGold(BuildContext context) =>
      isDark(context) ? goldLight : goldPrimary;

  // ===== ADDITIONAL SEMANTIC HELPERS (RPG Theme) =====

  /// For switch active states - emerald for success actions
  static Color forSwitchActive(BuildContext context) => success;

  /// For completion checkmarks and buttons
  static Color forCompletion(BuildContext context) => emerald;

  /// For progress indicators (XP bars, etc.)
  static Color forProgress(BuildContext context) => forGold(context);

  /// For streak indicators
  static Color forStreak(BuildContext context) => streakFire;

  /// For level badges
  static Color forLevel(BuildContext context) => levelPurple;

  /// For boss/danger indicators
  static Color forDanger(BuildContext context) => healthRed;

  /// For subtle backgrounds (completed items, etc.)
  static Color forSubtleBackground(BuildContext context) =>
      isDark(context) ? emerald.withValues(alpha: 0.1) : emerald.withValues(alpha: 0.08);

  /// For card borders in light mode
  static Color forCardBorder(BuildContext context) =>
      isDark(context) ? goldLight.withValues(alpha: 0.2) : goldPrimary.withValues(alpha: 0.15);

  /// For icon containers (small colored backgrounds for icons)
  static Color forIconContainer(BuildContext context, Color baseColor) =>
      isDark(context) ? baseColor.withValues(alpha: 0.2) : baseColor.withValues(alpha: 0.1);
}