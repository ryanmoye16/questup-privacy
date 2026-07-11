import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class RestorePurchasesButton extends StatelessWidget {
  final bool isRestoring;
  final VoidCallback onPressed;

  const RestorePurchasesButton({
    super.key,
    required this.isRestoring,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!isRestoring) {
      return TextButton(
        onPressed: onPressed,
        child: Text(
          'Restore Purchases',
          style: TextStyle(color: AppColors.limeGreen),
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
