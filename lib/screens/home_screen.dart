import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';
import '../widgets/habit_card.dart';
import '../widgets/xp_bar.dart';
import '../widgets/streak_banner.dart';
import '../widgets/achievement_popup.dart';
import '../widgets/pomodoro_widget.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../services/share_service.dart';
import 'add_habit_screen.dart';
import 'template_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _notifRequested = false;
  bool _showPomodoro = false;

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
      setState(() {});
    }
  }

  Future<void> _requestNotificationPermissions() async {
    if (_notifRequested) return;
    _notifRequested = true;

    try {
      final notificationService = NotificationService();
      await notificationService.requestPermissions();
    } catch (e) {
      debugPrint('Notification permission error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;
    final habitsForToday = habitProvider.habitsForToday;
    final completionRate = habitProvider.getCompletionRate();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              title: Row(
                children: [
                  Text(
                    'QuestUp',
                    style: TextStyle(
                      color: AppColors.limeGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  const Spacer(),
                  // Pomodoro toggle
                  IconButton(
                    icon: Icon(
                      _showPomodoro ? Icons.timer : Icons.timer_outlined,
                      color: _showPomodoro ? AppColors.limeGreen : null,
                    ),
                    onPressed: () => setState(() => _showPomodoro = !_showPomodoro),
                    tooltip: 'Pomodoro Timer',
                  ),
                ],
              ),
            ),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // XP Bar
                  XpBar(user: user),
                  const SizedBox(height: 12),

                  // Streak Banner
                  StreakBanner(streak: habitProvider.getTotalStreak()),
                  const SizedBox(height: 16),

                  // Pomodoro Widget (collapsible)
                  if (_showPomodoro) ...[
                    const PomodoroWidget(),
                    const SizedBox(height: 16),
                  ],

                  // Today's Progress
                  _buildProgressCard(completionRate, habitsForToday.length),
                  const SizedBox(height: 16),

                  // Habits Section
                  _buildHabitsSection(habitProvider, habitsForToday),

                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(int rate, int totalHabits) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.purple.shade900.withOpacity(0.5), Colors.purple.shade700.withOpacity(0.3)]
              : [AppColors.levelPurple.withOpacity(0.1), AppColors.levelPurple.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.levelPurple.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Progress',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$rate%',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: _getProgressColor(rate),
                  ),
                ),
                Text(
                  '$totalHabits habits scheduled',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  value: rate / 100,
                  strokeWidth: 6,
                  backgroundColor: AppColors.textSecondary.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation(_getProgressColor(rate)),
                ),
              ),
              Icon(
                rate >= 100 ? Icons.check_circle : Icons.schedule,
                color: _getProgressColor(rate),
                size: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(int rate) {
    if (rate >= 80) return AppColors.limeGreen;
    if (rate >= 50) return AppColors.xpGold;
    if (rate >= 25) return Colors.orange;
    return AppColors.healthRed;
  }

  Widget _buildHabitsSection(HabitProvider provider, List<Habit> habits) {
    if (habits.isEmpty) {
      return _buildEmptyState();
    }

    final incompleteHabits = habits.where((h) => !provider.isCompletedToday(h.id)).toList();
    final completedHabits = habits.where((h) => provider.isCompletedToday(h.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (incompleteHabits.isNotEmpty) ...[
          Text(
            'To Do Today (${incompleteHabits.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...incompleteHabits.map((habit) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HabitCard(
              habit: habit,
              onComplete: () => _completeHabit(habit.id),
              onTap: () => _editHabit(habit),
            ),
          )),
        ],

        if (completedHabits.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Completed (${completedHabits.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...completedHabits.map((habit) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: 0.6,
              child: HabitCard(
                habit: habit,
                onComplete: null,
                onTap: () => _editHabit(habit),
              ),
            ),
          )),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textSecondary.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 64,
            color: AppColors.limeGreen.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits for today',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a habit to start your quest!',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addHabit,
            icon: const Icon(Icons.add),
            label: const Text('Add Habit'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.limeGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _completeHabit(String habitId) async {
    final habitProvider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();

    final xpGained = await habitProvider.completeHabit(habitId);
    if (xpGained > 0) {
      await userProvider.addXp(xpGained);
      _showCompletionFeedback(xpGained);
    }
  }

  void _showCompletionFeedback(int xp) {
    final userProvider = context.read<UserProvider>();
    final levelUp = userProvider.checkLevelUp();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.star, color: AppColors.xpGold),
            const SizedBox(width: 8),
            Text('+$xp XP' + (levelUp ? ' 🎉 LEVEL UP!' : '')),
          ],
        ),
        backgroundColor: AppColors.levelPurple,
        duration: Duration(milliseconds: 1500 + (levelUp ? 1000 : 0)),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (levelUp) {
      showDialog(
        context: context,
        builder: (context) => AchievementPopup(
          title: 'Level Up!',
          message: 'You reached level ${userProvider.user.level}!',
          icon: Icons.arrow_upward,
        ),
      );
    }
  }

  void _addHabit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddHabitScreen()),
    );
  }

  void _editHabit(Habit habit) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddHabitScreen(habit: habit)),
    );
  }
}
