import 'package:flutter/services.dart';

/// Lightweight wrapper around [HapticFeedback] so callers can write
/// `Haptics.tap()` instead of `HapticFeedback.lightImpact()` everywhere
/// and so we can silence haptics in tests / reduce-motion settings later
/// from a single place.
class Haptics {
  Haptics._();

  /// Subtle confirmation — use for general button taps, tab switches,
  /// and toggling controls.
  static Future<void> tap() => HapticFeedback.lightImpact();

  /// A bit stronger — use for completing a quest or checking off a habit.
  static Future<void> success() => HapticFeedback.mediumImpact();

  /// Heavier bump — use for level-ups, defeating a boss, or
  /// destructive confirmations.
  static Future<void> heavy() => HapticFeedback.heavyImpact();

  /// Quick double-buzz — use for an error / failure feedback.
  static Future<void> error() async {
    await HapticFeedback.vibrate();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await HapticFeedback.vibrate();
  }

  /// Soft selection tick — use for option picks in segmented controls
  /// or filter chips.
  static Future<void> selection() => HapticFeedback.selectionClick();
}
