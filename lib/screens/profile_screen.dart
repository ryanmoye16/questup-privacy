import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pets.dart';
import '../providers/user_provider.dart';
import '../services/cloud_sync_service.dart';
import '../services/premium_service.dart';
import '../theme/colors.dart';
import '../widgets/profile/account_section.dart';
import '../widgets/profile/achievements_card.dart';
import '../widgets/profile/avatar_evolution_card.dart';
import '../widgets/profile/health_mana_card.dart';
import '../widgets/profile/level_card.dart';
import '../widgets/profile/profile_header.dart';
import '../widgets/profile/profile_nav_card.dart';
import '../widgets/profile/profile_stats_grid.dart';
import 'inventory_screen.dart';
import 'onboarding_screen.dart';
import 'pet_screen.dart';
import 'premium_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ProfileHeader(
              onEditName: () => _showEditNameDialog(context, user),
            ),
            const SizedBox(height: 24),
            const LevelCard(),
            const SizedBox(height: 16),
            const ProfileStatsGrid(),
            const SizedBox(height: 16),
            const AchievementsCard(),
            const SizedBox(height: 16),
            AccountSection(onSignOut: () => _handleSignOut(context)),
            const SizedBox(height: 16),
            const HealthManaCard(),
            const SizedBox(height: 16),
            const AvatarEvolutionCard(),
            const SizedBox(height: 16),
            _ShopCard(),
            const SizedBox(height: 16),
            _InventoryCard(),
            const SizedBox(height: 16),
            _PetCard(),
            const SizedBox(height: 16),
            const _PremiumCard(),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignOut(BuildContext context) async {
    await CloudSyncService.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  void _showEditNameDialog(BuildContext context, user) {
    final controller = TextEditingController(text: user.displayName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Display Name'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Display Name',
            hintText: 'Enter your name',
            labelStyle: TextStyle(color: AppColors.forTextSecondary(ctx)),
            hintStyle: TextStyle(color: AppColors.forTextSecondary(ctx).withValues(alpha: 0.7)),
          ),
          style: TextStyle(color: AppColors.forTextPrimary(ctx)),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                context.read<UserProvider>().updateDisplayName(newName);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }
}

/// Premium upgrade / status card. Looks different based on isPremium.
class _PremiumCard extends StatelessWidget {
  const _PremiumCard();

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PremiumScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: premium.isPremium
                ? [
                    AppColors.xpGold.withValues(alpha: 0.3),
                    AppColors.xpGold.withValues(alpha: 0.1),
                  ]
                : [
                    AppColors.levelPurple.withValues(alpha: 0.2),
                    AppColors.levelPurple.withValues(alpha: 0.05),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: premium.isPremium
                ? AppColors.xpGold.withValues(alpha: 0.5)
                : AppColors.levelPurple.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (premium.isPremium ? AppColors.xpGold : AppColors.levelPurple)
                    .withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                premium.isPremium
                    ? Icons.workspace_premium_rounded
                    : Icons.star_border_rounded,
                color: premium.isPremium ? AppColors.xpGold : AppColors.levelPurple,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                premium.isPremium ? '⭐ Premium Active' : 'Upgrade to Premium',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: premium.isPremium ? AppColors.xpGold : AppColors.levelPurple,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gold = context.watch<UserProvider>().user.gold;
    return ProfileNavCard(
      title: 'Equipment Shop',
      subtitle: 'Buy weapons, armor & items',
      icon: const Text('🏪', style: TextStyle(fontSize: 24)),
      gradient: [
        AppColors.goldPrimary.withValues(alpha: 0.15),
        AppColors.goldDark.withValues(alpha: 0.1),
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShopScreen()),
      ),
      badge: '💰 $gold',
    );
  }
}

class _InventoryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final equipped = context
        .watch<UserProvider>()
        .user
        .inventory
        .equippedItems
        .values
        .where((v) => v)
        .length;
    return ProfileNavCard(
      title: 'My Inventory',
      subtitle: '$equipped items equipped',
      icon: const Text('🎒', style: TextStyle(fontSize: 24)),
      gradient: [
        AppColors.royalPurple.withValues(alpha: 0.15),
        AppColors.purpleDeep.withValues(alpha: 0.1),
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const InventoryScreen()),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final pet = context.watch<UserProvider>().user.pets.getHatchedPet();
    final hasPet = pet != null;
    return ProfileNavCard(
      title: hasPet ? pet.name : 'Pet Stable',
      subtitle: hasPet ? '${pet.statusEmoji} ${pet.rarity.displayName}' : 'Hatch a companion!',
      icon: Text(hasPet ? pet.icon : '🥚', style: const TextStyle(fontSize: 24)),
      gradient: [
        AppColors.emerald.withValues(alpha: 0.15),
        AppColors.emeraldDark.withValues(alpha: 0.1),
      ],
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PetScreen()),
      ),
    );
  }
}
