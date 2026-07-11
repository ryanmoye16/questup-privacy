import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../widgets/inventory/inventory_stats_summary.dart';
import '../widgets/inventory/equipped_items_section.dart';
import '../widgets/inventory/inventory_item_grid.dart';
import '../widgets/inventory/item_details_sheet.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  EquipmentSlot? _selectedSlot;
  bool _showConsumables = false;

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
            const Text('🎒', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Inventory',
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final ownedIds = userProvider.user.inventory.ownedItemIds;
          final equippedIds = userProvider.user.inventory.equippedItems;
          final totalStats = userProvider.totalEquipmentStats;

          final ownedItems = ownedIds
              .map((id) => ItemLibrary.getById(id))
              .where((item) => item != null)
              .cast<Item>()
              .toList();

          final equippedItems = equippedIds.entries
              .where((e) => e.value)
              .map((e) => ItemLibrary.getById(e.key))
              .where((item) => item != null)
              .cast<Item>()
              .toList();

          return Column(
            children: [
              InventoryStatsSummary(stats: totalStats, isDark: isDark),
              EquippedItemsSection(
                equipped: equippedItems,
                isDark: isDark,
                userProvider: userProvider,
                onItemTap: (item) => _showItemDetails(item, true, true, isDark, userProvider),
              ),
              Expanded(
                child: InventoryItemGrid(
                  owned: ownedItems,
                  equippedIds: equippedIds,
                  isDark: isDark,
                  selectedSlot: _selectedSlot,
                  showConsumables: _showConsumables,
                  onSlotSelected: (slot) => setState(() => _selectedSlot = slot),
                  onConsumablesToggled: (show) => setState(() => _showConsumables = show),
                  onItemTap: (item, isEquipped) =>
                      _showItemDetails(item, true, isEquipped, isDark, userProvider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showItemDetails(Item item, bool isOwned, bool isEquipped, bool isDark, UserProvider userProvider) {
    showInventoryItemDetails(
      context,
      item: item,
      isOwned: isOwned,
      isEquipped: isEquipped,
      isDark: isDark,
      userProvider: userProvider,
    );
  }
}
