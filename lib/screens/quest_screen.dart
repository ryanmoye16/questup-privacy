import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';
import '../widgets/habit_card.dart';
import '../services/celebration_service.dart';
import 'add_habit_screen.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Quest Board'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.limeGreen,
          labelColor: AppColors.limeGreen,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'To-Do'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHabitList(HabitType.daily),
          _buildHabitList(HabitType.weekly),
          _buildHabitList(HabitType.todo),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "fab",
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddHabitScreen()),
        ),
        backgroundColor: AppColors.limeGreen,
        child: const Icon(Icons.add, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildHabitList(HabitType type) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        List<Habit> habits;
        switch (type) {
          case HabitType.daily:
            habits = provider.dailyHabits;
            break;
          case HabitType.weekly:
            habits = provider.weeklyHabits;
            break;
          case HabitType.todo:
            habits = provider.todos;
            break;
        }

        if (habits.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No ${type.name} quests',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: habits.length,
          itemBuilder: (context, index) {
            final habit = habits[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HabitCard(
                habit: habit,
                isCompletedToday: provider.isCompletedToday(habit.id),
                onComplete: () => _completeHabit(context, habit),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddHabitScreen(habit: habit),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _completeHabit(BuildContext context, Habit habit) async {
    final provider = context.read<HabitProvider>();
    final userProvider = context.read<UserProvider>();
    final previousLongest = provider.getLongestStreak();
    final previousLevel = userProvider.user.level;
    final xp = await provider.completeHabit(habit.id);
    await userProvider.addXp(xp);
    await userProvider.checkAndAwardTimeAchievements();
    final newLevel = userProvider.user.level;
    final newLongest = provider.getLongestStreak();

    if (newLongest > previousLongest) {
      await userProvider.updateLongestStreak(newLongest);
      await userProvider.awardStreakTierIfEligible(newLongest);
    }

    if (context.mounted) {
      if (newLevel > previousLevel) {
        CelebrationService.showLevelUp(context, newLevel);
      } else {
        CelebrationService.showQuestComplete(context, xpEarned: xp);
      }
    }
  }
}
