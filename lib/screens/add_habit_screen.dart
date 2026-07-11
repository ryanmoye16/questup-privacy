import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../models/models.dart';
import '../models/habit_template.dart' show HabitTemplate;
import '../router.dart';
import '../theme/colors.dart';
import '../services/premium_service.dart';
import '../utils/haptics.dart';
import '../widgets/add_habit/type_picker.dart';
import '../widgets/add_habit/priority_selector.dart';
import '../widgets/add_habit/reminder_setup.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? habit;
  final HabitTemplate? template;

  const AddHabitScreen({super.key, this.habit, this.template});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late HabitType _selectedType;
  late HabitPriority _selectedPriority;
  late int _xpReward;
  late bool _reminderEnabled;
  late int _reminderHour;
  late int _reminderMinute;

  bool get isEditing => widget.habit != null;

  /// Safely get HabitType with bounds checking
  HabitType _safeHabitType(int index) {
    if (index >= 0 && index < HabitType.values.length) {
      return HabitType.values[index];
    }
    return HabitType.daily;
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.habit?.name ?? widget.template?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.habit?.description ?? widget.template?.description ?? '',
    );
    _selectedType = widget.habit?.type ?? (widget.template != null
        ? _safeHabitType(widget.template!.typeIndex)
        : HabitType.daily);
    _selectedPriority = widget.habit?.priority ?? HabitPriority.medium;
    _xpReward = widget.habit?.xpReward ?? 10;
    _reminderEnabled = widget.habit?.reminderEnabled ?? false;
    _reminderHour = widget.habit?.reminderHour ?? 9;
    _reminderMinute = widget.habit?.reminderMinute ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Quest Board'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.healthRed),
              onPressed: () => _deleteHabit(context),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField(),
              const SizedBox(height: 20),
              _buildDescriptionField(),
              const SizedBox(height: 24),
              TypePicker(
                selectedType: _selectedType,
                onChanged: (type) {
                  if (mounted) setState(() => _selectedType = type);
                },
              ),
              const SizedBox(height: 24),
              PrioritySelector(
                selectedPriority: _selectedPriority,
                onChanged: (priority) {
                  if (mounted) setState(() => _selectedPriority = priority);
                },
              ),
              const SizedBox(height: 24),
              _buildXpSelector(),
              const SizedBox(height: 24),
              ReminderSetup(
                enabled: _reminderEnabled,
                hour: _reminderHour,
                minute: _reminderMinute,
                onEnabledChanged: (v) {
                  if (mounted) setState(() => _reminderEnabled = v);
                },
                onTimeTap: () => _selectReminderTime(context),
              ),
              const SizedBox(height: 32),
              _buildSaveButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quest Name',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.forTextPrimary(context),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nameController,
          style: TextStyle(color: AppColors.forTextPrimary(context)),
          maxLength: 60,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'e.g., Morning workout, Read 30 pages...',
            filled: true,
            fillColor: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
            counterStyle: TextStyle(
              color: AppColors.forTextSecondary(context),
              fontSize: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.limeGreen, width: 2),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a quest name';
            }
            if (value.trim().length > 60) {
              return 'Keep it under 60 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description (optional)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.forTextPrimary(context),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          maxLength: 200,
          style: TextStyle(color: AppColors.forTextPrimary(context)),
          decoration: InputDecoration(
            hintText: 'Add details about this quest...',
            filled: true,
            fillColor: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
            counterStyle: TextStyle(
              color: AppColors.forTextSecondary(context),
              fontSize: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.limeGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildXpSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'XP Reward',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.xpGold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, size: 16, color: AppColors.xpGold),
                  const SizedBox(width: 4),
                  Text(
                    '+$_xpReward XP',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.xpGold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.limeGreen,
            inactiveTrackColor: AppColors.limeGreen.withValues(alpha: 0.2),
            thumbColor: AppColors.limeGreen,
            overlayColor: AppColors.limeGreen.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: _xpReward.toDouble(),
            min: 5,
            max: 100,
            divisions: 19,
            onChanged: (value) {
              if (mounted) setState(() => _xpReward = value.round());
            },
          ),
        ),
      ],
    );
  }

  Future<void> _selectReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
    if (picked != null) {
      if (mounted) setState(() {
        _reminderHour = picked.hour;
        _reminderMinute = picked.minute;
      });
    }
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _saveHabit(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.limeGreen,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isEditing ? 'Update Quest' : 'Create Quest',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _saveHabit(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      Haptics.error();
      return;
    }

    final provider = context.read<HabitProvider>();

    if (isEditing) {
      final updated = widget.habit!.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        priority: _selectedPriority,
        xpReward: _xpReward,
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
      );
      provider.updateHabit(updated);
    } else {
      // Check habit limit for free users
      final premium = PremiumService();
      if (!premium.isPremium && provider.isAtHabitLimit) {
        _showHabitLimitDialog(context);
        return;
      }
      final habit = Habit(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        priority: _selectedPriority,
        xpReward: _xpReward,
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
      );
      provider.addHabit(habit);
    }

    Haptics.success();
    Navigator.pop(context);
  }

  void _showHabitLimitDialog(BuildContext context) {
    Haptics.tap();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.lock, color: AppColors.xpGold),
            const SizedBox(width: 8),
            const Text('Quest Limit Reached'),
          ],
        ),
        content: Text(
          'Free users can create up to 3 quests.\n\nUpgrade to Premium for unlimited quests and AI insights.',
          style: TextStyle(
            color: AppColors.forTextSecondary(context),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pushNamed(RouteName.premium);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.xpGold,
              foregroundColor: Colors.white,
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  void _deleteHabit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quest?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await context.read<HabitProvider>().deleteHabit(widget.habit!.id);
              navigator.pop(); // Close dialog
              navigator.pop(); // Close screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.healthRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
