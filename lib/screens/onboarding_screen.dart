import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../main_navigation.dart';
import '../services/premium_service.dart';
import '../services/snackbar_service.dart';
import '../widgets/onboarding/welcome_page.dart';
import '../widgets/onboarding/name_page.dart';
import '../widgets/onboarding/auth_page.dart';
import '../widgets/onboarding/demo_page.dart';
import '../widgets/onboarding/ready_page.dart';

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
                  const WelcomePage(),
                  NamePage(controller: _nameController),
                  AuthPage(
                    getDisplayName: () => _nameController.text,
                    onSkip: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
                  DemoPage(
                    animationController: _demoAnimationController,
                    demoCompleted: _demoCompleted,
                  ),
                  const ReadyPage(),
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
                  SnackBars.error(context, 'Please enter your name');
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
