import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';

class QuestUpWidgetData {
  static const String appGroupId = 'group.com.example.questup';
  static const String widgetName = 'QuestUpWidget';
  static const String iosWidgetKind = 'QuestUpWidget';

  static Future<Map<String, dynamic>> getWidgetData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get user data
    final userJson = prefs.getString('user_profile');
    final habitsJson = prefs.getStringList('habits') ?? [];
    
    int level = 1;
    int streak = 0;
    int completionsToday = 0;
    String nextHabit = 'Add your first quest!';
    int nextHabitId = 0;
    
    if (habitsJson.isNotEmpty) {
      final habits = habitsJson.map((h) => Habit.fromJson(jsonDecode(h))).toList();
      
      // Find today's habit
      for (final habit in habits) {
        if (habit.isArchived) continue;
        final isCompletedToday = habit.completionHistory.any((d) {
          final now = DateTime.now();
          return d.year == now.year && d.month == now.month && d.day == now.day;
        });
        if (!isCompletedToday) {
          nextHabit = habit.name;
          nextHabitId++;
          break;
        }
        nextHabitId++;
      }
      
      // Calculate stats
      streak = habits.fold(0, (max, h) => h.streak > max ? h.streak : max);
      completionsToday = habits.where((h) => h.isCompletedToday()).length;
    }
    
    if (userJson != null) {
      final user = UserProfile.fromJson(jsonDecode(userJson));
      level = user.level;
    }
    
    return {
      'level': level,
      'streak': streak,
      'completionsToday': completionsToday,
      'nextHabit': nextHabit,
      'nextHabitId': nextHabitId,
    };
  }

  static Future<void> saveWidgetData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_data', jsonEncode(data));
  }
}

class QuestUpWidget extends StatelessWidget {
  final Map<String, dynamic> data;

  const QuestUpWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final level = data['level'] ?? 1;
    final streak = data['streak'] ?? 0;
    final completions = data['completionsToday'] ?? 0;
    final nextHabit = data['nextHabit'] ?? 'Add your first quest!';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10B981).withValues(alpha: 0.8),
            const Color(0xFF059669),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '⚔️ QuestUp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Lv $level',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            nextHabit,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStat(Icons.local_fire_department, '$streak'),
              const SizedBox(width: 16),
              _buildStat(Icons.check_circle, '$completions'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 16),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
