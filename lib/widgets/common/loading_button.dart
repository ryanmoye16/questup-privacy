import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// A button that shows a spinner while an async action is in flight.
///
/// Disables itself to prevent double-tap and optionally swaps the icon
/// for a `CircularProgressIndicator` matching the button's color.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  });

  /// Called when the user taps the button (only when `isLoading` is false).
  final VoidCallback? onPressed;

  /// Label or widget tree for the button's content.
  final Widget child;

  /// When true, shows a spinner and ignores taps.
  final bool isLoading;

  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AppColors.textWarmDark;
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.goldPrimary,
        foregroundColor: fg,
        padding: padding,
        disabledBackgroundColor: (backgroundColor ?? AppColors.goldPrimary)
            .withValues(alpha: 0.6),
        disabledForegroundColor: fg,
      ),
      child: isLoading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(fg),
              ),
            )
          : child,
    );
  }
}
