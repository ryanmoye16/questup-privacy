import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../main_navigation.dart';
import '../services/premium_service.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final _nameController = TextEditingController();
  late AnimationController _demoAnimationController;
  bool _demoCompleted = false;

  @override
  void initState() {
    super.initState();
    _demoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _demoAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _demoCompleted = true);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _demoAnimationController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                physics: const ClampingScrollPhysics(),
                children: [
                  _buildWelcomePage(),
                  _buildNamePage(),
                  _buildAuthPage(),
                  _buildDemoPage(),
                  _buildReadyPage(),
                ],
              ),
            ),
            _buildIndicators(),
            const SizedBox(height: 12),
            _buildButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Custom SVG illustration with epic glow effect
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppColors.royalPurple, AppColors.parchmentDark]
                    : [AppColors.parchmentLight, AppColors.parchmentCardLight],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(35),
              child: SvgPicture.asset(
                'assets/svg/adventure_hero.svg',
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFFD700),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),
          // Title with gold gradient
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
            ).createShader(bounds),
            child: const Text(
              'Welcome to QuestUp',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Transform your habits into epic quests.\nLevel up your life, one quest at a time.',
            style: TextStyle(
              fontSize: 17,
              color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDemoPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = _demoAnimationController.value;
    final xpGained = (progress * 25).round();
    final levelProgress = (progress * 100).clamp(0.0, 100.0);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Quest being completed animation
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.limeGreen.withValues(alpha: 0.3),
                  AppColors.emerald.withValues(alpha: 0.1),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.3 + (progress * 0.4)),
                  blurRadius: 30 + (progress * 20),
                  spreadRadius: 5 + (progress * 10),
                ),
              ],
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _demoAnimationController,
                builder: (context, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        progress > 0.3 ? Icons.check_circle : Icons.check_circle_outline,
                        size: 48 + (progress * 8),
                        color: AppColors.success.withValues(alpha: 0.5 + (progress * 0.5)),
                      ),
                      if (progress > 0.5) ...[
                        const SizedBox(height: 4),
                        Text(
                          '+$xpGained XP',
                          style: TextStyle(
                            fontSize: 14 + (progress * 4),
                            fontWeight: FontWeight.bold,
                            color: AppColors.xpGold.withValues(alpha: progress),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 40),
          Text(
            _demoCompleted ? 'Quest Complete!' : 'Completing Quest...',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (!_demoCompleted)
            Text(
              '"Morning workout" +$xpGained XP',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
              ),
            ),
          const SizedBox(height: 32),
          // XP progress bar
          Container(
            height: 12,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AnimatedBuilder(
                animation: _demoAnimationController,
                builder: (context, child) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _demoAnimationController.value.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.xpGold.withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${levelProgress.round()}% to Level 2',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),
          if (_demoCompleted) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.xpGold.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_upward, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Level Up!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNamePage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.levelPurple.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 64,
              color: AppColors.levelPurple,
            ),
          ),
          SizedBox(height: 48),
          Text(
            'What should we call you?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            'This will be your adventurer name.',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _nameController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Your name',
              hintStyle: TextStyle(
                fontWeight: FontWeight.normal,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthPage() {
    return AuthScreen(
      getDisplayName: () => _nameController.text,
      onSkip: () {
        // Skip to ready page
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  Widget _buildReadyPage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxHeight < 600;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: isSmallScreen ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: isSmallScreen ? 48 : 64,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 24 : 48),
                Text(
                  "You're all set!",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.forTextPrimary(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Create your first quest and start your journey. '
                  "Don't worry — we'll help you build great habits step by step.",
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.forTextSecondary(context),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isSmallScreen ? 16 : 32),
                if (!isSmallScreen) const SizedBox(height: 16),
                _buildFeatureRow(Icons.workspace_premium_rounded, 'Earn XP & level up'),
                _buildFeatureRow(Icons.local_fire_department_rounded, 'Build daily streaks'),
                _buildFeatureRow(Icons.emoji_events_rounded, 'Unlock achievements'),
                _buildFeatureRow(Icons.favorite_rounded, 'Boost your health'),
                _buildFeatureRow(Icons.shield_rounded, 'Track accountability'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFD4A400)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textWarmLight : AppColors.textWarmDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicators() {
    // Auth page (index 2) is full-screen, hide indicators there
    if (_currentPage == 2) return const SizedBox.shrink();

    final visiblePages = [0, 1, 3, 4]; // Skip indicators for auth page
    final currentIndex = visiblePages.indexOf(_currentPage);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(visiblePages.length, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == currentIndex ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: index == currentIndex
                ? AppColors.limeGreen
                : AppColors.textSecondary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildButtons() {
    // Auth page has its own buttons — hide the nav buttons there
    if (_currentPage == 2) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: const Text('Back'),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 16),
          Expanded(
            flex: _currentPage == 0 ? 1 : 1,
            child: ElevatedButton(
              onPressed: () {
                if (_currentPage == 1 && _nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your name'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                if (_currentPage < 4) {
                  // Moving to demo page - start animation
                  if (_currentPage == 1) {
                    _demoAnimationController.forward(from: 0);
                    setState(() => _demoCompleted = false);
                  }
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                } else {
                  _finishOnboarding();
                }
              },
              child: Text(_currentPage == 4 ? 'Start Questing!' : 'Next'),
            ),
          ),
        ],
      ),
    );
  }

  void _finishOnboarding() async {
    if (_nameController.text.isNotEmpty) {
      context.read<UserProvider>().updateDisplayName(_nameController.text);
    }
    final userProvider = context.read<UserProvider>();
    final habitProvider = context.read<HabitProvider>();
    await userProvider.completeOnboarding();
    await habitProvider.addSampleHabitsIfEmpty();
    await PremiumService().init();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    }
  }
}
