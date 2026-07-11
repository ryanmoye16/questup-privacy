import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// The final "You're all set!" page before starting the app.
class ReadyPage extends StatelessWidget {
  const ReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxHeight < 600;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: isSmallScreen ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: isSmallScreen ? 48 : 64,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 24 : 48),
                Text(
                  "You're all set!",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.forTextPrimary(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Create your first quest and start your journey. '
                  "Don't worry — we'll help you build great habits step by step.",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.forTextSecondary(context),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isSmallScreen ? 16 : 32),
                if (!isSmallScreen) const SizedBox(height: 16),
                _buildFeatureRow(Icons.workspace_premium_rounded, 'Earn XP & level up', isDark),
                _buildFeatureRow(Icons.local_fire_department_rounded, 'Build daily streaks', isDark),
                _buildFeatureRow(Icons.emoji_events_rounded, 'Unlock achievements', isDark),
                _buildFeatureRow(Icons.favorite_rounded, 'Boost your health', isDark),
                _buildFeatureRow(Icons.shield_rounded, 'Track accountability', isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureRow(IconData icon, String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFD4A400)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textWarmLight : AppColors.textWarmDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
