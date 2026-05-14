import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  EquipmentSlot? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
            const Text('🏪', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Equipment Shop',
              style: TextStyle(
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<UserProvider>(
            builder: (context, userProvider, _) {
              final gold = userProvider.user.gold;
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.goldPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Text('💰', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Text(
                      '$gold',
                      style: const TextStyle(
                        color: AppColors.goldPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          labelColor: AppColors.goldPrimary,
          unselectedLabelColor: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
          tabs: const [
            Tab(text: '⚔️ Equipment'),
            Tab(text: '🧪 Items'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEquipmentTab(isDark),
          _buildConsumablesTab(isDark),
        ],
      ),
    );
  }

  Widget _buildEquipmentTab(bool isDark) {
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
                setState(() {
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
    final rarityColor = _getRarityColor(item.rarity);

    return GestureDetector(
      onTap: () => _showItemDetails(item, isOwned, isEquipped, isDark, userProvider),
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

  Widget _buildConsumablesTab(bool isDark) {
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
          itemBuilder: (context, index) {
            final item = consumables[index];
            final isOwned = ownedIds.contains(item.id);

            return _buildConsumableCard(item, isOwned, isDark, userProvider);
          },
        );
      },
    );
  }

  Widget _buildConsumableCard(Item item, bool isOwned, bool isDark, UserProvider userProvider) {
    return GestureDetector(
      onTap: () => _showConsumableDetails(item, isOwned, isDark, userProvider),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getRarityColor(item.rarity).withValues(alpha: 0.3),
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

  void _showItemDetails(Item item, bool isOwned, bool isEquipped, bool isDark, UserProvider userProvider) {
    final rarityColor = _getRarityColor(item.rarity);
    final userLevel = userProvider.user.level;
    final meetsLevelRequirement = item.levelRequired <= userLevel;
    final canAfford = item.buyPrice <= userProvider.user.gold;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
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
                          Text(
                            'Level ${item.levelRequired} Required',
                            style: const TextStyle(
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
              _buildStatsRow(item.stats, isDark),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                _buildInfoChip(
                  meetsLevelRequirement ? '📊 Lvl ${item.levelRequired}' : '🔒 Lvl ${item.levelRequired}',
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildInfoChip('💰 ${item.sellPrice} sell', isDark),
              ],
            ),
            const SizedBox(height: 20),
            if (isOwned) ...[
              ElevatedButton(
                onPressed: () {
                  userProvider.toggleEquipItem(item.id);
                  Navigator.pop(context);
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
              ),
            ] else ...[
              ElevatedButton(
                onPressed: (meetsLevelRequirement && canAfford)
                    ? () async {
                        final success = await userProvider.buyItem(item);
                        if (success) {
                          if (context.mounted) Navigator.pop(context);
                        } else {
                          // Show why purchase failed
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  item.levelRequired > userLevel
                                      ? 'Reach level ${item.levelRequired} to buy this item'
                                      : 'Not enough gold',
                                ),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppColors.healthRed,
                              ),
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
          ],
        ),
      ),
    );
  }

  void _showConsumableDetails(Item item, bool isOwned, bool isDark, UserProvider userProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              item.name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white70 : AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            if (isOwned)
              Text(
                '✓ Owned',
                style: TextStyle(
                  color: AppColors.limeGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              )
            else
              ElevatedButton(
                onPressed: item.buyPrice <= userProvider.user.gold
                    ? () async {
                        await userProvider.buyItem(item);
                        if (context.mounted) Navigator.pop(context);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('💰', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text(
                      'Buy for ${item.buyPrice}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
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