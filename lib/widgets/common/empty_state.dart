import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// A reusable empty-state widget used across list-style screens.
///
/// Provides:
/// - An optional icon/emoji
/// - A title and a subtitle
/// - An optional call-to-action button
/// - Proper dark-mode contrast
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.emoji,
    this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  }) : assert(emoji != null || icon != null,
            'Provide either an emoji or an icon');

  final String? emoji;
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 64))
            else
              Icon(
                icon,
                size: 64,
                color: iconColor ?? AppColors.forTextSecondary(context),
              ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.forTextSecondary(context),
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDark ? AppColors.goldPrimary : AppColors.goldPrimary,
                  foregroundColor: AppColors.textWarmDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
