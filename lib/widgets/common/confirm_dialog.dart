import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../utils/haptics.dart';

/// Standardized confirmation dialog. The pattern is repeated 5+ times
/// across the app ("Delete X?", "Reset?", "Abandon?", "Sign out?", etc.)
/// with slight copy variations; this captures the shared structure so
/// every dialog has consistent typography, haptics, and destructive
/// styling.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
    this.icon,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final IconData? icon;

  /// Show a confirmation dialog. Returns `true` if confirmed, `false` if
  /// cancelled or dismissed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        icon: icon,
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: isDestructive
                  ? AppColors.healthRed
                  : AppColors.forTextPrimary(context),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Haptics.tap();
            Navigator.of(context).pop(false);
          },
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          onPressed: () {
            if (isDestructive) {
              Haptics.heavy();
            } else {
              Haptics.success();
            }
            Navigator.of(context).pop(true);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDestructive ? AppColors.healthRed : AppColors.goldPrimary,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
