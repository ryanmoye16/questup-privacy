import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';
import '../../widgets/common/empty_state.dart';
import '../../screens/shop_screen.dart';

/// A section showing currently equipped items in a horizontal scrollable row.
class EquippedItemsSection extends StatelessWidget {
  final List<Item> equipped;
  final bool isDark;
  final UserProvider userProvider;
  final void Function(Item item) onItemTap;

  const EquippedItemsSection({
    super.key,
    required this.equipped,
    required this.isDark,
    required this.userProvider,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Currently Equipped',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          if (equipped.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: EmptyState(
                emoji: '🛡️',
                title: 'No items equipped',
                subtitle: 'Visit the shop to buy equipment and boost your stats!',
                actionLabel: 'Open Shop',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShopScreen()),
                ),
              ),
            )
          else
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: equipped.length,
                itemBuilder: (context, index) {
                  final item = equipped[index];
                  return _buildEquippedItem(item, isDark);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEquippedItem(Item item, bool isDark) {
    final rarityColor = item.rarity.color;

    return GestureDetector(
      onTap: () => onItemTap(item),
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: rarityColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              item.slot?.displayName ?? '',
              style: TextStyle(
                fontSize: 9,
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
