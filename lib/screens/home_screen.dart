import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart';
import '../models/achievements.dart';
import '../models/season.dart';
import '../models/rewards.dart';
import '../models/boss.dart';
import '../theme/colors.dart';
import '../widgets/habit_card.dart';
import '../widgets/xp_bar.dart';
import '../widgets/streak_banner.dart';
import '../widgets/daily_progress_bar.dart';
import '../widgets/season_banner.dart';
import '../widgets/custom_icons.dart';
import '../screens/boss_quest_screen.dart';
import '../services/premium_service.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../services/celebration_service.dart';
import '../services/season_service.dart';
import 'add_habit_screen.dart';
import 'template_picker_screen.dart';
import 'pomodoro_screen.dart';
import 'season_screen.dart';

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
      // Check for missed habits and apply health damage
      _checkMissedHabits();
      setState(() {});
    }
  }

  void _checkMissedHabits() async {
    final habitProvider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isMounted = mounted;

    // ── Missed-habit damage (once per day) ──────────────────────────────
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final missedCount = habitProvider.getMissedDailyHabitsCount();
    if (missedCount > 0 && isMounted) {
      // Cooldown: only apply missed-habit damage once per day
      final lastDamageDate = userProvider.user.lastMissedHabitDamageDate;
      final alreadyDamagedToday = lastDamageDate != null &&
          DateTime(lastDamageDate.year, lastDamageDate.month, lastDamageDate.day)
              .isAtSameMomentAs(today);

      if (!alreadyDamagedToday) {
        // Apply health damage: 10 HP per missed habit, max 30 damage per day
        final damage = (missedCount * 10).clamp(0, 30);
        final deathResult = await userProvider.damage(damage);
        // Record that we've applied missed-habit damage today (persistent cooldown)
        await userProvider.setLastMissedHabitDamageDate(now);

        if (deathResult != null && mounted) {
          _showGameOverDialog(deathResult);
        }

        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    missedCount == 1
                        ? 'You missed 1 daily quest! -$damage HP'
                        : 'You missed $missedCount daily quests! -$damage HP',
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.healthRed,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }

    // ── Boss counter-damage (has its own cooldown) ──────────────────────
    if (mounted) {
      final bossResult = await userProvider.applyBossDamagePerTick();
      if (bossResult != null && mounted) {
        if (bossResult.healthLost > 0) {
          messenger.showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.sports_mma, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${bossResult.bossName} strikes back! -${bossResult.healthLost} HP',
                    ),
                  ),
                ],
              ),
              backgroundColor: AppColors.healthRed,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
        if (bossResult.deathResult != null && mounted) {
          _showGameOverDialog(bossResult.deathResult!);
        }
      }
    }
  }

  void _showGameOverDialog(DeathResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.sentiment_very_dissatisfied, color: AppColors.healthRed, size: 32),
            const SizedBox(width: 12),
            const Text('GAME OVER', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You have fallen! Here is your penalty:', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            _buildPenaltyRow(Icons.trending_down, 'XP Lost', '-${result.xpLost}'),
            _buildPenaltyRow(Icons.monetization_on, 'Gold Lost', '-${result.goldLost}'),
            _buildPenaltyRow(Icons.arrow_downward, 'Level', '${result.newLevel}'),
            if (result.streakLost > 0) _buildPenaltyRow(Icons.local_fire_department, 'Streak Lost', '${result.streakLost} days → 0'),
            if (result.bossWiped) _buildPenaltyRow(Icons.warning, 'Boss Progress', 'WIPED'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Rise Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildPenaltyRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.healthRed),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.healthRed)),
        ],
      ),
    );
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
            setState(() {});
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
                      _buildHeader(context),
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
                      _buildQuickStats(context),
                      const SizedBox(height: 16),
                      _buildBossHealthBar(context),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(right: 100),
                        child: const DailyProgressBar(),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: _buildSectionHeader('Today\'s Quests', context),
                ),
              ),
              Consumer<HabitProvider>(
                builder: (context, habitProvider, _) {
                  final habits = habitProvider.dailyHabits;
                  
                  if (habits.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _buildEmptyState(context),
                    );
                  }
                  
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 260), // Large space for FAB
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final habit = habits[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: HabitCard(
                              habit: habit,
                              isCompletedToday: habitProvider.isCompletedToday(habit.id),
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
              const SliverToBoxAdapter(
                child: SizedBox(height: 200), // Bottom padding for FAB
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textWarmSecondaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.displayName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textWarmDark,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              LevelStarIcon(size: 20, primaryColor: Colors.white),
              const SizedBox(width: 4),
              Text(
                'Lv.${user.level}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Hail, early riser';
    if (hour < 17) return 'Hail, brave adventurer';
    return 'Hail, champion of quests';
  }

  Widget _buildQuickStats(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final rate = habitProvider.getCompletionRate();
    final longestStreak = habitProvider.getTotalStreak();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: TrophyIcon(size: 26, primaryColor: AppColors.limeGreen),
            value: '$rate%',
            label: 'Today',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: StreakFireIcon(size: 26, primaryColor: AppColors.streakFire),
            value: '$longestStreak',
            label: 'Best Streak',
            color: AppColors.streakFire,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Consumer<PremiumService>(
            builder: (context, premium, child) {
              final atLimit = !premium.isPremium && habitProvider.isAtHabitLimit;
              return _buildStatCard(
                icon: Stack(
                  children: [
                    QuestIcon(size: 26, primaryColor: AppColors.cyan, accentColor: AppColors.levelPurple),
                    if (atLimit)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Icon(Icons.lock, size: 10, color: AppColors.textSecondary),
                      ),
                  ],
                ),
                value: '${habitProvider.activeHabitCount}',
                label: 'Active',
                color: AppColors.cyan,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required Widget icon,
    required String value,
    required String label,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? color.withValues(alpha: 0.15) : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? color.withValues(alpha: 0.4) : color.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const QuestIcon(size: 22, primaryColor: Color(0xFFFFD700), accentColor: Color(0xFF10B981)),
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
        TextButton(
          onPressed: () {},
          child: const Text('See All'),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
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
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Padding(
              padding: EdgeInsets.all(25),
              child: QuestIcon(size: 60),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD700),
                size: 18,
              ),
              const SizedBox(width: 12),
              const Text(
                'Your scroll awaits...',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFFFD700),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Begin your adventure by adding your first quest!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_circle_outline,
                  color: AppColors.textWarmDark,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Tap + New Quest to begin',
                  style: TextStyle(
                    color: AppColors.textWarmDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: "home_fab",
      onPressed: () => _showAddOptions(context),
      backgroundColor: AppColors.goldPrimary,
      foregroundColor: AppColors.textWarmDark,
      elevation: 8,
      icon: QuestIcon(size: 24, primaryColor: AppColors.textWarmDark, accentColor: AppColors.emerald),
      label: const Text(
        'New Quest',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Add New Quest',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              _buildOptionTile(
                icon: const QuestIcon(size: 28, primaryColor: Colors.white, accentColor: Colors.white),
                title: 'Create Custom Quest',
                subtitle: 'Design your own quest from scratch',
                color: AppColors.emerald,
                onTap: () {
                  final nav = Navigator.of(context);
                  nav.pop();
                  nav.push(
                    MaterialPageRoute(builder: (_) => const AddHabitScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildOptionTile(
                icon: const LevelStarIcon(size: 28),
                title: 'Choose Template',
                subtitle: 'Start with a proven habit template',
                color: AppColors.royalPurple,
                onTap: () async {
                  final nav = Navigator.of(context);
                  nav.pop(); // Close bottom sheet
                  final template = await nav.push(
                    MaterialPageRoute(builder: (_) => const TemplatePickerScreen()),
                  );
                  if (template != null) {
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => AddHabitScreen(template: template),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              _buildOptionTile(
                icon: const StreakFireIcon(size: 28),
                title: 'Pomodoro Timer',
                subtitle: 'Start a focus session',
                color: AppColors.fireRed,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PomodoroScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required Widget icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: color == AppColors.emerald
              ? AppColors.emeraldGradient
              : color == AppColors.royalPurple
                  ? AppColors.purpleGradient
                  : AppColors.fireGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: icon,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _completeHabit(BuildContext context, Habit habit) async {
    final habitProvider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();
    final soundService = SoundService();

    final previousLongest = habitProvider.getLongestStreak();
    final previousLevel = userProvider.user.level;
    final baseXp = await habitProvider.completeHabit(habit.id);

    // Apply pet XP bonus if user has an active pet
    final petBonus = userProvider.getPetXpBonus(baseXp);
    final totalXp = baseXp + petBonus;

    // Award gold based on habit priority
    final goldReward = switch (habit.priority) {
      HabitPriority.high => 3,
      HabitPriority.medium => 2,
      HabitPriority.low => 1,
    };
    await userProvider.addGold(goldReward);

    // Deal damage to active boss if one is active
    final bossDamage = await userProvider.damageActiveBoss();
    if (bossDamage != 0 && context.mounted) {
      if (bossDamage < 0) {
        // Boss was defeated - show victory
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Text('🏆', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Boss defeated! You earned bonus XP!',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.xpGold,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Show boss damage indicator
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Text('⚔️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '+$bossDamage damage to boss!',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.healthRed.withValues(alpha: 0.8),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }

    // Check for time-based achievements
    await userProvider.checkAndAwardTimeAchievements();

    // Add XP (with pet bonus) and check for level-up achievements
    await userProvider.addXp(totalXp);
    final newLevel = userProvider.user.level;
    soundService.playComplete();

    // Show celebration if leveled up
    if (newLevel > previousLevel && context.mounted) {
      CelebrationService.showLevelUp(context, newLevel);
    } else if (context.mounted) {
      // Show quest complete celebration with pet bonus info
      CelebrationService.showQuestComplete(context, xpEarned: totalXp, petBonus: petBonus);
    }
    
    // Update longest streak if needed
    final newLongest = habitProvider.getLongestStreak();
    if (newLongest > previousLongest) {
      await userProvider.updateLongestStreak(newLongest);
      
      // Check for streak milestone celebrations (7, 14, 30, 60, 90, 100 days)
      if ([7, 14, 30, 60, 90, 100].contains(newLongest) && context.mounted) {
        CelebrationService.showStreakMilestone(context, newLongest);
      }
      
      // Check if a new streak tier was earned
      final newTier = await userProvider.awardStreakTierIfEligible(newLongest);
      if (newTier != null && context.mounted) {
        final tier = StreakTier.values.firstWhere((t) => t.name == newTier);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(tier.emoji, style: const TextStyle(fontSize: 20, color: AppColors.textWarmDark)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Streak tier unlocked: ${tier.displayName}!',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textWarmDark),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.limeGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    
    // Increment quests completed
    await userProvider.incrementQuestsCompleted();

    // Check season achievements
    final season = SeasonDefinitions.currentSeason();
    final seasonCompletions = habitProvider.getSeasonCompletionCount(
        season.startDate, season.endDate);
    final newSeasonAchs =
        await userProvider.checkSeasonAchievements(seasonCompletions, season.id);
    for (final achId in newSeasonAchs) {
      final ach = AchievementDefinitions.getById(achId);
      if (ach != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(ach.icon, style: const TextStyle(fontSize: 20, color: AppColors.textWarmDark)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Season achievement: ${ach.name}!',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textWarmDark),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.limeGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    // Check perfect day achievements
    final allHabits = habitProvider.habits
        .where((h) => !h.isArchived && h.shouldShowToday())
        .toList();
    final completedToday =
        allHabits.where((h) => habitProvider.isCompletedToday(h.id)).length;
    final newPerfectAchs = await userProvider
        .checkPerfectDayAchievements(habitProvider.habits, completedToday);
    for (final achId in newPerfectAchs) {
      final ach = AchievementDefinitions.getById(achId);
      if (ach != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(ach.icon, style: const TextStyle(fontSize: 20, color: AppColors.textWarmDark)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Achievement unlocked: ${ach.name}!',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textWarmDark),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.limeGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    if (context.mounted) {
      // Show XP snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.star, color: AppColors.xpGold, size: 20),
              const SizedBox(width: 8),
              Text(
                '+$totalXp XP earned!',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColors.parchmentCardDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
      
      // Check if any new achievements were unlocked
      _checkAchievements(context, habitProvider, userProvider);
    }
  }

  void _openSeasonScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SeasonScreen(),
      ),
    );
  }

  void _checkAchievements(BuildContext context, HabitProvider habitProvider, UserProvider userProvider) {
    // This would check recent achievements and show popup
    // Implementation depends on tracking previously seen achievements
  }

  void _editHabit(BuildContext context, Habit habit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddHabitScreen(habit: habit),
      ),
    );
  }

  Widget _buildBossHealthBar(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final activeBossId = userProvider.user.bossProgress.activeBossId;
    if (activeBossId == null) return const SizedBox.shrink();

    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) return const SizedBox.shrink();

    final currentHealth = userProvider.user.bossProgress.bossCurrentHealth;
    final maxHealth = boss.maxHealth;
    final healthPercent = maxHealth > 0 ? (currentHealth / maxHealth).clamp(0.0, 1.0) : 0.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BossQuestScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.healthRed.withValues(alpha: 0.2),
              AppColors.healthRed.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sports_mma, color: AppColors.healthRed, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    boss.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${currentHealth.toInt()} / $maxHealth',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.healthRed,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: AppColors.healthRed, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: healthPercent,
                minHeight: 8,
                backgroundColor: AppColors.healthRed.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation(AppColors.healthRed),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '⚔️ Every quest deals damage!',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
                Text(
                  '🏆 ${boss.xpReward} XP  💰 ${boss.goldReward}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
