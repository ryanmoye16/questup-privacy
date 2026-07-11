import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';
import '../shop/shop_helpers.dart';

/// Shows a modal bottom sheet with detailed information about an inventory item.
/// Includes use/equip/unequip actions.
void showInventoryItemDetails(
  BuildContext context, {
  required Item item,
  required bool isOwned,
  required bool isEquipped,
  required bool isDark,
  required UserProvider userProvider,
}) {
  final rarityColor = item.rarity.color;
  final isConsumable = item.type == ItemType.consumable;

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
                        color: isDark ? Colors.white : AppColors.textPrimary,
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
                fontSize: 14,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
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
              InfoChip(text: '📊 Lvl ${item.levelRequired}', isDark: isDark),
              const SizedBox(width: 8),
              if (!isConsumable) InfoChip(text: '💰 ${item.sellPrice} sell', isDark: isDark),
            ],
          ),
          const SizedBox(height: 20),
          if (isConsumable)
            ElevatedButton(
              onPressed: () async {
                final error = await userProvider.useItem(item.id);
                if (ctx.mounted) Navigator.pop(ctx);
                if (error != null && ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(error),
                      backgroundColor: AppColors.healthRed,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text('Used ${item.name}!'),
                      backgroundColor: AppColors.limeGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.limeGreen,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                item.id == 'potion_health'
                    ? '❤️ Use (Restore 25 HP)'
                    : item.id == 'potion_mana'
                        ? '💙 Use (Restore Mana)'
                        : item.id == 'potion_xp'
                            ? '⭐ Use (+25 XP)'
                            : '🧪 Use',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            )
          else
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
                isEquipped ? '✓ Unequip' : '⚔️ Equip',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
        ],
      ),
    ),
  );
}
