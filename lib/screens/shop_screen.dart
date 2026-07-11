import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../widgets/shop/shop_consumables_tab.dart';
import '../widgets/shop/shop_equipment_tab.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
        children: const [
          ShopEquipmentTab(),
          ShopConsumablesTab(),
        ],
      ),
    );
  }
}
