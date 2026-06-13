import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

/// Centralized route names — `context.goNamed(RouteName.premium)`.
class RouteName {
  RouteName._();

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

/// Convenience extension on `BuildContext` for push-by-name navigations.
/// Use `context.pushNamed(RouteName.premium)` instead of
/// `Navigator.push(context, MaterialPageRoute(builder: (_) => ...))`.
extension NavigationHelpers on BuildContext {
  void pushNamed(String name, {Object? extra}) {
    GoRouter.of(this).pushNamed(name, extra: extra);
  }
}

