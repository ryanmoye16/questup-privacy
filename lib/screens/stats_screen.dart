import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/achievements.dart';
import '../theme/colors.dart';
import '../widgets/stats/overview_card.dart';
import '../widgets/stats/resource_bar.dart';
import '../widgets/stats/weekly_chart.dart';
import '../widgets/stats/habit_breakdown.dart';
import '../widgets/stats/achievements_preview.dart';
import '../widgets/stats/productivity_insights.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  UserProvider? _userProvider;
  HabitProvider? _habitProvider;

  // Cached O(n) computations — computed once in _computeCachedData,
  // recomputed only when provider data changes.
  List<int> _weeklyChartData = List.filled(7, 0);
  int _weeklyChartMaxCount = 0;
  int _avgRate = 0;
  int _bestDayIndex = 0;
  int _longestStreak = 0;
  int _totalCompletions = 0;
  List<Achievement> _unlockedAchievements = [];
  int _dailyCount = 0;
  int _weeklyCount = 0;
  int _todosCount = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userProvider = context.read<UserProvider>();
    final habitProvider = context.read<HabitProvider>();

    if (_userProvider != userProvider) {
      _userProvider?.removeListener(_onDataChanged);
      _userProvider = userProvider;
      _userProvider!.addListener(_onDataChanged);
    }
    if (_habitProvider != habitProvider) {
      _habitProvider?.removeListener(_onDataChanged);
      _habitProvider = habitProvider;
      _habitProvider!.addListener(_onDataChanged);
    }

    _computeCachedData();
  }

  void _onDataChanged() {
    if (mounted) {
      _computeCachedData();
      setState(() {});
    }
  }

  void _computeCachedData() {
    final user = _userProvider!.user;
    final habitProvider = _habitProvider!;

    // Weekly chart data — O(habits × 7 × completionHistory)
    _computeWeeklyChartData(habitProvider);

    // Productivity insights
    _computeProductivityInsights(habitProvider);

    // Total completions
    _totalCompletions = habitProvider.getTotalCompletions();

    // Habit breakdown counts
    _dailyCount = habitProvider.dailyHabits.length;
    _weeklyCount = habitProvider.weeklyHabits.length;
    _todosCount = habitProvider.todos.length;

    // Achievements
    final allAchievements = AchievementDefinitions.all;
    _unlockedAchievements = allAchievements
        .where((a) => user.achievements.contains(a.id))
        .toList();
  }

  void _computeWeeklyChartData(HabitProvider provider) {
    final now = DateTime.now();
    final data = <int>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      int count = 0;
      for (final habit in provider.habits) {
        count += habit.completionHistory.where((c) =>
            c.year == day.year && c.month == day.month && c.day == day.day
        ).length;
      }
      data.add(count);
    }
    _weeklyChartData = data;
    _weeklyChartMaxCount = data.reduce((a, b) => a > b ? a : b);
  }

  void _computeProductivityInsights(HabitProvider provider) {
    final weekly = provider.getWeeklySummary();
    final completionRates = weekly.map((w) => w['rate'] as int).toList();
    _avgRate = completionRates.isEmpty ? 0 : completionRates.reduce((a, b) => a + b) ~/ completionRates.length;

    int bestDayIndex = 0;
    int bestDayValue = 0;
    for (int i = 0; i < completionRates.length; i++) {
      if (completionRates[i] > bestDayValue) {
        bestDayValue = completionRates[i];
        bestDayIndex = i;
      }
    }
    _bestDayIndex = bestDayIndex;

    _longestStreak = provider.getLongestStreak();
  }

  @override
  void dispose() {
    _userProvider?.removeListener(_onDataChanged);
    _habitProvider?.removeListener(_onDataChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // context.read (not watch) — no auto-subscription.
    // The widget rebuilds only when _onDataChanged fires setState.
    final user = context.read<UserProvider>().user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OverviewCard(user: user, totalCompletions: _totalCompletions),
              const SizedBox(height: 16),
              _buildProgressSection(context, user),
              const SizedBox(height: 16),
              WeeklyChart(data: _weeklyChartData, maxCount: _weeklyChartMaxCount),
              const SizedBox(height: 16),
              ProductivityInsights(
                avgRate: _avgRate,
                bestDayIndex: _bestDayIndex,
                longestStreak: _longestStreak,
                totalCompletions: _totalCompletions,
              ),
              const SizedBox(height: 16),
              HabitBreakdown(
                dailyCount: _dailyCount,
                weeklyCount: _weeklyCount,
                todosCount: _todosCount,
              ),
              const SizedBox(height: 16),
              AchievementsPreview(unlockedAchievements: _unlockedAchievements),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Level Progress',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.forTextPrimary(context),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: user.xpProgress / 100,
              minHeight: 12,
              backgroundColor: AppColors.limeGreen.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(AppColors.limeGreen),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${user.currentXp} / ${user.xpToNextLevel} XP',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.forTextSecondary(context),
                ),
              ),
              Text(
                '${user.xpProgress}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.limeGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ResourceBar(
                  label: 'Health',
                  current: user.health,
                  max: user.maxHealth,
                  color: AppColors.healthRed,
                  icon: const Icon(Icons.favorite, size: 16, color: AppColors.healthRed),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ResourceBar(
                  label: 'Mana',
                  current: user.mana,
                  max: user.maxMana,
                  color: AppColors.manaBlue,
                  icon: const Icon(Icons.water_drop, size: 16, color: AppColors.manaBlue),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
