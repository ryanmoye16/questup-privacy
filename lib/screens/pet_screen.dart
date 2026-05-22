import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pets.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

class PetScreen extends StatelessWidget {
  const PetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
        elevation: 0,
        title: Row(
          children: [
            const Text('🐾', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Pet Stable',
              style: TextStyle(
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final pets = userProvider.user.pets;
          final pet = pets.getHatchedPet();
          final incubating = pets.incubatingPet;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pet != null) ...[
                  _buildHatchedPetCard(pet, isDark, userProvider),
                ] else ...[
                  _buildNoPetCard(isDark),
                ],
                const SizedBox(height: 20),
                if (incubating != null) ...[
                  _buildIncubatingCard(incubating, isDark, userProvider),
                ] else ...[
                  _buildEggShopCard(isDark, userProvider),
                ],
                const SizedBox(height: 20),
                _buildPetStatsCard(pet, isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoPetCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.royalPurple.withValues(alpha: 0.15),
            AppColors.purpleDeep.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.royalPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text('🥚', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No Pet Yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Buy an egg from the shop to hatch your first companion!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHatchedPetCard(Pet pet, bool isDark, UserProvider userProvider) {
    final rarityColor = _getRarityColor(pet.rarity);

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
                child: _buildPetStatBar(
                  '❤️ Happiness',
                  pet.happiness,
                  100,
                  AppColors.healthRed,
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPetStatBar(
                  '🍖 Hunger',
                  pet.hunger,
                  100,
                  AppColors.fireAmber,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: pet.hunger < 100
                      ? () => userProvider.feedPet(pet.id)
                      : null,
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
                  onPressed: pet.happiness < 100
                      ? () => userProvider.playWithPet(pet.id)
                      : null,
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

  Widget _buildIncubatingCard(Pet incubating, bool isDark, UserProvider userProvider) {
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

  Widget _buildEggShopCard(bool isDark, UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🥚', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                'Pet Eggs',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: PetLibrary.eggs.length,
              itemBuilder: (context, index) {
                final egg = PetLibrary.eggs[index];
                return _buildEggCard(egg, isDark, userProvider, context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEggCard(PetEgg egg, bool isDark, UserProvider userProvider, BuildContext cardContext) {
    final gold = userProvider.user.gold;
    final canAfford = gold >= egg.buyPrice;
    final rarityColor = _getPetRarityColor(egg.rarity);

    return GestureDetector(
      onTap: canAfford
          ? () => _showEggPurchaseDialog(egg, isDark, userProvider, cardContext)
          : null,
      child: Container(
        width: 100,
        height: 110,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: rarityColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: rarityColor.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(egg.icon, style: const TextStyle(fontSize: 28)),
            Text(
              egg.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('💰', style: TextStyle(fontSize: 11, color: canAfford ? AppColors.goldPrimary : Colors.grey)),
                Flexible(
                  child: Text(
                    ' ${egg.buyPrice}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: canAfford ? AppColors.goldPrimary : Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEggPurchaseDialog(PetEgg egg, bool isDark, UserProvider userProvider, BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${egg.icon} ${egg.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Type: ${egg.type.icon} ${egg.type.displayName}',
              style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Rarity: ${egg.rarity.displayName}',
              style: TextStyle(color: _getPetRarityColor(egg.rarity), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Hatch time: ${_formatDuration(Duration(seconds: egg.rarity.hatchTimeSeconds))}',
              style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              '💰 ${egg.buyPrice}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.goldPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              userProvider.buyPetEgg(egg);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldPrimary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Buy'),
          ),
        ],
      ),
    );
  }

  Widget _buildPetStatBar(String label, int value, int max, Color color, bool isDark) {
    final percent = (value / max).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
            Text(
              '$value/$max',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percent,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPetStatsCard(Pet? pet, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pet Bonuses',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (pet == null)
            Text(
              'Hatch a pet to earn bonuses!',
              style: TextStyle(
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                fontSize: 14,
              ),
            )
          else ...[
            _buildBonusRow('🏥 Health Bonus', '+10 HP', AppColors.healthRed, isDark),
            _buildBonusRow('✨ XP Bonus', '+5% XP', AppColors.xpGold, isDark),
            _buildBonusRow('🔥 Streak Bonus', '+1 day', AppColors.fireAmber, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildBonusRow(String label, String value, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRarityColor(PetRarity rarity) {
    switch (rarity) {
      case PetRarity.common: return Colors.grey;
      case PetRarity.uncommon: return AppColors.emerald;
      case PetRarity.rare: return Colors.blue;
      case PetRarity.legendary: return Colors.purple;
      case PetRarity.mythic: return Colors.orange;
    }
  }

  Color _getPetRarityColor(PetRarity rarity) {
    return _getRarityColor(rarity);
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return 'Ready!';
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }
}