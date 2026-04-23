import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/premium_service.dart';
import '../theme/colors.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Premium'),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: RevenueCat restore
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Restore purchases coming soon!')),
              );
            },
            child: Text(
              'Restore',
              style: TextStyle(color: AppColors.limeGreen),
            ),
          ),
        ],
      ),
      body: Consumer<PremiumService>(
        builder: (context, premium, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildHeaderCard(context, premium, isDark),
                const SizedBox(height: 24),
                if (!premium.isPremium) ...[
                  _buildUpgradeCard(context, isDark),
                  const SizedBox(height: 24),
                ],
                _buildFeaturesList(context, premium, isDark),
                const SizedBox(height: 24),
                _buildManageSubscription(context, premium, isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, PremiumService premium, bool isDark) {
    final isPremium = premium.isPremium;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPremium
              ? [AppColors.xpGold, AppColors.xpGold.withValues(alpha: 0.8)]
              : [AppColors.levelPurple.withValues(alpha: 0.3), AppColors.levelPurple.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPremium ? AppColors.xpGold : AppColors.levelPurple.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isPremium ? AppColors.xpGold : AppColors.levelPurple).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPremium ? Icons.star : Icons.star_border,
              size: 48,
              color: isPremium ? AppColors.xpGold : AppColors.levelPurple,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isPremium ? '⭐ QuestUp Premium ⭐' : 'Upgrade to Premium',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isPremium ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 8),
          if (isPremium)
            Text(
              premium.tier == PremiumTier.premiumPlus
                  ? 'Premium+ - Unlimited everything'
                  : 'Premium member since ${_formatDate(premium.premiumSince)}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.white70,
              ),
            )
          else
            Text(
              'Unlock all premium features',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt, color: AppColors.xpGold),
              const SizedBox(width: 8),
              Text(
                'Go Premium',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Get unlimited buddies, deep AI insights, advanced stats, exclusive themes, and more!',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _buildPriceTag('\$4.99', '/month', isDark),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleUpgrade(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xpGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Start 7-Day Free Trial',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Cancel anytime • No commitment',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white54 : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceTag(String price, String period, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          price,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.xpGold,
          ),
        ),
        Text(
          period,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesList(BuildContext context, PremiumService premium, bool isDark) {
    final features = premium.getAvailableFeatures();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Premium Features',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...features.map((f) => _buildFeatureTile(context, premium, f, isDark)),
      ],
    );
  }

  Widget _buildFeatureTile(BuildContext context, PremiumService premium, PremiumFeature feature, bool isDark) {
    final unlocked = premium.isFeatureUnlocked(feature.key);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: unlocked
            ? Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.limeGreen.withValues(alpha: 0.1)
                  : AppColors.textSecondary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              feature.icon,
              color: unlocked ? AppColors.limeGreen : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: unlocked
                        ? (isDark ? Colors.white : AppColors.textPrimary)
                        : AppColors.textSecondary,
                  ),
                ),
                Text(
                  feature.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            Icon(Icons.check_circle, color: AppColors.limeGreen, size: 20)
          else
            Icon(Icons.lock, color: AppColors.textSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildManageSubscription(BuildContext context, PremiumService premium, bool isDark) {
    if (!premium.isPremium) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manage Subscription',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: Icon(Icons.restore, color: AppColors.textSecondary),
            title: const Text('Restore Purchases'),
            subtitle: const Text('Reconnect your subscription'),
            onTap: () async {
              final success = await premium.restorePurchases();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Restored successfully!' : 'No purchases found'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.cancel_outlined, color: AppColors.healthRed),
            title: Text('Cancel Subscription', style: TextStyle(color: AppColors.healthRed)),
            subtitle: const Text('Downgrade to free'),
            onTap: () => _showCancelDialog(context),
          ),
        ],
      ),
    );
  }

  void _handleUpgrade(BuildContext context) {
    // TODO: Hook into RevenueCat for actual purchase
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bolt, color: AppColors.xpGold),
            SizedBox(width: 8),
            Text('Start Free Trial?'),
          ],
        ),
        content: const Text(
          'This would start a 7-day free trial of QuestUp Premium.\n\n'
          'You won\'t be charged until the trial ends.\n'
          'Cancel anytime from your account settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // For demo: activate premium immediately
              await PremiumService().activatePremium();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('⭐ Premium activated! (Demo mode)'),
                    backgroundColor: Color(0xFF1E1E1E),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.xpGold,
            ),
            child: const Text('Start Trial'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Premium?'),
        content: const Text(
          'You\'ll lose access to:\n'
          '• Unlimited buddies\n'
          '• Deep AI insights\n'
          '• Advanced statistics\n'
          '• Exclusive themes\n\n'
          'Your data will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Premium'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cancellation coming soon! Visit app store settings.'),
                ),
              );
            },
            child: Text('Cancel Subscription', style: TextStyle(color: AppColors.healthRed)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.month}/${date.day}/${date.year}';
  }
}
