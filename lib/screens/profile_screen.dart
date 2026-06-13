import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../providers/user_provider.dart';
import '../providers/habit_provider.dart';
import '../services/premium_service.dart';
import '../services/cloud_sync_service.dart';
import '../models/achievements.dart';
import '../models/avatar.dart';
import '../models/progression.dart';
import '../models/pets.dart';
import 'achievements_screen.dart';
import 'premium_screen.dart';
import 'avatar_collection_screen.dart';
import 'settings_screen.dart';
import 'onboarding_screen.dart';
import 'shop_screen.dart';
import 'inventory_screen.dart';
import 'pet_screen.dart';
import '../theme/colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final habitProvider = context.watch<HabitProvider>();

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
            _buildProfileHeader(context, user),
            const SizedBox(height: 24),
            _buildLevelCard(context, user),
            const SizedBox(height: 16),
            _buildStatsGrid(context, user, habitProvider),
            const SizedBox(height: 16),
            _buildAchievementsGrid(context, user),
            const SizedBox(height: 16),
            _buildAccountSection(context),
            const SizedBox(height: 16),
            _buildHealthManaBar(context, user),
            const SizedBox(height: 16),
            _buildAvatarEvolution(context, user),
            const SizedBox(height: 16),
            _buildShopButton(context),
            const SizedBox(height: 16),
            _buildInventoryButton(context),
            const SizedBox(height: 16),
            _buildPetButton(context),
            const SizedBox(height: 16),
            _buildPremiumCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userId = CloudSyncService.userId;
    final isSignedIn = CloudSyncService.isSignedIn;
    final email = isSignedIn && userId != null
        ? (CloudSyncService.currentUser?.email ?? '')
        : '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
              if (isSignedIn)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.limeGreen.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_done, size: 14, color: AppColors.limeGreen),
                      const SizedBox(width: 4),
                      Text(
                        'Synced',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.limeGreen),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (isSignedIn) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.limeGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.email, color: AppColors.limeGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Your data is backed up to the cloud',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textWarmTertiaryLight : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _handleSignOut(context),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.healthRed,
                  side: BorderSide(color: AppColors.healthRed.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.cloud_off, color: AppColors.xpGold, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No account',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Create an account to sync across devices',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textWarmTertiaryLight : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showLinkAccountDialog(context),
                icon: const Icon(Icons.link, size: 18),
                label: const Text('Create / Link Account'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.limeGreen,
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _handleRestorePurchases(context),
              icon: Icon(Icons.restore, size: 18, color: isDark ? Colors.white70 : AppColors.textSecondary),
              label: Text(
                'Restore Purchases',
                style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : AppColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'You can still use the app without an account. Your data will stay on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.healthRed),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await CloudSyncService.signOut();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    }
  }

  void _showLinkAccountDialog(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final nameController = TextEditingController();
    final displayName = context.read<UserProvider>().user.displayName;
    nameController.text = displayName;
    String? errorMsg;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Link your data to an account. Sign in on any device.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                // Google button - most prominent
                ElevatedButton.icon(
                  onPressed: () async {
                    setDialogState(() {
                      isLoading = true;
                      errorMsg = null;
                    });

                    try {
                      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
                      final googleUser = await googleSignIn.signIn();
                      if (googleUser == null) {
                        setDialogState(() {
                          isLoading = false;
                          errorMsg = 'Google sign in was cancelled';
                        });
                        return;
                      }
                      final googleAuth = await googleUser.authentication;
                      final result = await CloudSyncService.signInWithGoogle(
                        idToken: googleAuth.idToken!,
                        accessToken: googleAuth.accessToken!,
                      );
                      if (!ctx.mounted) return;

                      if (result.success) {
                        Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Account linked with Google!'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } else {
                        setDialogState(() {
                          isLoading = false;
                          errorMsg = result.message;
                        });
                      }
                    } catch (e) {
                      setDialogState(() {
                        isLoading = false;
                        errorMsg = 'Google sign in failed: $e';
                      });
                    }
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 24),
                  label: const Text('Continue with Google'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade400)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'or with email',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade400)),
                  ],
                ),
                const SizedBox(height: 16),
                // Email/password fields
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Your Name',
                    hintText: 'Display name',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'you@example.com',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'At least 6 characters',
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorMsg!,
                    style: const TextStyle(fontSize: 12, color: AppColors.healthRed),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      final email = emailController.text.trim();
                      final password = passwordController.text;
                      final name = nameController.text.trim();

                      if (email.isEmpty || password.isEmpty || name.isEmpty) {
                        setDialogState(() => errorMsg = 'All fields are required');
                        return;
                      }
                      if (password.length < 6) {
                        setDialogState(() => errorMsg = 'Password must be at least 6 characters');
                        return;
                      }

                      setDialogState(() {
                        isLoading = true;
                        errorMsg = null;
                      });

                      final result = await CloudSyncService.linkAccount(email, password, name);

                      if (!ctx.mounted) return;

                      if (result.success) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Account created! Your data is now backed up.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else {
                        setDialogState(() {
                          isLoading = false;
                          errorMsg = result.message;
                        });
                      }
                    },
              child: isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleRestorePurchases(BuildContext context) async {
    final scaffold = ScaffoldMessenger.of(context);
    
    // Clear any existing snackbar first
    scaffold.hideCurrentSnackBar();

    final success = await PremiumService().restorePurchases();
    if (context.mounted) {
      if (success) {
        scaffold.showSnackBar(
          SnackBar(
            content: const Text('Purchases restored! Premium is active.'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        scaffold.showSnackBar(
          SnackBar(
            content: const Text('No purchases found to restore.'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'DISMISS ✕',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  Widget _buildPremiumCard(BuildContext context) {
    final premium = context.watch<PremiumService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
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
                ? [AppColors.xpGold.withValues(alpha: 0.3), AppColors.xpGold.withValues(alpha: 0.1)]
                : [AppColors.levelPurple.withValues(alpha: 0.2), AppColors.levelPurple.withValues(alpha: 0.05)],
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
                premium.isPremium ? Icons.workspace_premium_rounded : Icons.star_border_rounded,
                color: premium.isPremium ? AppColors.xpGold : AppColors.levelPurple,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    premium.isPremium ? '⭐ Premium Active' : 'Upgrade to Premium',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    premium.isPremium
                        ? 'You have premium access'
                        : 'Unlock all premium features',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                    ),
                  ),
                ],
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

  Widget _buildShopButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = context.watch<UserProvider>().user.gold;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShopScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.goldPrimary.withValues(alpha: 0.15),
              AppColors.goldDark.withValues(alpha: 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.goldPrimary.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.goldPrimary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Text('🏪', style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Equipment Shop',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Buy weapons, armor & items',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.goldPrimary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('💰', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    '$gold',
                    style: const TextStyle(
                      color: AppColors.goldPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppColors.goldPrimary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final equippedCount = context.watch<UserProvider>().user.inventory.equippedItems.values.where((v) => v).length;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const InventoryScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.royalPurple.withValues(alpha: 0.15),
              AppColors.purpleDeep.withValues(alpha: 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.royalPurple.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.royalPurple.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Text('🎒', style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Inventory',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '$equippedCount items equipped',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.royalPurple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pet = context.watch<UserProvider>().user.pets.getHatchedPet();
    final hasPet = pet != null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PetScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.emerald.withValues(alpha: 0.15),
              AppColors.emeraldDark.withValues(alpha: 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.emerald.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.emerald.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Text(hasPet ? pet.icon : '🥚', style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPet ? pet.name : 'Pet Stable',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    hasPet ? '${pet.statusEmoji} ${pet.rarity.displayName}' : 'Hatch a companion!',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.emerald,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, user) {
    final playerTitle = PlayerTitles.titleForLevel(user.level);
    final currentAvatar = AvatarLibrary.unlockedForLevel(user.level).last;


    return Column(
      children: [
        // Avatar image with themed background
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                currentAvatar.primaryColor,
                currentAvatar.secondaryColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: currentAvatar.primaryColor.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Image.asset(
              currentAvatar.assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => _showEditNameDialog(context, user),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.displayName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.edit,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: currentAvatar.primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: currentAvatar.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium, size: 14, color: AppColors.xpGold),
              const SizedBox(width: 4),
              Text(
                'Level ${user.level} $playerTitle',
                style: TextStyle(
                  fontSize: 12,
                  color: currentAvatar.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLevelCard(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.purple.shade900, Colors.purple.shade700]
              : [AppColors.levelPurple, AppColors.levelPurple.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level ${user.level}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.totalXpEarned} Total XP',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white.withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star,
                  color: AppColors.xpGold,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Quests', '${user.totalQuestsCompleted}', Icons.flag_rounded),
              _buildStatItem('Streak', '${user.longestStreak}', Icons.local_fire_department_rounded),
              _buildStatItem('Completed', '${user.achievements.length}', Icons.emoji_events_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context, user, HabitProvider habitProvider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            context,
            icon: Icons.flag,
            value: '${user.totalQuestsCompleted}',
            label: 'Quests Done',
            color: AppColors.limeGreen,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatTile(
            context,
            icon: Icons.check_circle,
            value: '${habitProvider.getTotalCompletions()}',
            label: 'Completions',
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatTile(
            context,
            icon: Icons.local_fire_department,
            value: '${user.longestStreak}',
            label: 'Best Streak',
            color: AppColors.streakFire,
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarEvolution(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerTitle = PlayerTitles.titleForLevel(user.level);
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AvatarCollectionScreen(
              userLevel: user.level,
              currentXp: user.currentXp,
              displayName: user.displayName,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.parchmentCardDark, AppColors.purpleDeep]
                : [AppColors.cardBackground, AppColors.goldLight.withValues(alpha: 0.5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Avatar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: Color(0xFFFFD700), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        playerTitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AvatarEvolutionPreview(currentLevel: user.level),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View Collection',
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFFFFD700),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: Color(0xFFFFD700), size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthManaBar(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vital Stats',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildResourceBar(
                  'Health',
                  user.health,
                  user.maxHealth,
                  AppColors.healthRed,
                  Icons.favorite,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildResourceBar(
                  'Mana',
                  user.mana,
                  user.maxMana,
                  AppColors.manaBlue,
                  Icons.water_drop,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResourceBar(String label, int current, int max, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: max > 0 ? current / max : 0,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$current / $max',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsGrid(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allAchievements = AchievementDefinitions.all;
    final unlocked = allAchievements
        .where((a) => user.achievements.contains(a.id))
        .toList();
    final locked = allAchievements
        .where((a) => !user.achievements.contains(a.id))
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievements',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${unlocked.length}/${allAchievements.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (unlocked.isNotEmpty) ...[
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ...unlocked.map((a) => _buildUnlockedBadge(a)),
                ...locked.take(5).map((a) => _buildLockedBadge(a)),
              ],
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _showAllAchievements(context),
              child: Text(
                'View All Achievements',
                style: TextStyle(color: AppColors.limeGreen),
              ),
            ),
          ] else ...[
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 48,
                    color: isDark ? Colors.white24 : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete habits to earn achievements!',
                    style: TextStyle(
                      color: isDark ? AppColors.textWarmTertiaryLight : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnlockedBadge(Achievement achievement) {
    return Tooltip(
      message: achievement.name,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.xpGold.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.5)),
        ),
        child: Text(
          achievement.icon,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }

  Widget _buildLockedBadge(Achievement achievement) {
    return Tooltip(
      message: '${achievement.name} - ${achievement.description}',
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.textSecondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.lock,
          size: 24,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  void _showAllAchievements(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AchievementsScreen()),
    );
  }

  void _showEditNameDialog(BuildContext context, user) {
    showDialog(
      context: context,
      builder: (context) => _EditDisplayNameDialogContent(initialName: user.displayName),
    );
  }
}

class _EditDisplayNameDialogContent extends StatefulWidget {
  const _EditDisplayNameDialogContent({required this.initialName});

  final String initialName;

  @override
  State<_EditDisplayNameDialogContent> createState() => _EditDisplayNameDialogContentState();
}

class _EditDisplayNameDialogContentState extends State<_EditDisplayNameDialogContent> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Display Name'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Display Name',
          hintText: 'Enter your name',
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final newName = _controller.text.trim();
            if (newName.isNotEmpty) {
              context.read<UserProvider>().updateDisplayName(newName);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}