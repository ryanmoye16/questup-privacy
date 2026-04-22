import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';

class DataExportService {
  static final DataExportService _instance = DataExportService._();
  factory DataExportService() => _instance;
  DataExportService._();

  Future<String> exportHabitsToJson(List<Habit> habits) async {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0',
      'habits': habits.map((h) => h.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<String> exportHabitsToCsv(List<Habit> habits) async {
    final buffer = StringBuffer();
    buffer.writeln('Name,Description,Type,Priority,XP Reward,Streak,Total Completions,Created At,Last Completed');
    
    for (final habit in habits) {
      buffer.writeln([
        _escapeCsv(habit.name),
        _escapeCsv(habit.description),
        habit.type.name,
        habit.priority.name,
        habit.xpReward.toString(),
        habit.streak.toString(),
        habit.totalCompletions.toString(),
        habit.createdAt.toIso8601String(),
        habit.lastCompleted?.toIso8601String() ?? '',
      ].join(','));
    }
    
    return buffer.toString();
  }

  Future<String> exportUserToJson(UserProfile user) async {
    return const JsonEncoder.withIndent('  ').convert(user.toJson());
  }

  Future<String> exportStatsToJson(UserProfile user, List<Habit> habits) async {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'user': user.toJson(),
      'habitCount': habits.length,
      'totalCompletions': habits.fold(0, (sum, h) => sum + h.totalCompletions),
      'currentStreaks': habits.map((h) => h.streak).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<void> shareHabitsJson(List<Habit> habits) async {
    final json = await exportHabitsToJson(habits);
    await _shareAsFile(json, 'questup_habits.json', 'application/json');
  }

  Future<void> shareHabitsCsv(List<Habit> habits) async {
    final csv = await exportHabitsToCsv(habits);
    await _shareAsFile(csv, 'questup_habits.csv', 'text/csv');
  }

  Future<void> shareFullExport(UserProfile user, List<Habit> habits) async {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'user': user.toJson(),
      'habits': habits.map((h) => h.toJson()).toList(),
    };
    final json = const JsonEncoder.withIndent('  ').convert(data);
    await _shareAsFile(json, 'questup_full_export.json', 'application/json');
  }

  Future<void> _shareAsFile(String content, String filename, String mimeType) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsString(content);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType)],
      subject: 'QuestUp Data Export',
    );
  }

  Future<void> copyToClipboard(String content) async {
    await Clipboard.setData(ClipboardData(text: content));
  }
}

class DataExportDialog extends StatelessWidget {
  final UserProfile user;
  final List<Habit> habits;

  const DataExportDialog({
    super.key,
    required this.user,
    required this.habits,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Export Data'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildExportOption(
            context,
            icon: Icons.description,
            title: 'Habits (JSON)',
            subtitle: 'Full data format for backup',
            onTap: () async {
              Navigator.pop(context);
              final json = await DataExportService().exportHabitsToJson(habits);
              await DataExportService().copyToClipboard(json);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('JSON copied to clipboard')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          _buildExportOption(
            context,
            icon: Icons.table_chart,
            title: 'Habits (CSV)',
            subtitle: 'Spreadsheet format',
            onTap: () async {
              Navigator.pop(context);
              await DataExportService().shareHabitsCsv(habits);
            },
          ),
          const SizedBox(height: 12),
          _buildExportOption(
            context,
            icon: Icons.person,
            title: 'User Stats (JSON)',
            subtitle: 'Profile and statistics',
            onTap: () async {
              Navigator.pop(context);
              final json = await DataExportService().exportUserToJson(user);
              await DataExportService().copyToClipboard(json);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User data copied to clipboard')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          _buildExportOption(
            context,
            icon: Icons.download,
            title: 'Full Export',
            subtitle: 'Complete backup file',
            onTap: () async {
              Navigator.pop(context);
              await DataExportService().shareFullExport(user, habits);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _buildExportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
