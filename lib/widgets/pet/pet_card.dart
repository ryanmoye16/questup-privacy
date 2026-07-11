import 'package:flutter/material.dart';
import '../../models/pets.dart';
import '../../theme/colors.dart';
import 'pet_stat_bar.dart';

/// A card showing a hatched pet with stats (happiness, hunger) and
/// feed/play action buttons.
class PetCard extends StatelessWidget {
  final Pet pet;
  final bool isDark;
  final VoidCallback? onFeed;
  final VoidCallback? onPlay;

  const PetCard({
    super.key,
    required this.pet,
    required this.isDark,
    this.onFeed,
    this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final rarityColor = pet.rarity.color;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            rarityColor.withValues(alpha: 0.15),
            rarityColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rarityColor.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: rarityColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(pet.icon, style: const TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          pet.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(pet.statusEmoji, style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: rarityColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        pet.rarity.displayName,
                        style: TextStyle(
                          color: rarityColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pet.type.icon} ${pet.type.displayName}',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PetStatBar(
                  label: '❤️ Happiness',
                  value: pet.happiness,
                  max: 100,
                  color: AppColors.healthRed,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PetStatBar(
                  label: '🍖 Hunger',
                  value: pet.hunger,
                  max: 100,
                  color: AppColors.fireAmber,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onFeed,
                  icon: const Text('🍖', style: TextStyle(fontSize: 18)),
                  label: const Text('Feed'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.fireAmber,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onPlay,
                  icon: const Text('🎾', style: TextStyle(fontSize: 18)),
                  label: const Text('Play'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
