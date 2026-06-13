import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/achievements.dart';
import '../theme/colors.dart';
import '../widgets/icons/icons.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final habitProvider = context.watch<HabitProvider>();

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
              _buildOverviewCard(context, user, habitProvider),
              const SizedBox(height: 16),
              _buildProgressSection(context, user),
              const SizedBox(height: 16),
              _buildWeeklyChart(context, habitProvider),
              const SizedBox(height: 16),
              _buildProductivityInsights(context, habitProvider),
              const SizedBox(height: 16),
              _buildHabitBreakdown(context, habitProvider),
              const SizedBox(height: 16),
              _buildAchievementsPreview(context, user),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, user, HabitProvider habitProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalCompletions = habitProvider.getTotalCompletions();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.purple.shade900, Colors.purple.shade700]
              : [AppColors.levelPurple, AppColors.levelPurple.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level ${user.level}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${user.totalXpEarned} Total XP Earned',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const TrophyIcon(size: 32),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(context, 'Quests', '${user.totalQuestsCompleted}', const QuestIcon(size: 24, primaryColor: Colors.white)),
              _buildStatItem(context, 'Streak', '${user.longestStreak}', const StreakFireIcon(size: 24)),
              _buildStatItem(context, 'Completed', '$totalCompletions', const CheckCompleteIcon(size: 24)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, Widget icon) {
    return Column(
      children: [
        icon,
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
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
                child: _buildResourceBar(
                  context,
                  'Health',
                  user.health,
                  user.maxHealth,
                  AppColors.healthRed,
                  const Icon(Icons.favorite, size: 16, color: AppColors.healthRed),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildResourceBar(
                  context,
                  'Mana',
                  user.mana,
                  user.maxMana,
                  AppColors.manaBlue,
                  const Icon(Icons.water_drop, size: 16, color: AppColors.manaBlue),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResourceBar(BuildContext context, String label, int current, int max, Color color, Widget icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: current / max,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$current / $max',
          style: TextStyle(fontSize: 11, color: AppColors.forTextSecondary(context)),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(BuildContext context, HabitProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    // Get completions for each day of the week
    final weeklyData = <int>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      int count = 0;
      for (final habit in provider.habits) {
        count += habit.completionHistory.where((c) =>
            c.year == day.year && c.month == day.month && c.day == day.day
        ).length;
      }
      weeklyData.add(count);
    }
    
    final maxCount = weeklyData.reduce((a, b) => a > b ? a : b);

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
            'This Week',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.forTextPrimary(context),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 55,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final isToday = index == 6;
                final value = weeklyData[index];
                final heightFraction = maxCount > 0 ? value / maxCount : 0.0;
                
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (value > 0)
                      Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: isToday ? AppColors.limeGreen : AppColors.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 2),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 24,
                      height: (20 * heightFraction).clamp(4.0, 20.0),
                      decoration: BoxDecoration(
                        gradient: isToday
                            ? AppColors.primaryGradient
                            : LinearGradient(
                                colors: [
                                  AppColors.limeGreen.withValues(alpha: 0.5),
                                  AppColors.limeGreen.withValues(alpha: 0.3),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weekDays[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? AppColors.limeGreen : AppColors.textSecondary,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitBreakdown(BuildContext context, HabitProvider provider) {
    final daily = provider.dailyHabits.length;
    final weekly = provider.weeklyHabits.length;
    final todos = provider.todos.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = daily + weekly + todos;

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
            'Habit Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.forTextPrimary(context),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildBreakdownItem(context, 'Daily', daily, AppColors.limeGreen, total),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBreakdownItem(context, 'Weekly', weekly, AppColors.cyan, total),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBreakdownItem(context, 'To-Do', todos, AppColors.levelPurple, total),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(BuildContext context, String label, int count, Color color, int total) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.forTextSecondary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$percentage%',
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsPreview(BuildContext context, user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allAchievements = AchievementDefinitions.all;
    final unlocked = allAchievements
        .where((a) => user.achievements.contains(a.id))
        .toList();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievements',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.forTextPrimary(context),
                ),
              ),
              Text(
                '${unlocked.length} unlocked',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.forTextSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (unlocked.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 48,
                      color: AppColors.forTextSecondary(context).withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Complete quests to earn achievements!',
                      style: TextStyle(color: AppColors.forTextSecondary(context)),
                    ),
                  ],
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: unlocked.take(8).map((a) => _buildAchievementBadge(a)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(Achievement achievement) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.xpGold, AppColors.xpGold.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(achievement.icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            achievement.name,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textWarmDark,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildProductivityInsights(BuildContext context, HabitProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Calculate insights from habit data
    final weekly = provider.getWeeklySummary();
    final completionRates = weekly.map((w) => w['rate'] as int).toList();
    final avgRate = completionRates.isEmpty ? 0 : completionRates.reduce((a, b) => a + b) ~/ completionRates.length;
    
    // Best day
    int bestDayIndex = 0;
    int bestDayValue = 0;
    for (int i = 0; i < completionRates.length; i++) {
      if (completionRates[i] > bestDayValue) {
        bestDayValue = completionRates[i];
        bestDayIndex = i;
      }
    }
    const dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    
    // Current streaks
    final longestStreak = provider.getLongestStreak();
    final totalCompletions = provider.getTotalCompletions();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.limeGreen.withValues(alpha: 0.15), AppColors.limeGreen.withValues(alpha: 0.05)]
              : [AppColors.limeGreen.withValues(alpha: 0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, color: AppColors.limeGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Productivity Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.forTextPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.calendar_today,
                  value: '$avgRate%',
                  label: 'Avg. Completion',
                  color: _getInsightColor(avgRate),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.star,
                  value: dayNames[bestDayIndex],
                  label: 'Most Productive',
                  color: AppColors.xpGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.local_fire_department,
                  value: '$longestStreak days',
                  label: 'Best Streak',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.check_circle,
                  value: '$totalCompletions',
                  label: 'All-Time Done',
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem({
    required BuildContext context,
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.forTextSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getInsightColor(int rate) {
    if (rate >= 80) return AppColors.limeGreen;
    if (rate >= 50) return AppColors.xpGold;
    if (rate >= 25) return Colors.orange;
    return AppColors.healthRed;
  }
}
