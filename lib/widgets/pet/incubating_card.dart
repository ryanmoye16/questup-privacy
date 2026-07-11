import 'package:flutter/material.dart';
import '../../models/pets.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';

/// A card showing the currently incubating egg with hatch countdown or
/// a hatch button when ready.
class IncubatingCard extends StatelessWidget {
  final Pet incubating;
  final bool isDark;
  final UserProvider userProvider;

  const IncubatingCard({
    super.key,
    required this.incubating,
    required this.isDark,
    required this.userProvider,
  });

  static String _formatDuration(Duration duration) {
    if (duration.isNegative) return 'Ready!';
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final canHatch = incubating.canHatch;
    final timeRemaining = incubating.hatchTime != null
        ? incubating.hatchTime!.difference(DateTime.now())
        : Duration.zero;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.15),
            Colors.blue.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text('🥚', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Incubating Egg',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            canHatch
                ? 'Your egg is ready to hatch!'
                : 'Time remaining: ${_formatDuration(timeRemaining)}',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          if (canHatch)
            ElevatedButton(
              onPressed: () => userProvider.hatchPet(incubating.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('🥚 Hatch Egg!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    _formatDuration(timeRemaining),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
