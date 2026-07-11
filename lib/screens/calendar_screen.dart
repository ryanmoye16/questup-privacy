import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/habit_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _startOfMonth;
  late DateTime _endOfMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _updateMonthBounds();
  }

  void _updateMonthBounds() {
    _startOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _endOfMonth = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
  }

  void _previousMonth() {
    if (!mounted) return;
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
      _updateMonthBounds();
    });
  }

  void _nextMonth() {
    if (!mounted) return;
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
      _updateMonthBounds();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Chronicle'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: _previousMonth,
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (!mounted) return;
              setState(() {
                _selectedDate = DateTime.now();
                _updateMonthBounds();
              });
            },
            child: const Text('Today'),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildMonthHeader(),
            const SizedBox(height: 8),
            _buildWeekdayHeaders(),
            _buildCalendarGrid(),
            const SizedBox(height: 24),
            _buildSelectedDateHabits(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader() {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${months[_selectedDate.month - 1]} ${_selectedDate.year}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    final weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: weekdays
            .map((day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white54
                            : AppColors.textSecondary,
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
    final startWeekday = _startOfMonth.weekday % 7;
    final today = DateTime.now();
    
    final days = <Widget>[];
    
    for (int i = 0; i < startWeekday; i++) {
      days.add(const SizedBox());
    }
    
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
    // Use read() instead of watch() to avoid rebuilding entire grid on habit changes
    // The grid only needs to show completion dots, not be reactive to other changes
    final habits = context.read<HabitProvider>().habits;
    final completions = _getCompletionsForDate(habits, date);
    final hasCompletion = completions.isNotEmpty;
    
    // Dark mode aware colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? (isSelected ? Colors.white : Colors.white)
        : (isSelected ? Colors.white : AppColors.textPrimary);
    
    return GestureDetector(
      onTap: () {
        if (!mounted) return;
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
                  ? AppColors.limeGreen.withValues(alpha: isDark ? 0.3 : 0.1)
                  : (isDark ? AppColors.parchmentCardDark : null),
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
                color: textColor,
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

  List<Habit> _getCompletionsForDate(List<Habit> habits, DateTime date) {
    // Normalize to local date to avoid timezone issues
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return habits.where((h) {
      return h.completionHistory.any((d) {
        final normalizedCompletion = DateTime(d.year, d.month, d.day);
        return normalizedCompletion.isAtSameMomentAs(normalizedDate);
      });
    }).toList();
  }

  Widget _buildSelectedDateHabits() {
    // Use read() instead of watch() to avoid unnecessary rebuilds
    final habits = context.read<HabitProvider>().habits;
    final completedHabits = _getCompletionsForDate(habits, _selectedDate);
    final incompleteHabits = habits.where((h) =>
      !completedHabits.any((c) => c.id == h.id) &&
      !h.isArchived &&
      (h.type == HabitType.daily || h.type == HabitType.weekly)
    ).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Completed', completedHabits.length),
          const SizedBox(height: 8),
          if (completedHabits.isEmpty && incompleteHabits.isEmpty)
            _buildEmptyState()
          else ...[
            ...completedHabits.map((h) => _buildHabitTile(h, true)),
            const SizedBox(height: 16),
            _buildSectionTitle('To Do', incompleteHabits.length),
            const SizedBox(height: 8),
            ...incompleteHabits.map((h) => _buildHabitTile(h, false)),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.limeGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.limeGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHabitTile(Habit habit, bool isCompleted) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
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
                    : (isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary),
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
                color: isDark
                    ? Colors.white
                    : (isCompleted ? AppColors.textSecondary : AppColors.textPrimary),
              ),
            ),
          ),
          Text(
            '${habit.xpReward} XP',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isDark 
                    ? const Color(0xFF2D1B4E).withValues(alpha: 0.3)
                    : const Color(0xFFFAF6F0),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SvgPicture.asset(
                  'assets/svg/parchment_texture.svg',
                  colorFilter: ColorFilter.mode(
                    const Color(0xFFFFD700),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No quests recorded',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete quests to see them on the calendar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}