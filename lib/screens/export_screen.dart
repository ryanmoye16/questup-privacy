import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

class DataExportService {
  /// Export all habit data to CSV format
  static Future<String> exportHabitsToCSV(HabitProvider habitProvider) async {
    final buffer = StringBuffer();
    
    // Header
    buffer.writeln('Habit Export - QuestUp');
    buffer.writeln('Exported: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}');
    buffer.writeln('');
    
    // Summary stats
    final habits = habitProvider.habits;
    final activeHabits = habits.where((h) => !h.isArchived).toList();
    buffer.writeln('Summary');
    buffer.writeln('Total Habits,${habits.length}');
    buffer.writeln('Active Habits,${activeHabits.length}');
    buffer.writeln('Total Completions,${habits.fold(0, (sum, h) => sum + h.totalCompletions)}');
    buffer.writeln('Longest Streak,${habitProvider.getLongestStreak()}');
    buffer.writeln('');
    
    // Per-habit data
    buffer.writeln('Habit Details');
    buffer.writeln('Name,Type,Priority,XP Reward,Streak,Total Completions,Created,Last Completed,Archived');
    
    for (final habit in habits) {
      buffer.writeln([
        _escapeCSV(habit.name),
        habit.type.name,
        habit.priority.name,
        habit.xpReward,
        habit.streak,
        habit.totalCompletions,
        DateFormat('yyyy-MM-dd').format(habit.createdAt),
        habit.lastCompleted != null ? DateFormat('yyyy-MM-dd').format(habit.lastCompleted!) : '',
        habit.isArchived,
      ].join(','));
    }
    
    buffer.writeln('');
    buffer.writeln('Completion History');
    buffer.writeln('Habit,Date');
    
    for (final habit in habits) {
      for (final date in habit.completionHistory) {
        buffer.writeln('${_escapeCSV(habit.name)},${DateFormat('yyyy-MM-dd').format(date)}');
      }
    }
    
    return buffer.toString();
  }

  /// Export user profile data
  static Future<String> exportUserToCSV(UserProvider userProvider) async {
    final user = userProvider.user;
    final buffer = StringBuffer();
    
    buffer.writeln('User Profile - QuestUp');
    buffer.writeln('Exported: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}');
    buffer.writeln('');
    
    buffer.writeln('Name,${_escapeCSV(user.displayName)}');
    buffer.writeln('Level,${user.level}');
    buffer.writeln('Current XP,${user.currentXp}');
    buffer.writeln('XP to Next Level,${user.xpToNextLevel}');
    buffer.writeln('Total XP Earned,${user.totalXpEarned}');
    buffer.writeln('Health,${user.health}/${user.maxHealth}');
    buffer.writeln('Mana,${user.mana}/${user.maxMana}');
    buffer.writeln('Quests Completed,${user.totalQuestsCompleted}');
    buffer.writeln('Longest Streak,${user.longestStreak}');
    buffer.writeln('Member Since,${DateFormat('yyyy-MM-dd').format(user.createdAt)}');
    
    return buffer.toString();
  }

  /// Save CSV to file and share
  static Future<void> shareExportedData(String csvContent, String filename) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsString(csvContent);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'QuestUp Data Export',
    );
  }

  static String _escapeCSV(String value) {
    // Defend against formula injection: if a cell starts with =, +, -, @,
    // \t, or \r Excel/Sheets will interpret it as a formula. Prefix with a
    // single quote to neutralize. See OWASP "CSV Injection".
    var sanitized = value;
    if (sanitized.isNotEmpty) {
      final first = sanitized[0];
      if (first == '=' ||
          first == '+' ||
          first == '-' ||
          first == '@' ||
          first == '\t' ||
          first == '\r') {
        sanitized = "'$sanitized";
      }
    }
    if (sanitized.contains(',') ||
        sanitized.contains('"') ||
        sanitized.contains('\n')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }
}

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Scrolls'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildExportCard(
            context,
            icon: Icons.assignment,
            title: 'Export Habits',
            subtitle: 'Download all habits with completion history',
            onExport: () => _exportHabits(),
          ),
          const SizedBox(height: 12),
          _buildExportCard(
            context,
            icon: Icons.person,
            title: 'Export Profile',
            subtitle: 'Download your user profile and stats',
            onExport: () => _exportProfile(),
          ),
          const SizedBox(height: 12),
          _buildExportCard(
            context,
            icon: Icons.download,
            title: 'Export All Data',
            subtitle: 'Complete backup including habits and profile',
            onExport: () => _exportAll(),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.limeGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.limeGreen, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'About Exports',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Exports are in CSV format, compatible with Excel, Google Sheets, and other spreadsheet applications.',
                  style: TextStyle(
                    color: AppColors.forTextSecondary(context),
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

  Widget _buildExportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onExport,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.limeGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.limeGreen),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(color: AppColors.forTextSecondary(context))),
        trailing: Icon(Icons.share, color: AppColors.forTextSecondary(context)),
        onTap: onExport,
      ),
    );
  }

  Future<void> _exportHabits() async {
    try {
      final habitProvider = Provider.of<HabitProvider>(context, listen: false);
      final csv = await DataExportService.exportHabitsToCSV(habitProvider);
      await DataExportService.shareExportedData(
        csv,
        'questup_habits_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _exportProfile() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final csv = await DataExportService.exportUserToCSV(userProvider);
      await DataExportService.shareExportedData(
        csv,
        'questup_profile_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _exportAll() async {
    try {
      final habitProvider = Provider.of<HabitProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      final habitsCSV = await DataExportService.exportHabitsToCSV(habitProvider);
      final profileCSV = await DataExportService.exportUserToCSV(userProvider);
      
      final combinedCSV = '$habitsCSV\n\n$profileCSV';
      
      await DataExportService.shareExportedData(
        combinedCSV,
        'questup_full_backup_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}
