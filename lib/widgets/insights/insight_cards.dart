import 'package:flutter/material.dart';
import '../../services/insights_engine.dart';
import '../../services/prediction_engine.dart';
import '../../theme/colors.dart';

/// Full premium insights list — summary, balance, streak risks, insight cards,
/// and smart tips.
class InsightsListView extends StatelessWidget {
  final List<HabitInsight> insights;
  final HabitBalanceSuggestion? balance;
  final List<StreakPrediction> streakRisks;
  final InsightsEngine engine;
  final List<Map<String, String>> tips;

  const InsightsListView({
    super.key,
    required this.insights,
    required this.balance,
    required this.streakRisks,
    required this.engine,
    required this.tips,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sorted = List<HabitInsight>.from(insights)
      ..sort((a, b) => b.severity.index.compareTo(a.severity.index));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SummaryCard(insights: insights, isDark: isDark),
        const SizedBox(height: 16),
        if (balance != null)
          BalanceCard(balance: balance!, isDark: isDark),
        const SizedBox(height: 16),
        if (streakRisks.isNotEmpty) ...[
          const SectionHeader('Streak Forecast'),
          const SizedBox(height: 12),
          ...streakRisks.take(5).map(
                (p) => StreakRiskCard(prediction: p, isDark: isDark),
              ),
          const SizedBox(height: 16),
        ],
        if (sorted.isNotEmpty) ...[
          const SectionHeader('AI Insights'),
          const SizedBox(height: 12),
          ...sorted.map((insight) => InsightCard(insight: insight, isDark: isDark)),
          const SizedBox(height: 16),
        ],
        SmartTipsSection(tips: tips, isDark: isDark),
      ],
    );
  }
}

/// Reusable section header.
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final List<HabitInsight> insights;
  final bool isDark;
  const SummaryCard({super.key, required this.insights, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final highRisk = insights.where((i) => i.severity == InsightSeverity.high).length;
    final mediumRisk = insights.where((i) => i.severity == InsightSeverity.medium).length;
    final total = insights.length;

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
              Text('AI Insights Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.textWarmLight : AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildItem(icon: Icons.warning, value: '$highRisk', label: 'High Risk', color: AppColors.healthRed, highlight: highRisk > 0),
              _buildItem(icon: Icons.info, value: '$mediumRisk', label: 'Medium', color: AppColors.warning),
              _buildItem(icon: Icons.lightbulb, value: '$total', label: 'Total', color: AppColors.limeGreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItem({required IconData icon, required String value, required String label, required Color color, bool highlight = false}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: highlight ? color.withValues(alpha: 0.2) : color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: highlight ? Border.all(color: color, width: 2) : null,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: highlight ? color : AppColors.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class BalanceCard extends StatelessWidget {
  final HabitBalanceSuggestion balance;
  final bool isDark;
  const BalanceCard({super.key, required this.balance, required this.isDark});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    switch (balance.status) {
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
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(balance.message, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? AppColors.textWarmLight : AppColors.textPrimary)),
                if (balance.suggestion != null) ...[
                  const SizedBox(height: 4),
                  Text(balance.suggestion!, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StreakRiskCard extends StatelessWidget {
  final StreakPrediction prediction;
  final bool isDark;
  const StreakRiskCard({super.key, required this.prediction, required this.isDark});

  @override
  Widget build(BuildContext context) {
    Color riskColor;
    switch (prediction.riskLabel) {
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
            decoration: BoxDecoration(color: riskColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(Icons.local_fire_department, color: riskColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${prediction.dayName} - ${prediction.streakAtRisk}-day streak at risk',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppColors.textWarmLight : AppColors.textPrimary)),
                Text('${(prediction.breakProbability * 100).round()}% break chance${prediction.isWeekend ? ' (weekend)' : ''}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: riskColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(prediction.riskLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: riskColor)),
          ),
        ],
      ),
    );
  }
}

class InsightCard extends StatelessWidget {
  final HabitInsight insight;
  final bool isDark;
  const InsightCard({super.key, required this.insight, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
        border: Border.all(color: severityColor.withValues(alpha: 0.3), width: insight.severity == InsightSeverity.high ? 2 : 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: severityColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(severityIcon, color: severityColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.habitName ?? 'General', style: TextStyle(fontSize: 12, color: severityColor, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(insight.message,
                  style: TextStyle(fontSize: 14, color: isDark ? AppColors.textWarmLight : AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SmartTipsSection extends StatelessWidget {
  final List<Map<String, String>> tips;
  final bool isDark;
  const SmartTipsSection({super.key, required this.tips, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Smart Tips'),
        const SizedBox(height: 12),
        ...tips.map((t) => TipCard(title: t['habit']!, message: t['tip']!, isDark: isDark)),
      ],
    );
  }
}

class TipCard extends StatelessWidget {
  final String title;
  final String message;
  final bool isDark;
  const TipCard({super.key, required this.title, required this.message, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.limeGreen)),
                const SizedBox(height: 4),
                Text(rest, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int _getEmojiEndIndex(String text) {
  int end = 0;
  for (int i = 0; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    if ((c >= 0x0041 && c <= 0x005A) || (c >= 0x0061 && c <= 0x007A) ||
        (c >= 0x0030 && c <= 0x0039) || c == 0x0020 || c == 0x0027 || c == 0x0022) {
      break;
    }
    end = i + 1;
  }
  return end;
}
