import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../services/celebration_service.dart';
import '../services/notification_service.dart';
import '../services/snackbar_service.dart';
import '../services/sound_service.dart';
import '../theme/colors.dart';
import '../usecases/habit_completion_usecase.dart';
import '../usecases/missed_habits_usecase.dart';
import '../utils/haptics.dart';
import '../widgets/icons/icons.dart';
import '../widgets/daily_progress_bar.dart';
import '../widgets/habit_card.dart';
import '../widgets/home/add_quest_sheet.dart';
import '../widgets/home/boss_health_bar.dart';
import '../widgets/home/empty_quests_state.dart';
import '../widgets/home/game_over_dialog.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/quick_stats_row.dart';
import '../widgets/season_banner.dart';
import '../widgets/streak_banner.dart';
import '../widgets/xp_bar.dart';
import '../router.dart';
import '../services/season_service.dart';
import 'add_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _notifRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestNotificationPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkMissedHabits();
    }
  }

  Future<void> _checkMissedHabits() async {
    final habitProvider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();
    final useCase = MissedHabitsUseCase(
      habitProvider: habitProvider,
      userProvider: userProvider,
    );

    final result = await useCase.run();
    if (!mounted) return;

    if (result.didDamage) {
      SnackBars.damageTaken(
        context,
        result.damageApplied,
        reason: 'You missed a daily quest!',
      );
    }
    if (result.bossHitBack) {
      SnackBars.bossCounterAttack(
        context,
        result.bossCounterAttack!.bossName,
        result.bossCounterAttack!.healthLost,
      );
    }
    if (result.deathResult != null) {
      await GameOverDialog.show(context, result.deathResult!);
    }
  }

  Future<void> _requestNotificationPermissions() async {
    if (_notifRequested) return;
    _notifRequested = true;
    await NotificationService().requestPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            Haptics.tap();
            await _checkMissedHabits();
          },
          color: AppColors.success,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeHeader(),
                      const SizedBox(height: 20),
                      const XpBar(),
                      const SizedBox(height: 16),
                      const StreakBanner(),
                      const SizedBox(height: 12),
                      Consumer<SeasonService>(
                        builder: (context, seasonService, _) {
                          final season = seasonService.currentSeasonDefinition;
                          return SeasonBanner(
                            season: season,
                            onTap: () => _openSeasonScreen(context),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      const QuickStatsRow(),
                      const SizedBox(height: 16),
                      const BossHealthBar(),
                      const SizedBox(height: 16),
                      const Padding(
                        padding: EdgeInsets.only(right: 100),
                        child: DailyProgressBar(),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: _buildSectionHeader("Today's Quests", context),
                ),
              ),
              Consumer<HabitProvider>(
                builder: (context, habitProvider, _) {
                  final habits = habitProvider.dailyHabits;

                  if (habits.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: EmptyQuestsState(),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 260),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final habit = habits[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: HabitCard(
                              habit: habit,
                              isCompletedToday:
                                  habitProvider.isCompletedToday(habit.id),
                              onComplete: () => _completeHabit(context, habit),
                              onTap: () => _editHabit(context, habit),
                            ),
                          );
                        },
                        childCount: habits.length,
                      ),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 200)),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const QuestIcon(
              size: 22,
              primaryColor: AppColors.goldPure,
              accentColor: AppColors.emerald,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
          ],
        ),
        // "See All" is intentionally hidden when the section is a
        // single-line header with no underlying list to expand into.
        // Keeping a no-op TextButton here would just be dead code.
      ],
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'home_fab',
      onPressed: () => AddQuestSheet.show(context),
      backgroundColor: AppColors.goldPrimary,
      foregroundColor: AppColors.textWarmDark,
      elevation: 8,
      icon: QuestIcon(
        size: 24,
        primaryColor: AppColors.textWarmDark,
        accentColor: AppColors.emerald,
      ),
      label: const Text(
        'New Quest',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  void _openSeasonScreen(BuildContext context) {
    context.pushNamed(RouteName.season);
  }

  void _editHabit(BuildContext context, Habit habit) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddHabitScreen(habit: habit)),
    );
  }

  Future<void> _completeHabit(BuildContext context, Habit habit) async {
    final habitProvider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();
    final useCase = HabitCompletionUseCase(
      habitProvider: habitProvider,
      userProvider: userProvider,
    );

    final result = await useCase.complete(habit);

    SoundService().playComplete();
    if (!context.mounted) return;

    if (result.hasBossUpdate) {
      if (result.bossDefeated) {
        Haptics.heavy();
        SoundService().playAchievement();
        SnackBars.bossDefeated(context);
      } else {
        Haptics.success();
        SnackBars.bossDamageDealt(context, result.bossDamageDealt);
      }
    }
    if (result.newStreakTier != null) {
      SnackBars.streakTierUnlocked(context, result.newStreakTier!);
    }
    for (final ach in result.newSeasonAchievements) {
      SoundService().playAchievement();
      SnackBars.seasonAchievementUnlocked(context, ach);
    }
    for (final ach in result.newPerfectDayAchievements) {
      SoundService().playAchievement();
      SnackBars.achievementUnlocked(context, ach);
    }
    if (result.earnedXp) {
      Haptics.success();
      SoundService().playCoinEarn();
      SnackBars.xpEarned(context, result.totalXp);
    } else {
      Haptics.tap();
    }

    if (result.leveledUp) {
      Haptics.heavy();
      SoundService().playLevelUp();
      CelebrationService.showLevelUp(context, result.newLevel);
    } else if (result.earnedXp) {
      CelebrationService.showQuestComplete(
        context,
        xpEarned: result.totalXp,
        petBonus: result.petBonus,
      );
    }

    if (result.newStreakMilestone) {
      Haptics.heavy();
      SoundService().playQuestComplete();
      CelebrationService.showStreakMilestone(context, result.newLongestStreak);
    }
  }
}
