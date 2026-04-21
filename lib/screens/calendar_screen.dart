import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/habit_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  late DateTime _startOfMonth;
  late DateTime _endOfMonth;

  @override
  void initState() {
    super.initState();
    _updateMonthRange();
  }

  void _updateMonthRange() {
    _startOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _endOfMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
  }

  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
      _updateMonthRange();
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
      _updateMonthRange();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _selectedDate = DateTime.now();
                _updateMonthRange();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildMonthHeader(),
          _buildWeekdayHeaders(),
          _buildCalendarGrid(),
          const Divider(),
          _buildSelectedDateHabits(),
        ],
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousMonth,
          ),
          Text(
            DateFormat('MMMM yyyy').format(_selectedDate),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: weekdays
            .map((day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = _endOfMonth.day;
    final startWeekday = _startOfMonth.weekday % 7; // Sunday = 0
    final today = DateTime.now();
    
    final days = <Widget>[];
    
    // Empty cells for days before the 1st
    for (int i = 0; i < startWeekday; i++) {
      days.add(const SizedBox());
    }
    
    // Day cells
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_selectedDate.year, _selectedDate.month, day);
      final isToday = date.year == today.year && 
                      date.month == today.month && 
                      date.day == today.day;
      final isSelected = date.year == _selectedDate.year &&
                        date.month == _selectedDate.month &&
                        date.day == _selectedDate.day;
                        
      days.add(_buildDayCell(day, date, isToday, isSelected));
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1,
        children: days,
      ),
    );
  }

  Widget _buildDayCell(int day, DateTime date, bool isToday, bool isSelected) {
    final habits = context.watch<HabitProvider>().habits;
    final completions = _getCompletionsForDate(habits, date);
    final hasCompletion = completions.isNotEmpty;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.limeGreen 
              : isToday 
                  ? AppColors.limeGreen.withOpacity(0.1)
                  : null,
          borderRadius: BorderRadius.circular(8),
          border: isToday && !isSelected 
              ? Border.all(color: AppColors.limeGreen, width: 1)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontWeight: isToday || isSelected ? FontWeight.bold : null,
                color: isSelected 
                    ? Colors.white 
                    : AppColors.textPrimary,
              ),
            ),
            if (hasCompletion)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : AppColors.limeGreen,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<String> _getCompletionsForDate(List<Habit> habits, DateTime date) {
    return habits
        .where((h) => h.completionHistory.any((d) =>
            d.year == date.year && d.month == date.month && d.day == date.day))
        .map((h) => h.id)
        .toList();
  }

  Widget _buildSelectedDateHabits() {
    final habits = context.watch<HabitProvider>().habits;
    final completedHabits = habits.where((h) => 
        h.completionHistory.any((d) =>
            d.year == _selectedDate.year && 
            d.month == _selectedDate.month && 
            d.day == _selectedDate.day)).toList();
    
    final incompleteHabits = habits.where((h) =>
        !h.completionHistory.any((d) =>
            d.year == _selectedDate.year && 
            d.month == _selectedDate.month && 
            d.day == _selectedDate.day) && !h.isArchived).toList();
    
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_selectedDate.day != DateTime.now().day ||
              _selectedDate.month != DateTime.now().month ||
              _selectedDate.year != DateTime.now().year) ...[
            Text(
              DateFormat('EEEE, MMMM d').format(_selectedDate),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (completedHabits.isNotEmpty) ...[
            _buildSectionTitle('Completed', completedHabits.length),
            ...completedHabits.map((h) => _buildHabitTile(h, true)),
            const SizedBox(height: 16),
          ],
          if (incompleteHabits.isNotEmpty) ...[
            _buildSectionTitle('To Do', incompleteHabits.length),
            ...incompleteHabits.map((h) => _buildHabitTile(h, false)),
          ],
          if (completedHabits.isEmpty && incompleteHabits.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No habits for this day',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.limeGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.limeGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitTile(Habit habit, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2D2D44)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted 
                  ? AppColors.limeGreen 
                  : Colors.transparent,
              border: Border.all(
                color: isCompleted 
                    ? AppColors.limeGreen 
                    : AppColors.textSecondary,
                width: 2,
              ),
            ),
            child: isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.name,
              style: TextStyle(
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted 
                    ? AppColors.textSecondary 
                    : AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '${habit.xpReward} XP',
            style: TextStyle(
              color: AppColors.xpGold,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
