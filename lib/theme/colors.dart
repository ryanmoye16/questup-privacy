import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color limeGreen = Color(0xFFAAFF00);
  static const Color cyan = Color(0xFF00D4FF);
  static const Color coral = Color(0xFFFF6B6B);
  
  // Backgrounds
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Colors.white;
  static const Color surfaceDark = Color(0xFF1A1A2E);
  
  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Colors.white;
  
  // Gamification
  static const Color xpGold = Color(0xFFFFD700);
  static const Color streakFire = Color(0xFFFF6B35);
  static const Color levelPurple = Color(0xFF8B5CF6);
  static const Color healthRed = Color(0xFFEF4444);
  static const Color manaBlue = Color(0xFF3B82F6);
  
  // Rewards
  static const Color common = Color(0xFF9CA3AF);
  static const Color uncommon = Color(0xFF22C55E);
  static const Color rare = Color(0xFF3B82F6);
  static const Color epic = Color(0xFF8B5CF6);
  static const Color legendary = Color(0xFFF59E0B);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [limeGreen, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient xpGradient = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
