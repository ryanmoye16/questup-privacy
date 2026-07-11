import 'package:flutter/material.dart';
import '../../models/pets.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';

/// A card showing available pet eggs for purchase from the shop.
class EggShopCard extends StatelessWidget {
  final bool isDark;
  final UserProvider userProvider;

  const EggShopCard({
    super.key,
    required this.isDark,
    required this.userProvider,
  });

  @override
  Widget build(BuildContext context) {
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
                return _EggCard(
                  egg: egg,
                  isDark: isDark,
                  userProvider: userProvider,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EggCard extends StatelessWidget {
  final PetEgg egg;
  final bool isDark;
  final UserProvider userProvider;

  const _EggCard({
    required this.egg,
    required this.isDark,
    required this.userProvider,
  });

  @override
  Widget build(BuildContext context) {
    final gold = userProvider.user.gold;
    final canAfford = gold >= egg.buyPrice;
    final rarityColor = egg.rarity.color;

    return GestureDetector(
      onTap: canAfford
          ? () => _showEggPurchaseDialog(egg, isDark, userProvider, context)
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
    final timeText = Duration(seconds: egg.rarity.hatchTimeSeconds);
    final minutes = timeText.inMinutes;
    final seconds = timeText.inSeconds % 60;
    final hatchText = minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s';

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
              style: TextStyle(color: egg.rarity.color, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Hatch time: $hatchText',
              style: TextStyle(color: isDark ? Colors.white70 : AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            const Text(
              '💰 ',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.goldPrimary),
            ),
            Text(
              '${egg.buyPrice}',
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
}
