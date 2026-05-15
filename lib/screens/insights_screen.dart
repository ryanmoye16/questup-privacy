import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/habit_provider.dart';
import '../services/insights_engine.dart';
import '../services/prediction_engine.dart';
import '../services/premium_service.dart';
import '../theme/colors.dart';
import 'premium_screen.dart';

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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(premium.hasFeature('ai_insights') ? 'Oracle Insights' : 'Insights'),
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
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              ),
              tooltip: 'Unlock with Premium',
            ),
        ],
      ),
      body: !premium.hasFeature('ai_insights')
          ? _buildLockedState(isDark)
          : (_insights.isEmpty && _balance?.status == BalanceStatus.empty
              ? _buildEmptyState(isDark)
              : _buildInsightsList(isDark)),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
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
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: SvgPicture.asset(
                  'assets/svg/map_icon.svg',
                  colorFilter: ColorFilter.mode(
                    const Color(0xFFFFD700),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'The Tome Awaits',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Complete quests to unlock insights about your patterns and streaks.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _buildTipCard(isDark, '💡 Tip',
              'Complete at least 5 instances of a habit to start seeing patterns.'),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedState(bool isDark) {
    final habitProvider = context.read<HabitProvider>();
    final habits = habitProvider.habits.where((h) => !h.isArchived).toList();
    final todayCompleted = habits.where((h) => h.isCompletedToday()).length;
    final todayTotal = habits.length;
    final totalCompletions = habitProvider.getTotalCompletions();
    final longestStreak = habitProvider.getLongestStreak();
    final completionRate = habitProvider.getCompletionRate();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Today\'s Progress', isDark),
          const SizedBox(height: 12),
          _buildTodayProgressCard(isDark, todayCompleted, todayTotal),
          const SizedBox(height: 24),
          _buildSectionHeader('Your Stats', isDark),
          const SizedBox(height: 12),
          _buildFreeStatsRow(isDark, totalCompletions, longestStreak, completionRate),
          const SizedBox(height: 24),
          _buildSectionHeader('This Week', isDark),
          const SizedBox(height: 12),
          _buildWeeklyOverview(isDark, habitProvider),
          const SizedBox(height: 24),
          _buildPremiumUpsell(isDark),
        ],
      ),
    );
  }

  Widget _buildFreeStatsRow(bool isDark, int totalCompletions, int longestStreak, int rate) {
    return Row(
      children: [
        Expanded(child: _buildStatBox(isDark, 'Total Done', '$totalCompletions', Icons.check_circle, AppColors.limeGreen)),
        const SizedBox(width: 8),
        Expanded(child: _buildStatBox(isDark, 'Best Streak', '$longestStreak days', Icons.local_fire_department, AppColors.streakFire)),
        const SizedBox(width: 8),
        Expanded(child: _buildStatBox(isDark, 'Today', '$rate%', Icons.today, AppColors.cyan)),
      ],
    );
  }

  Widget _buildStatBox(bool isDark, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary)),
          Text(label, style: TextStyle(fontSize: 10, color: isDark ? Colors.white70 : AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTodayProgressCard(bool isDark, int completed, int total) {
    final percent = total > 0 ? ((completed / total) * 100).round() : 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.limeGreen.withValues(alpha: 0.15), AppColors.limeGreen.withValues(alpha: 0.05)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$completed / $total quests done today', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimary)),
              Text('$percent%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.limeGreen)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: total > 0 ? completed / total : 0, minHeight: 8,
              backgroundColor: AppColors.textSecondary.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(AppColors.limeGreen)),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyOverview(bool isDark, HabitProvider habitProvider) {
    final summary = habitProvider.getWeeklySummary();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (i) {
              final stats = i < summary.length ? summary[i] : {'total': 0, 'completed': 0};
              final total = stats['total'] ?? 0;
              final completed = stats['completed'] ?? 0;
              final done = total > 0 && completed == total;
              return Column(
                children: [
                  Text(days[i], style: TextStyle(fontSize: 10, color: isDark ? Colors.white70 : AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: done ? AppColors.limeGreen.withValues(alpha: 0.2) : (isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1)),
                      shape: BoxShape.circle,
                      border: done ? Border.all(color: AppColors.limeGreen) : null,
                    ),
                    child: Center(
                      child: done ? const Icon(Icons.check, size: 14, color: AppColors.limeGreen) : null,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumUpsell(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.levelPurple.withValues(alpha: 0.2), AppColors.levelPurple.withValues(alpha: 0.05)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.levelPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: AppColors.levelPurple, size: 24),
              const SizedBox(width: 8),
              Text('Deep AI Insights', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          Text('Get streak risk forecasts, your Early Bird/Night Owl pattern, habit group correlations, smart tips, and weekly XP predictions — all on-device and private.', style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : AppColors.textSecondary)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PremiumScreen())),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.levelPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Unlock with Premium', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsList(bool isDark) {
    final sorted = List<HabitInsight>.from(_insights)
      ..sort((a, b) => b.severity.index.compareTo(a.severity.index));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCard(isDark),
        const SizedBox(height: 16),
        if (_balance != null) _buildBalanceCard(isDark),
        const SizedBox(height: 16),
        if (_streakRisks.isNotEmpty) ...[
          _buildSectionHeader('Streak Forecast', isDark),
          const SizedBox(height: 12),
          ..._streakRisks.take(5).map((p) => _buildStreakRiskCard(isDark, p)),
          const SizedBox(height: 16),
        ],
        if (sorted.isNotEmpty) ...[
          _buildSectionHeader('AI Insights', isDark),
          const SizedBox(height: 12),
          ...sorted.map((insight) => _buildInsightCard(isDark, insight)),
          const SizedBox(height: 16),
        ],
        _buildSmartTipsSection(isDark),
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSummaryCard(bool isDark) {
    final highRisk = _insights.where((i) => i.severity == InsightSeverity.high).length;
    final mediumRisk = _insights.where((i) => i.severity == InsightSeverity.medium).length;
    final totalInsights = _insights.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.levelPurple.withValues(alpha: 0.3), AppColors.levelPurple.withValues(alpha: 0.1)]
              : [AppColors.levelPurple.withValues(alpha: 0.1), AppColors.levelPurple.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.levelPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: AppColors.levelPurple, size: 24),
              const SizedBox(width: 8),
              Text(
                'AI Insights Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(
                icon: Icons.warning,
                value: '$highRisk',
                label: 'High Risk',
                color: AppColors.healthRed,
                isHighlight: highRisk > 0,
              ),
              _buildSummaryItem(
                icon: Icons.info,
                value: '$mediumRisk',
                label: 'Medium',
                color: AppColors.warning,
              ),
              _buildSummaryItem(
                icon: Icons.lightbulb,
                value: '$totalInsights',
                label: 'Total',
                color: AppColors.limeGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    bool isHighlight = false,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isHighlight ? color.withValues(alpha: 0.2) : color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: isHighlight ? Border.all(color: color, width: 2) : null,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isHighlight ? color : AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(bool isDark) {
    Color statusColor;
    IconData statusIcon;

    switch (_balance!.status) {
      case BalanceStatus.good:
        statusColor = AppColors.limeGreen;
        statusIcon = Icons.check_circle;
        break;
      case BalanceStatus.tooEasy:
        statusColor = AppColors.warning;
        statusIcon = Icons.trending_up;
        break;
      case BalanceStatus.tooHard:
        statusColor = AppColors.healthRed;
        statusIcon = Icons.trending_down;
        break;
      case BalanceStatus.tooMany:
        statusColor = AppColors.levelPurple;
        statusIcon = Icons.format_list_numbered;
        break;
      case BalanceStatus.empty:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _balance!.message,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
                if (_balance!.suggestion != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _balance!.suggestion!,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakRiskCard(bool isDark, StreakPrediction pred) {
    Color riskColor;
    switch (pred.riskLabel) {
      case 'Critical':
        riskColor = AppColors.healthRed;
        break;
      case 'High':
        riskColor = AppColors.warning;
        break;
      case 'Medium':
        riskColor = AppColors.levelPurple;
        break;
      default:
        riskColor = AppColors.limeGreen;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_fire_department, color: riskColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pred.dayName} - ${pred.streakAtRisk}-day streak at risk',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${(pred.breakProbability * 100).round()}% break chance${pred.isWeekend ? ' (weekend)' : ''}',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              pred.riskLabel,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: riskColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(bool isDark, HabitInsight insight) {
    Color severityColor;
    IconData severityIcon;

    switch (insight.severity) {
      case InsightSeverity.high:
        severityColor = AppColors.healthRed;
        severityIcon = Icons.warning;
        break;
      case InsightSeverity.medium:
        severityColor = AppColors.warning;
        severityIcon = Icons.info;
        break;
      case InsightSeverity.low:
        severityColor = AppColors.limeGreen;
        severityIcon = Icons.check_circle;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: severityColor.withValues(alpha: 0.3),
          width: insight.severity == InsightSeverity.high ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: severityColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(severityIcon, color: severityColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.habitName ?? 'General',
                  style: TextStyle(
                    fontSize: 12,
                    color: severityColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.message,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartTipsSection(bool isDark) {
    final habits = context.read<HabitProvider>().dailyHabits;
    final tips = <Map<String, String>>[];

    for (final habit in habits) {
      final tip = _engine.getSmartTip(habit);
      if (tip != null) {
        tips.add({'habit': habit.name, 'tip': tip});
      }
    }

    if (tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Smart Tips', isDark),
        const SizedBox(height: 12),
        ...tips.map((t) => _buildTipCard(isDark, t['habit']!, t['tip']!)),
      ],
    );
  }

  Widget _buildTipCard(bool isDark, String title, String message) {
    // Extract emoji prefix (handles multi-char emoji properly)
    final emojiEnd = _getEmojiEndIndex(message);
    final emoji = message.substring(0, emojiEnd).trim();
    final rest = message.substring(emojiEnd).trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (emoji.isNotEmpty) ...[
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.limeGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rest,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getEmojiEndIndex(String text) {
    // Find where the emoji prefix ends and text begins
    // Emoji are Unicode categories So (Symbol, other) or similar
    // Simple approach: scan until we hit a non-emoji char (letters, numbers, punctuation)
    int end = 0;
    for (int i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      // If it's a regular letter, number, or common punctuation, stop
      if ((c >= 0x0041 && c <= 0x005A) || // A-Z
          (c >= 0x0061 && c <= 0x007A) || // a-z
          (c >= 0x0030 && c <= 0x0039) || // 0-9
          c == 0x0020 || // space
          c == 0x0027 || // apostrophe
          c == 0x0022) { // quote
        break;
      }
      end = i + 1;
    }
    return end;
  }
}
