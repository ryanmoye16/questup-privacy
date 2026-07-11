import 'package:flutter/material.dart';
import '../../screens/auth_screen.dart';

/// The authentication page (embeds AuthScreen) within the onboarding flow.
class AuthPage extends StatelessWidget {
  final String Function() getDisplayName;
  final VoidCallback onSkip;

  const AuthPage({
    super.key,
    required this.getDisplayName,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return AuthScreen(
      getDisplayName: getDisplayName,
      onSkip: onSkip,
    );
  }
}
