import 'package:flutter/material.dart';

class AppColors {
  // Primary brand color - lime green for growth (Don's original)
  static const Color limeGreen = Color(0xFFAAFF00);
  static const Color cyan = Color(0xFF00D4FF);
  static const Color coral = Color(0xFFFF6B6B);
  
  // Backgrounds
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFE0E0E0); // Medium gray - visible in light AND dark mode
  static const Color surfaceDark = Color(0xFF1A1A2E);
  
  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF9CA3AF);
  
  // Accent colors
  static const Color xpGold = Color(0xFFFFD700);
  static const Color healthRed = Color(0xFFEF4444);
  static const Color manaBlue = Color(0xFF3B82F6);
  static const Color levelPurple = Color(0xFF8B5CF6);
  static const Color streakFire = Color(0xFFFF6B35);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [limeGreen, Color(0xFF7CFB00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkBackgroundGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF2D2D44)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
