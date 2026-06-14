import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/user_provider.dart';
import 'screens/achievements_screen.dart';
import 'screens/boss_quest_screen.dart';
import 'screens/pet_screen.dart';
import 'screens/premium_screen.dart';
import 'screens/season_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/template_picker_screen.dart';
import 'screens/export_screen.dart';
import 'screens/onboarding_screen.dart';
import 'main_navigation.dart';

/// Centralized route names — `context.goNamed(RouteName.premium)`.
class RouteName {
  RouteName._();

  static const home = 'home';
  static const premium = 'premium';
  static const settings = 'settings';
  static const shop = 'shop';
  static const inventory = 'inventory';
  static const pets = 'pets';
  static const bossQuest = 'bossQuest';
  static const pomodoro = 'pomodoro';
  static const templatePicker = 'templatePicker';
  static const achievements = 'achievements';
  static const season = 'season';
  static const export = 'export';
}

/// The app's route table. Parameterised screens (e.g. AddHabitScreen
/// with a `habit:` argument) still use `Navigator.push` with
/// `MaterialPageRoute` because the go_router migration is incremental —
/// the route table covers the simple no-argument navigations.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: RouteName.home,
      builder: (_, __) => const _HomeRoute(),
    ),
    GoRoute(
      path: '/premium',
      name: RouteName.premium,
      builder: (_, __) => const PremiumScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: RouteName.settings,
      builder: (_, __) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/shop',
      name: RouteName.shop,
      builder: (_, __) => const ShopScreen(),
    ),
    GoRoute(
      path: '/inventory',
      name: RouteName.inventory,
      builder: (_, __) => const InventoryScreen(),
    ),
    GoRoute(
      path: '/pets',
      name: RouteName.pets,
      builder: (_, __) => const PetScreen(),
    ),
    GoRoute(
      path: '/boss-quest',
      name: RouteName.bossQuest,
      builder: (_, __) => const BossQuestScreen(),
    ),
    GoRoute(
      path: '/pomodoro',
      name: RouteName.pomodoro,
      builder: (_, __) => const PomodoroScreen(),
    ),
    GoRoute(
      path: '/template-picker',
      name: RouteName.templatePicker,
      builder: (_, __) => const TemplatePickerScreen(),
    ),
    GoRoute(
      path: '/achievements',
      name: RouteName.achievements,
      builder: (_, __) => const AchievementsScreen(),
    ),
    GoRoute(
      path: '/season',
      name: RouteName.season,
      builder: (_, __) => const SeasonScreen(),
    ),
    GoRoute(
      path: '/export',
      name: RouteName.export,
      builder: (_, __) => const ExportScreen(),
    ),
  ],
);

/// Decides whether to show the onboarding flow or the main app based
/// on whether the user has finished onboarding. Re-evaluates whenever
/// the user provider notifies (e.g. after the user completes
/// onboarding in the same session).
class _HomeRoute extends StatelessWidget {
  const _HomeRoute();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    return user.hasCompletedOnboarding
        ? const MainNavigation()
        : const OnboardingScreen();
  }
}

/// Convenience extension on `BuildContext` for push-by-name navigations.
/// `context.pushNamed(RouteName.premium)` is a thin wrapper around
/// `GoRouter.maybeOf(context).pushNamed(name)`. Using `maybeOf` (the
/// nullable variant) rather than `GoRouter.of` means a missing router
/// scope is a silent no-op rather than a thrown FlutterError. Callers
/// can detect the failure and fall back to `Navigator.push` if needed.
extension NavigationHelpers on BuildContext {
  void pushNamed(String name, {Object? extra}) {
    final router = GoRouter.maybeOf(this);
    router?.pushNamed(name, extra: extra);
  }
}

