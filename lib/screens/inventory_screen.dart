import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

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
              _buildStatsSummary(totalStats, isDark),
              _buildEquippedSection(equippedItems, isDark, userProvider),
              Expanded(
                child: _buildOwnedGrid(ownedItems, equippedIds, isDark, userProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsSummary(ItemStats stats, bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.limeGreen.withValues(alpha: 0.15),
            AppColors.emerald.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Equipment Bonuses',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('💪', 'STR', stats.strength, isDark),
              _buildStatItem('🧠', 'INT', stats.intelligence, isDark),
              _buildStatItem('🛡️', 'CON', stats.constitution, isDark),
              _buildStatItem('👁️', 'PER', stats.perception, isDark),
              _buildStatItem('⚡', 'SPD', stats.speed, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String label, int value, bool isDark) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value > 0 ? '+$value' : '$value',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: value >= 0 ? AppColors.limeGreen : AppColors.healthRed,
          ),
        ),
      ],
    );
  }

  Widget _buildEquippedSection(List<Item> equipped, bool isDark, UserProvider userProvider) {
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'No items equipped. Visit the shop to buy equipment!',
                style: TextStyle(
                  color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                  fontSize: 13,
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
                  return _buildEquippedItem(item, isDark, userProvider);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEquippedItem(Item item, bool isDark, UserProvider userProvider) {
    final rarityColor = _getRarityColor(item.rarity);

    return GestureDetector(
      onTap: () => _showItemDetails(item, true, true, isDark, userProvider),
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

  Widget _buildOwnedGrid(List<Item> owned, Map<String, bool> equipped, bool isDark, UserProvider userProvider) {
    // Separate equipment and consumables
    final equipmentSlots = [null, EquipmentSlot.weapon, EquipmentSlot.armor, EquipmentSlot.head, EquipmentSlot.shield, EquipmentSlot.background];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ...equipmentSlots.map((slot) {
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
                      setState(() {
                        _selectedSlot = selected ? slot : null;
                        _showConsumables = false;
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
              }),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _showConsumables,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('🧪', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 4),
                      Text('Items'),
                    ],
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _showConsumables = selected;
                      if (selected) _selectedSlot = null;
                    });
                  },
                  backgroundColor: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
                  selectedColor: AppColors.goldPrimary.withValues(alpha: 0.2),
                  checkmarkColor: AppColors.goldPrimary,
                  labelStyle: TextStyle(
                    color: _showConsumables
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
              final isEquipped = equipped[item.id] ?? false;

              // Filter by slot
              if (_showConsumables) {
                if (item.type != ItemType.consumable) return const SizedBox();
              } else if (_selectedSlot != null) {
                if (item.slot != _selectedSlot) return const SizedBox();
              } else {
                // "All" — exclude consumables (they have their own tab)
                if (item.type == ItemType.consumable) return const SizedBox();
              }

              return _buildOwnedItem(item, isEquipped, isDark, userProvider);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOwnedItem(Item item, bool isEquipped, bool isDark, UserProvider userProvider) {
    final rarityColor = _getRarityColor(item.rarity);

    return GestureDetector(
      onTap: () => _showItemDetails(item, true, isEquipped, isDark, userProvider),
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

  void _showItemDetails(Item item, bool isOwned, bool isEquipped, bool isDark, UserProvider userProvider) {
    final rarityColor = _getRarityColor(item.rarity);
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
              _buildStatsRow(item.stats, isDark),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                _buildInfoChip('📊 Lvl ${item.levelRequired}', isDark),
                const SizedBox(width: 8),
                if (!isConsumable) _buildInfoChip('💰 ${item.sellPrice} sell', isDark),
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

  Widget _buildStatsRow(ItemStats stats, bool isDark) {
    final statsList = <Widget>[];

    if (stats.strength != 0) statsList.add(_buildStatChip('💪', stats.strength));
    if (stats.intelligence != 0) statsList.add(_buildStatChip('🧠', stats.intelligence));
    if (stats.constitution != 0) statsList.add(_buildStatChip('🛡️', stats.constitution));
    if (stats.perception != 0) statsList.add(_buildStatChip('👁️', stats.perception));
    if (stats.speed != 0) statsList.add(_buildStatChip('⚡', stats.speed));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: statsList,
    );
  }

  Widget _buildStatChip(String emoji, int value) {
    final sign = value > 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.limeGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 2),
          Text(
            '$sign$value',
            style: const TextStyle(
              color: AppColors.limeGreen,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isDark ? Colors.white70 : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getRarityColor(ItemRarity rarity) {
    switch (rarity) {
      case ItemRarity.common:
        return Colors.grey;
      case ItemRarity.uncommon:
        return AppColors.emerald;
      case ItemRarity.rare:
        return Colors.blue;
      case ItemRarity.legendary:
        return Colors.purple;
      case ItemRarity.mythic:
        return Colors.orange;
    }
  }
}