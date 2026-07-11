import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/premium_service.dart';
import '../services/revenuecat_service.dart';
import '../theme/colors.dart';
import '../widgets/premium/premium_header.dart';
import '../widgets/premium/pricing_card.dart';
import '../widgets/premium/feature_comparison.dart';
import '../widgets/premium/restore_button.dart';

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
          RestorePurchasesButton(
            isRestoring: _isRestoring,
            onPressed: () => _handleRestore(),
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
          FeatureComparisonList(premium: premium, isDark: isDark),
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
          PremiumHeader(isDark: isDark),
          const SizedBox(height: 24),
          LifetimePricingCard(
            isDark: isDark,
            onPurchase: () => _handleLifetimePurchase(context),
          ),
          const SizedBox(height: 16),
          SubscriptionPricingCard(
            isDark: isDark,
            onPurchase: () => _handleSubscription(context),
          ),
          const SizedBox(height: 24),
          FeatureComparisonList(premium: premium, isDark: isDark),
          const SizedBox(height: 24),
          FAQSection(isDark: isDark),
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
            const SizedBox(width: 16),
            const Text('Processing...'),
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
            const SizedBox(width: 16),
            const Text('Processing...'),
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
