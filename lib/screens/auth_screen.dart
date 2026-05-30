import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/cloud_sync_service.dart';
import '../services/premium_service.dart';
import '../theme/colors.dart';
import '../main_navigation.dart';

class AuthScreen extends StatefulWidget {
  final String Function() getDisplayName;
  final VoidCallback onSkip;

  const AuthScreen({
    super.key,
    required this.getDisplayName,
    required this.onSkip,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _errorMessage;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _nameControllerReady = false;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.getDisplayName());
    _nameControllerReady = true;
  }

  @override
  void didUpdateWidget(AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_nameControllerReady) return;
    final newName = widget.getDisplayName();
    if (newName.isNotEmpty && _nameController.text != newName) {
      _nameController.text = newName;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              _buildHeader(isDark),
              const SizedBox(height: 32),
              if (_errorMessage != null) ...[
                _buildErrorBanner(isDark),
                const SizedBox(height: 16),
              ],
              _buildForm(isDark),
              const SizedBox(height: 24),
              _buildSubmitButton(isDark),
              const SizedBox(height: 16),
              _buildToggleMode(isDark),
              const SizedBox(height: 24),
              _buildDivider(isDark),
              const SizedBox(height: 16),
              _buildGoogleButton(isDark),
              const SizedBox(height: 12),
              _buildSkipButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.levelPurple.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.account_circle,
            size: 48,
            color: AppColors.levelPurple,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isSignUp ? 'Create your account' : 'Sign in to your account',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isSignUp
              ? 'Save your progress across devices and unlock premium features.'
              : 'Welcome back! Your progress is waiting.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.healthRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.healthRed, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 13, color: AppColors.healthRed),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(bool isDark) {
    return Column(
      children: [
        if (_isSignUp) ...[
          _buildTextField(
            controller: _nameController,
            label: 'Your Name',
            hint: 'How should we call you?',
            icon: Icons.person,
            enabled: !_isLoading,
          ),
          const SizedBox(height: 16),
        ],
        _buildTextField(
          controller: _emailController,
          label: 'Email',
          hint: 'you@example.com',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          enabled: !_isLoading,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _passwordController,
          label: 'Password',
          hint: _isSignUp ? 'At least 6 characters' : 'Your password',
          icon: Icons.lock_outline,
          obscure: true,
          enabled: !_isLoading,
        ),
        if (_isSignUp) ...[
          const SizedBox(height: 16),
          _buildTextField(
            controller: _confirmController,
            label: 'Confirm Password',
            hint: 'Type your password again',
            icon: Icons.lock_outline,
            obscure: true,
            enabled: !_isLoading,
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? Colors.white24 : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.limeGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.limeGreen,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                _isSignUp ? 'Create Account' : 'Sign In',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildToggleMode(bool isDark) {
    return Center(
      child: TextButton(
        onPressed: _isLoading
            ? null
            : () {
                setState(() {
                  _isSignUp = !_isSignUp;
                  _errorMessage = null;
                });
              },
        child: Text(
          _isSignUp
              ? 'Already have an account? Sign in'
              : "Don't have an account? Sign up",
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textWarmTertiaryLight : AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _handleGoogleSignIn,
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white : AppColors.textPrimary,
          side: BorderSide(
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Image.network(
                'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Continue with Google',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Google sign in was cancelled';
        });
        return;
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null || googleAuth.accessToken == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Google sign in failed. Please try again.';
        });
        return;
      }
      final result = await CloudSyncService.signInWithGoogle(
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken!,
      );

      if (!mounted) return;

      if (result.success) {
        await PremiumService().init();
        // Reload user provider to get Google display name from cloud
        if (mounted) {
          await context.read<UserProvider>().loadFromCloud();
        }
        if (mounted) _navigateToMain();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = result.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        final err = e.toString();
        if (err.contains('sign_in_failed') || err.contains('keychain')) {
          _errorMessage = 'Google sign in failed. Please try again or skip.';
        } else if (err.contains('network')) {
          _errorMessage = 'Network error. Please check your connection.';
        } else {
          _errorMessage = 'Sign in failed. Please try again.';
        }
      });
    }
  }

  Widget _buildSkipButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _handleSkip,
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white70 : AppColors.textSecondary,
          side: BorderSide(
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Continue without account',
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();

    // Validate inputs
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Please enter your email');
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your password');
      return;
    }
    if (_isSignUp) {
      if (name.isEmpty) {
        setState(() => _errorMessage = 'Please enter your name');
        return;
      }
      if (password.length < 6) {
        setState(() => _errorMessage = 'Password must be at least 6 characters');
        return;
      }
      if (password != _confirmController.text) {
        setState(() => _errorMessage = 'Passwords do not match');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    AuthResult result;
    if (_isSignUp) {
      result = await CloudSyncService.signUpWithEmail(email, password, name);
    } else {
      result = await CloudSyncService.signInWithEmail(email, password);
    }

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.success) {
      // Reload from cloud to get the just-created account's profile
      // (which overwrites the anonymous 'Adventurer' default)
      await PremiumService().init();
      if (_isSignUp) {
        // UserProvider loads locally by default — pull the cloud profile
        // to get the real displayName they just signed up with
        if (mounted) {
          await context.read<UserProvider>().loadFromCloud();
        }
      }
      _navigateToMain();
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  Future<void> _handleSkip() async {
    // Continue anonymously — data stays on this device
    widget.onSkip();
  }

  void _navigateToMain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
    );
  }
}
