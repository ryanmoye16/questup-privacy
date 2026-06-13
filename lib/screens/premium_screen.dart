import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/premium_service.dart';
import '../services/revenuecat_service.dart';
import '../theme/colors.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  bool _isRestoring = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Premium Pass'),
        actions: [
          if (!_isRestoring)
            TextButton(
              onPressed: () => _handleRestore(),
              child: Text(
                'Restore Purchases',
                style: TextStyle(color: AppColors.limeGreen),
              ),
            ),
          if (_isRestoring)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: Consumer<PremiumService>(
        builder: (context, premium, _) {
          if (premium.isPremium) {
            return _buildActivePremiumView(context, premium, isDark);
          }
          return _buildUpgradeView(context, premium, isDark);
        },
      ),
    );
  }

  Future<void> _handleRestore() async {
    setState(() => _isRestoring = true);

    try {
      final success = await PremiumService().restorePurchases();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Purchases restored successfully!'
                : 'No prior purchases found',
          ),
          backgroundColor: success ? AppColors.limeGreen : Colors.orange,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Restore failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  Widget _buildActivePremiumView(BuildContext context, PremiumService premium, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.xpGold.withValues(alpha: 0.3),
                  AppColors.xpGold.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.5), width: 2),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star, size: 48, color: AppColors.xpGold),
                ),
                const SizedBox(height: 16),
                const Text(
                  '⭐ Premium Active ⭐',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  premium.isLifetimePurchase
                      ? 'Lifetime license — you own this!'
                      : 'Subscribed since ${_formatDate(premium.premiumSince)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildFeaturesList(context, premium, isDark),
        ],
      ),
    );
  }

  Widget _buildUpgradeView(BuildContext context, PremiumService premium, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark),
          const SizedBox(height: 24),
          _buildLifetimeCard(context, isDark),
          const SizedBox(height: 16),
          _buildSubscriptionCard(context, isDark),
          const SizedBox(height: 24),
          _buildFeaturesList(context, premium, isDark),
          const SizedBox(height: 24),
          _buildFAQ(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.levelPurple.withValues(alpha: 0.3),
                  AppColors.levelPurple.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.star_border, size: 48, color: AppColors.levelPurple),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Never Lose a Streak Again',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Predict streak risks, know your best habit times, build unlimited quests, '
          'and connect with more accountability buddies.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLifetimeCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.xpGold.withValues(alpha: 0.2),
            AppColors.xpGold.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.xpGold,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'BEST VALUE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.workspace_premium, color: AppColors.xpGold, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Lifetime Pro',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '\$29.99',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.xpGold,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'one-time',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Pay once, own it forever. All premium features included forever — no subscription ever.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleLifetimePurchase(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xpGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💰', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  const Text(
                    'Buy Lifetime — \$29.99',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.levelPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Or Subscribe Monthly',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '\$4.99',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.levelPurple,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/month',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'All premium features. Cancel anytime.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _handleSubscription(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.levelPurple,
                side: BorderSide(color: AppColors.levelPurple),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Subscribe — \$4.99/mo'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesList(BuildContext context, PremiumService premium, bool isDark) {
    final features = premium.getAllFeatures();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Premium Features',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...features.map((f) => _buildFeatureTile(context, premium, f, isDark)),
      ],
    );
  }

  Widget _buildFeatureTile(BuildContext context, PremiumService premium, PremiumFeatureInfo feature, bool isDark) {
    final isUnlocked = premium.hasFeature(feature.key);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: isUnlocked ? Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)) : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppColors.limeGreen.withValues(alpha: 0.1)
                  : AppColors.textSecondary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              feature.icon,
              color: isUnlocked ? AppColors.limeGreen : AppColors.textSecondary,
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
                    color: isUnlocked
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
          Icon(
            isUnlocked ? Icons.check_circle : Icons.lock,
            color: isUnlocked ? AppColors.limeGreen : AppColors.textSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQ(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Common Questions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _buildFAQItem(
          'What\'s the difference?',
          'Lifetime is a one-time payment — you own it forever. Subscription bills monthly but you can cancel anytime.',
          isDark,
        ),
        _buildFAQItem(
          'Can I switch from subscription to lifetime?',
          'Yes! If you\'ve been subscribed, contact support and we\'ll credit you toward a lifetime purchase.',
          isDark,
        ),
        _buildFAQItem(
          'Is there a free trial?',
          'Yes, subscribe and try premium free for 7 days. If you cancel before then, you won\'t be charged.',
          isDark,
        ),
        _buildFAQItem(
          'What if I already bought something?',
          'All previous purchases are automatically recognized. Use Restore Purchases if needed.',
          isDark,
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLifetimePurchase(BuildContext context) async {
    // Show loading — barrierDismissible is false so the user can't tap
    // outside to dismiss while the purchase is in flight (which would
    // break the state machine: the next pop() would dismiss a different
    // screen rather than the loading dialog).
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text('Processing...'),
          ],
        ),
      ),
    );

    final result = await RevenueCatService.purchaseLifetime();

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog

    if (result.success) {
      await PremiumService().activatePremium(
        isLifetime: true,
        customerInfo: result.customerInfo,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⭐ Lifetime Pro activated! Welcome to QuestUp Pro.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.healthRed,
          ),
        );
      }
    }
  }

  Future<void> _handleSubscription(BuildContext context) async {
    // Show loading — barrierDismissible is false so the user can't tap
    // outside to dismiss while the purchase is in flight (which would
    // break the state machine: the next pop() would dismiss a different
    // screen rather than the loading dialog).
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text('Processing...'),
          ],
        ),
      ),
    );

    final result = await RevenueCatService.purchaseMonthly();

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog

    if (result.success) {
      await PremiumService().activatePremium(
        isLifetime: false,
        customerInfo: result.customerInfo,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⭐ QuestUp Pro activated! Welcome aboard.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.healthRed,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.month}/${date.day}/${date.year}';
  }
}
