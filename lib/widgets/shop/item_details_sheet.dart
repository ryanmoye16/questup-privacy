import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../services/snackbar_service.dart';
import '../../theme/colors.dart';
import 'shop_helpers.dart';

/// Shows a modal bottom sheet with detailed information about an equipment item.
/// Includes buy/equip/unequip actions, level requirement checks, and stat display.
void showItemDetailsBottomSheet(
  BuildContext context, {
  required Item item,
  required bool isOwned,
  required bool isEquipped,
  required bool isDark,
  required UserProvider userProvider,
}) {
  final rarityColor = item.rarity.color;
  final userLevel = userProvider.user.level;
  final meetsLevelRequirement = item.levelRequired <= userLevel;
  final canAfford = item.buyPrice <= userProvider.user.gold;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rarityColor.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Level requirement warning - show prominently if not met
          if (!meetsLevelRequirement)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.healthRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.healthRed.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lock, color: AppColors.healthRed, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Level Required',
                          style: TextStyle(
                            color: AppColors.healthRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'You are level $userLevel. Reach level ${item.levelRequired} to unlock this item.',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: rarityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: Text(item.icon, style: const TextStyle(fontSize: 36))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: rarityColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.rarity.displayName,
                        style: TextStyle(
                          color: rarityColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (item.slot != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${item.slot!.icon} ${item.slot!.displayName}',
                        style: TextStyle(
                          color: isDark ? Colors.white60 : AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (item.description.isNotEmpty) ...[
            Text(
              item.description,
              style: TextStyle(
                color: isDark ? Colors.white70 : AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (item.stats != ItemStats.zero) ...[
            StatsRow(stats: item.stats, isDark: isDark),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              InfoChip(
                text: meetsLevelRequirement
                    ? '📊 Lvl ${item.levelRequired}'
                    : '🔒 Lvl ${item.levelRequired}',
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              InfoChip(text: '💰 ${item.sellPrice} sell', isDark: isDark),
            ],
          ),
          const SizedBox(height: 20),
          if (isOwned)
            ElevatedButton(
              onPressed: () {
                userProvider.toggleEquipItem(item.id);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isEquipped ? Colors.grey : AppColors.limeGreen,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                isEquipped ? 'Unequip' : 'Equip',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            )
          else
            Column(
              children: [
                ElevatedButton(
                  onPressed: (meetsLevelRequirement && canAfford)
                      ? () async {
                          final success = await userProvider.buyItem(item);
                          if (success) {
                            if (ctx.mounted) Navigator.pop(ctx);
                          } else {
                            if (ctx.mounted) {
                              SnackBars.error(
                                ctx,
                                item.levelRequired > userLevel
                                    ? 'Reach level ${item.levelRequired} to buy this item'
                                    : 'Not enough gold',
                              );
                            }
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: meetsLevelRequirement ? AppColors.goldPrimary : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(meetsLevelRequirement ? '💰' : '🔒', style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        meetsLevelRequirement ? 'Buy for ${item.buyPrice}' : 'Level ${item.levelRequired} Required',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                if (!meetsLevelRequirement)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Current level: $userLevel / Required: ${item.levelRequired}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (!canAfford && meetsLevelRequirement)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'You need ${item.buyPrice - userProvider.user.gold} more gold',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
