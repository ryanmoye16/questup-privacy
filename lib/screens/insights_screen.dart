import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../services/insights_engine.dart';
import '../services/prediction_engine.dart';
import '../router.dart';
import '../services/premium_service.dart';
import '../widgets/insights/locked_insights_view.dart';
import '../widgets/insights/insight_cards.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final InsightsEngine _engine = InsightsEngine();
  final PredictionEngine _predictor = PredictionEngine();
  List<HabitInsight> _insights = [];
  HabitBalanceSuggestion? _balance;
  List<StreakPrediction> _streakRisks = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  void _loadAll() {
    if (!mounted) return;
    final habits = context.read<HabitProvider>().habits;
    setState(() {
      _insights = _engine.generateInsights(habits);
      _balance = _predictor.getHabitBalanceSuggestion(habits);
      _streakRisks = [];
      for (final h in habits) {
        if (h.streak > 3) {
          _streakRisks.addAll(_predictor.predictStreakRisk(h).take(3));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habitProvider = context.read<HabitProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title:
            Text(premium.hasFeature('ai_insights') ? 'Oracle Insights' : 'Insights'),
        actions: [
          if (premium.hasFeature('ai_insights'))
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadAll,
              tooltip: 'Refresh insights',
            )
          else
            IconButton(
              icon: const Icon(Icons.lock),
              onPressed: () => context.pushNamed(RouteName.premium),
              tooltip: 'Unlock with Premium',
            ),
        ],
      ),
      body: !premium.hasFeature('ai_insights')
          ? _buildLockedState(isDark, habitProvider)
          : (_insights.isEmpty && _balance?.status == BalanceStatus.empty
              ? EmptyInsightsView(isDark: isDark)
              : _buildPremiumInsights(isDark)),
    );
  }

  Widget _buildLockedState(bool isDark, HabitProvider habitProvider) {
    final habits = habitProvider.habits.where((h) => !h.isArchived).toList();
    final todayCompleted = habits.where((h) => h.isCompletedToday()).length;
    final todayTotal = habits.length;
    final totalCompletions = habitProvider.getTotalCompletions();
    final longestStreak = habitProvider.getLongestStreak();
    final completionRate = habitProvider.getCompletionRate();
    final weeklySummary = habitProvider.getWeeklySummary();

    return LockedInsightsView(
      isDark: isDark,
      todayCompleted: todayCompleted,
      todayTotal: todayTotal,
      totalCompletions: totalCompletions,
      longestStreak: longestStreak,
      completionRate: completionRate,
      weeklySummary: weeklySummary,
      onUpgradeTap: () => context.pushNamed(RouteName.premium),
    );
  }

  Widget _buildPremiumInsights(bool isDark) {
    final tips = <Map<String, String>>[];
    for (final habit in context.read<HabitProvider>().dailyHabits) {
      final tip = _engine.getSmartTip(habit);
      if (tip != null) {
        tips.add({'habit': habit.name, 'tip': tip});
      }
    }

    return InsightsListView(
      insights: _insights,
      balance: _balance,
      streakRisks: _streakRisks,
      engine: _engine,
      tips: tips,
    );
  }
}
