import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../theme/colors.dart';

/// A grid of owned inventory items with filter chips for slot/type.
class InventoryItemGrid extends StatelessWidget {
  final List<Item> owned;
  final Map<String, bool> equippedIds;
  final bool isDark;
  final EquipmentSlot? selectedSlot;
  final bool showConsumables;
  final void Function(EquipmentSlot? slot) onSlotSelected;
  final void Function(bool show) onConsumablesToggled;
  final void Function(Item item, bool isEquipped) onItemTap;

  const InventoryItemGrid({
    super.key,
    required this.owned,
    required this.equippedIds,
    required this.isDark,
    required this.selectedSlot,
    required this.showConsumables,
    required this.onSlotSelected,
    required this.onConsumablesToggled,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final equipmentSlots = [null, EquipmentSlot.weapon, EquipmentSlot.armor, EquipmentSlot.head, EquipmentSlot.shield, EquipmentSlot.background];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ...equipmentSlots.map((slot) {
                final isSelected = selectedSlot == slot;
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
                      onSlotSelected(selected ? slot : null);
                      onConsumablesToggled(false);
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
              }),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: showConsumables,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('🧪', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 4),
                      Text('Items'),
                    ],
                  ),
                  onSelected: (selected) {
                    onConsumablesToggled(selected);
                    if (selected) onSlotSelected(null);
                  },
                  backgroundColor: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
                  selectedColor: AppColors.goldPrimary.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.goldPrimary,
                  labelStyle: TextStyle(
                    color: showConsumables
                        ? AppColors.goldPrimary
                        : (isDark ? Colors.white70 : AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.9,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: owned.length,
            itemBuilder: (context, index) {
              final item = owned[index];
              final isEquipped = equippedIds[item.id] ?? false;

              // Filter by slot
              if (showConsumables) {
                if (item.type != ItemType.consumable) return const SizedBox();
              } else if (selectedSlot != null) {
                if (item.slot != selectedSlot) return const SizedBox();
              } else {
                // "All" — exclude consumables (they have their own tab)
                if (item.type == ItemType.consumable) return const SizedBox();
              }

              return _buildOwnedItem(item, isEquipped, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOwnedItem(Item item, bool isEquipped, bool isDark) {
    final rarityColor = item.rarity.color;

    return GestureDetector(
      onTap: () => onItemTap(item, isEquipped),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isEquipped
                ? AppColors.limeGreen.withValues(alpha: 0.6)
                : rarityColor.withValues(alpha: 0.4),
            width: isEquipped ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Text(item.icon, style: const TextStyle(fontSize: 24)),
                if (isEquipped)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.limeGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, size: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 9,
                color: isDark ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
