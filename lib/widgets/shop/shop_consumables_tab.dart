import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';
import 'consumable_details_sheet.dart';

/// A tab showing purchasable consumable items.
class ShopConsumablesTab extends StatelessWidget {
  const ShopConsumablesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final ownedIds = userProvider.user.inventory.ownedItemIds;
        final consumables = ItemLibrary.consumables;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: consumables.length,
          itemBuilder: (ctx, index) {
            final item = consumables[index];
            final isOwned = ownedIds.contains(item.id);

            return _buildConsumableCard(ctx, item, isOwned, isDark, userProvider);
          },
        );
      },
    );
  }

  Widget _buildConsumableCard(BuildContext ctx, Item item, bool isOwned, bool isDark, UserProvider userProvider) {
    return GestureDetector(
      onTap: () => showConsumableDetailsBottomSheet(
        ctx,
        item: item,
        isOwned: isOwned,
        isDark: isDark,
        userProvider: userProvider,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: item.rarity.color.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            if (isOwned)
              Text(
                'Owned',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.limeGreen,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💰', style: TextStyle(fontSize: 12)),
                  Text(
                    ' ${item.buyPrice}',
                    style: const TextStyle(
                      color: AppColors.goldPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
