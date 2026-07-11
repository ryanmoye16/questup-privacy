import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';
import 'item_details_sheet.dart';

/// A tab showing purchasable equipment items with slot filtering.
class ShopEquipmentTab extends StatefulWidget {
  const ShopEquipmentTab({super.key});

  @override
  State<ShopEquipmentTab> createState() => _ShopEquipmentTabState();
}

class _ShopEquipmentTabState extends State<ShopEquipmentTab> {
  EquipmentSlot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        _buildSlotFilter(isDark),
        Expanded(
          child: Consumer<UserProvider>(
            builder: (context, userProvider, _) {
              final ownedIds = userProvider.user.inventory.ownedItemIds;
              final equippedIds = userProvider.user.inventory.equippedItems;

              List<Item> items = ItemLibrary.allItems
                  .where((item) => item.type == ItemType.equipment && item.buyPrice > 0)
                  .toList();

              if (_selectedSlot != null) {
                items = items.where((item) => item.slot == _selectedSlot).toList();
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isOwned = ownedIds.contains(item.id);
                  final isEquipped = equippedIds[item.id] ?? false;

                  return _buildItemCard(item, isOwned, isEquipped, isDark, userProvider);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSlotFilter(bool isDark) {
    final slots = [null, EquipmentSlot.weapon, EquipmentSlot.armor, EquipmentSlot.head, EquipmentSlot.shield];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: slots.map((slot) {
          final isSelected = _selectedSlot == slot;
          final label = slot?.displayName ?? 'All';
          final icon = slot?.icon ?? '📦';

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(icon, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(label),
                ],
              ),
              onSelected: (selected) {
                if (mounted) setState(() {
                  _selectedSlot = selected ? slot : null;
                });
              },
              backgroundColor: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
              selectedColor: AppColors.goldPrimary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.goldPrimary,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.goldPrimary
                    : (isDark ? Colors.white70 : AppColors.textSecondary),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildItemCard(Item item, bool isOwned, bool isEquipped, bool isDark, UserProvider userProvider) {
    final rarityColor = item.rarity.color;

    return GestureDetector(
      onTap: () => showItemDetailsBottomSheet(
        context,
        item: item,
        isOwned: isOwned,
        isEquipped: isEquipped,
        isDark: isDark,
        userProvider: userProvider,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: rarityColor.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: rarityColor.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: rarityColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Center(
                  child: Text(
                    item.icon,
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.rarity.displayName,
                      style: TextStyle(
                        color: rarityColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (isOwned)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isEquipped
                              ? AppColors.limeGreen.withValues(alpha: 0.2)
                              : Colors.grey.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isEquipped ? '✓ Equipped' : 'Owned',
                          style: TextStyle(
                            fontSize: 10,
                            color: isEquipped ? AppColors.limeGreen : Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          const Text('💰', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 2),
                          Text(
                            '${item.buyPrice}',
                            style: const TextStyle(
                              color: AppColors.goldPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
