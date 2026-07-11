import 'package:flutter/material.dart';
import '../../services/premium_service.dart';
import '../../theme/colors.dart';

class FeatureComparisonList extends StatelessWidget {
  final PremiumService premium;
  final bool isDark;

  const FeatureComparisonList({
    super.key,
    required this.premium,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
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
}

class FAQSection extends StatelessWidget {
  final bool isDark;

  const FAQSection({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
          "What's the difference?",
          'Lifetime is a one-time payment — you own it forever. Subscription bills monthly but you can cancel anytime.',
          isDark,
        ),
        _buildFAQItem(
          'Can I switch from subscription to lifetime?',
          "Yes! If you've been subscribed, contact support and we'll credit you toward a lifetime purchase.",
          isDark,
        ),
        _buildFAQItem(
          'Is there a free trial?',
          "Yes, subscribe and try premium free for 7 days. If you cancel before then, you won't be charged.",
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
}
