import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  // Primary brand color - lime green for growth (Don's original)
  static const Color limeGreen = Color(0xFFAAFF00);
  static const Color cyan = Color(0xFF00D4FF);
  
  // Background colors - Light mode
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color cardBackgroundLight = Color(0xFFFFFFFF);
  
  // Background colors - Dark mode
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color cardBackgroundDark = Color(0xFF1E293B);
  
  // Text colors - Light mode
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  
  // Text colors - Dark mode
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  
  // Current theme colors (can be overridden)
  static Color background = backgroundLight;
  static Color cardBackground = cardBackgroundLight;
  static Color textPrimary = textPrimaryLight;
  static Color textSecondary = textSecondaryLight;
  
  // Accent colors (same in both modes)
  static const Color xpGold = Color(0xFFF59E0B);
  static const Color coral = Color(0xFFF87171);
  static const Color healthRed = Color(0xFFEF4444);
  static const Color manaBlue = Color(0xFF3B82F6);
  static const Color levelPurple = Color(0xFF8B5CF6);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [limeGreen, Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static void setDarkMode(bool isDark) {
    background = isDark ? backgroundDark : backgroundLight;
    cardBackground = isDark ? cardBackgroundDark : cardBackgroundLight;
    textPrimary = isDark ? textPrimaryDark : textPrimaryLight;
    textSecondary = isDark ? textSecondaryDark : textSecondaryLight;
  }
}
