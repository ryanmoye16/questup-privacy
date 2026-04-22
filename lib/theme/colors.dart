import 'package:flutter/material.dart';

class AppColors {
  // ===== BRAND =====
  static const Color limeGreen = Color(0xFFB8FF00);
  static const Color limeGreenDark = Color(0xFFD4FF66);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color coral = Color(0xFFFF6B6B);

  // ===== LIGHT MODE =====
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE5E7EB);
  static const Color lightTextPrimary = Color(0xFF1F2937);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightTextTertiary = Color(0xFF9CA3AF);

  // ===== DARK MODE =====
  static const Color darkBackground = Color(0xFF0F1117);
  static const Color darkSurface = Color(0xFF161B28);
  static const Color darkCard = Color(0xFF1E2337);
  static const Color darkDivider = Color(0xFF2D3348);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFFD1D5DB);
  static const Color darkTextTertiary = Color(0xFF9CA3AF);

  // ===== SEMANTIC (no context needed) =====
  static const Color xpGold = Color(0xFFFBBF24);
  static const Color healthRed = Color(0xFFEF4444);
  static const Color healthRedSoft = Color(0xFFFECACA);
  static const Color manaBlue = Color(0xFF3B82F6);
  static const Color manaBlueSoft = Color(0xFFDBEAFE);
  static const Color levelPurple = Color(0xFF8B5CF6);
  static const Color levelPurpleSoft = Color(0xFFEDE9FE);
  static const Color streakFire = Color(0xFFFF6B35);
  static const Color streakFireSoft = Color(0xFFFFE4D6);
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFFEE2E2);

  // ===== BACKWARD-COMPAT (light-mode defaults, const so work in const contexts) =====
  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color cardBackground = lightCard;
  static const Color divider = lightDivider;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color textTertiary = lightTextTertiary;
  static const Color primary = limeGreen;
  static const Color gold = xpGold;
  static const Color cardColor = lightCard;
  static const Color surfaceColor = lightSurface;

  // ===== GRADIENTS =====
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [limeGreen, Color(0xFF8FD400)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient fireGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [darkSurface, darkCard],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ===== CONTEXT-AWARE GETTERS (non-const, requires BuildContext) =====
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Adapts primary brand color to the current theme (dark vs light)
  static Color forPrimary(BuildContext context) =>
      isDark(context) ? limeGreenDark : limeGreen;

  /// Adapts card background to the current theme
  static Color forCard(BuildContext context) =>
      isDark(context) ? darkCard : lightCard;

  /// Adapts surface color to the current theme
  static Color forSurface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  /// Adapts background to the current theme
  static Color forBackground(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  /// Adapts primary text to the current theme
  static Color forTextPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  /// Adapts secondary text to the current theme
  static Color forTextSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  /// Adapts divider color to the current theme
  static Color forDivider(BuildContext context) =>
      isDark(context) ? darkDivider : lightDivider;

  /// Adapts gold/XP color to the current theme
  static Color forGold(BuildContext context) =>
      isDark(context) ? const Color(0xFFFCD34D) : xpGold;
}