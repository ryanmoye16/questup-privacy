import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';

/// Shows a modal bottom sheet with details about a consumable item.
/// Includes buy action with gold check.
void showConsumableDetailsBottomSheet(
  BuildContext context, {
  required Item item,
  required bool isOwned,
  required bool isDark,
  required UserProvider userProvider,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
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
                      if (ctx.mounted) Navigator.pop(ctx);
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
