import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../router.dart';
import '../services/notification_service.dart';
import '../services/reminder_service.dart';
import '../services/sound_service.dart';
import '../theme/colors.dart';
import '../utils/haptics.dart';
import '../constants/storage_keys.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _notificationsKey = StorageKeys.notificationsEnabled;
  static const String _reminderHourKey = StorageKeys.reminderHour;
  static const String _reminderMinuteKey = StorageKeys.reminderMinute;
  static const String _soundKey = StorageKeys.soundEnabled;

  bool _notificationsEnabled = true;
  int _reminderHour = 9;
  int _reminderMinute = 0;
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
      _reminderHour = prefs.getInt(_reminderHourKey) ?? 9;
      _reminderMinute = prefs.getInt(_reminderMinuteKey) ?? 0;
      _soundEnabled = prefs.getBool(_soundKey) ?? true;
    });
  }

  Future<void> _saveNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
    setState(() => _notificationsEnabled = value);
  }

  Future<void> _saveReminderTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderHourKey, hour);
    await prefs.setInt(_reminderMinuteKey, minute);
    setState(() {
      _reminderHour = hour;
      _reminderMinute = minute;
    });
  }

  Future<void> _saveSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);
    setState(() => _soundEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader(context, 'Notifications'),
          _buildSettingTile(context, 
            icon: Icons.notifications,
            title: 'Daily Reminders',
            subtitle: 'Get reminded to complete your quests',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) async {
                Haptics.selection();
                await _saveNotifications(value);
                if (value) {
                  await ReminderService().requestPermissions();
                  await _scheduleReminder();
                } else {
                  await ReminderService().cancelAllNotifications();
                }
              },
              activeThumbColor: AppColors.success,
            ),
          ),
          if (_notificationsEnabled) ...[
            _buildSettingTile(context, 
              icon: Icons.access_time,
              title: 'Reminder Time',
              subtitle: _formatTime(_reminderHour, _reminderMinute),
              onTap: () {
                Haptics.tap();
                _selectTime(context);
              },
            ),
          ],
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Sound'),
          _buildSettingTile(context, 
            icon: Icons.volume_up,
            title: 'Sound Effects',
            subtitle: 'Play sounds on quest completion',
            trailing: Switch(
              value: _soundEnabled,
              onChanged: (value) async {
                Haptics.selection();
                await _saveSound(value);
                SoundService().setSoundEnabled(value);
              },
              activeThumbColor: AppColors.success,
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Appearance'),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return _buildSettingTile(context, 
                icon: themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                title: 'Dark Mode',
                subtitle: themeProvider.isDarkMode ? 'On' : 'Off',
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    Haptics.selection();
                    themeProvider.toggleTheme();
                  },
                  activeThumbColor: AppColors.success,
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Account'),
          _buildSettingTile(context, 
            icon: Icons.person,
            title: 'Edit Name',
            subtitle: 'Change your adventurer name',
            onTap: () => _showEditNameDialog(context),
          ),
          _buildSettingTile(context, 
            icon: Icons.restore,
            title: 'Reset Progress',
            subtitle: 'Start fresh (cannot be undone)',
            onTap: () => _showResetDialog(context),
            isDestructive: true,
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'About'),
          _buildSettingTile(context, 
            icon: Icons.download,
            title: 'Export Data',
            subtitle: 'Download your habits and progress as CSV',
            onTap: () => context.pushNamed(RouteName.export),
          ),
          _buildSettingTile(context, 
            icon: Icons.info,
            title: 'About QuestUp',
            subtitle: 'Version 1.0.0',
            onTap: () => _showAboutDialog(context),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Made with ❤️ for productivity',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.forTextSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.forIconContainer(context, isDestructive ? AppColors.dangerRed : AppColors.success),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isDestructive ? AppColors.dangerRed : AppColors.success,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDestructive ? AppColors.healthRed : (isDark ? Colors.white : AppColors.textPrimary),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
          ),
        ),
        trailing: trailing ?? (onTap != null ? Icon(Icons.chevron_right, color: isDark ? Colors.white70 : AppColors.textSecondary) : null),
        onTap: onTap,
      ),
    );
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.success,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      await _saveReminderTime(picked.hour, picked.minute);
      await _scheduleReminder();
    }
  }

  Future<void> _scheduleReminder() async {
    if (!_notificationsEnabled) return;
    final reminderService = ReminderService();
    await reminderService.initialize();
    // Schedule a daily reminder for all active habits
    // Use mounted check to safely access context across async gap
    if (!mounted) return;
    final habitProvider = context.read<HabitProvider>();
    final habits = habitProvider.habits;
    for (final habit in habits) {
      if (habit.reminderEnabled && !habit.isArchived) {
        await reminderService.scheduleHabitReminder(
          id: habit.id.hashCode,
          habitName: habit.name,
          hour: _reminderHour,
          minute: _reminderMinute,
        );
      }
    }
  }

  void _showEditNameDialog(BuildContext context) {
    final user = context.read<UserProvider>().user;
    showDialog(
      context: context,
      builder: (context) => _EditNameDialogContent(initialName: user.displayName),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This will erase all your XP, level, streaks, achievements, and habits. '
          'This cannot be undone.\n\n'
          'Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Haptics.tap();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Haptics.heavy();
              final userProvider = context.read<UserProvider>();
              await NotificationService().cancelAllNotifications();
              await userProvider.resetUser();
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close settings
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Progress reset. Start fresh!',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: AppColors.fireRed,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.healthRed,
            ),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.rocket_launch, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('QuestUp'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version 1.0.0',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'A modern gamified habit tracker that turns your daily habits into epic quests.',
            ),
            SizedBox(height: 12),
            Text(
              'Built with Flutter & ☀️',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _EditNameDialogContent extends StatefulWidget {
  const _EditNameDialogContent({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialogContent> createState() => _EditNameDialogContentState();
}

class _EditNameDialogContentState extends State<_EditNameDialogContent> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Name'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Enter your name',
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () {
            Haptics.tap();
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final newName = _controller.text.trim();
            if (newName.isNotEmpty) {
              Haptics.success();
              context.read<UserProvider>().updateDisplayName(newName);
              Navigator.pop(context);
            } else {
              Haptics.error();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
