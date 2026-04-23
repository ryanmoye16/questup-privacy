import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../services/insights_engine.dart';
import '../theme/colors.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final InsightsEngine _engine = InsightsEngine();
  List<HabitInsight> _insights = [];

  @override
  void initState() {
    super.initState();
    _loadInsights();
  }

  void _loadInsights() {
    final habits = context.read<HabitProvider>().habits;
    setState(() {
      _insights = _engine.generateInsights(habits);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Smart Insights'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInsights,
            tooltip: 'Refresh insights',
          ),
        ],
      ),
      body: _insights.isEmpty
          ? _buildEmptyState(isDark)
          : _buildInsightsList(isDark),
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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.limeGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.psychology,
                size: 64,
                color: AppColors.limeGreen,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Insights Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Complete more habits to unlock AI-powered insights about your patterns and streaks.',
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

  Widget _buildInsightsList(bool isDark) {
    // Sort by severity
    final sorted = List<HabitInsight>.from(_insights)
      ..sort((a, b) => b.severity.index.compareTo(a.severity.index));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCard(isDark),
        const SizedBox(height: 16),
        ...sorted.map((insight) => _buildInsightCard(isDark, insight)),
        const SizedBox(height: 16),
        _buildSmartTipsSection(isDark),
      ],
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
                  color: isDark ? Colors.white : AppColors.textPrimary,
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
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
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
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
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
                    color: isDark ? Colors.white : AppColors.textPrimary,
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
        Text(
          'Smart Tips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...tips.map((t) => _buildTipCard(isDark, t['habit']!, t['tip']!)),
      ],
    );
  }

  Widget _buildTipCard(bool isDark, String title, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.substring(0, 2), style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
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
                  message.substring(3), // Remove emoji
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
}
