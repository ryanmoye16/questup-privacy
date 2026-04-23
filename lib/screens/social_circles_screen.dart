import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../services/premium_service.dart';
import '../theme/colors.dart';
import 'premium_screen.dart';

class SocialCirclesScreen extends StatefulWidget {
  const SocialCirclesScreen({super.key});

  @override
  State<SocialCirclesScreen> createState() => _SocialCirclesScreenState();
}

class _SocialCirclesScreenState extends State<SocialCirclesScreen> {
  final List<Map<String, dynamic>> _buddies = [];
  bool _isLoading = false;
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();

  static const String _buddiesKey = 'accountability_buddies';

  @override
  void initState() {
    super.initState();
    _loadLocalBuddies();
  }

  Future<void> _loadLocalBuddies() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final buddiesJson = prefs.getString(_buddiesKey);
      if (buddiesJson != null) {
        final List<dynamic> decoded = jsonDecode(buddiesJson);
        _buddies.clear();
        _buddies.addAll(decoded.cast<Map<String, dynamic>>());
      }
    } catch (e) {
      // Start fresh on error
      _buddies.clear();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveBuddies() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_buddiesKey, jsonEncode(_buddies));
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<void> _addBuddy() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a buddy name')),
      );
      return;
    }

    final premium = context.read<PremiumService>();
    if (!premium.isPremium && _buddies.isNotEmpty) {
      // Show upgrade prompt instead of silent failure
      _showUpgradePrompt();
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    _buddies.add({
      'id': const Uuid().v4(),
      'displayName': name,
      'level': 1,
      'streak': 0,
      'completedToday': 0,
      'totalHabits': 0,
    });
    await _saveBuddies();
    _nameController.clear();
    setState(() => _isLoading = false);

    scaffoldMessenger.showSnackBar(
      SnackBar(content: Text('$name added to your circle!')),
    );
  }

  void _showUpgradePrompt() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: AppColors.xpGold),
            SizedBox(width: 8),
            Text('Premium Required'),
          ],
        ),
        content: const Text(
          'You\'ve reached your free limit of 1 buddy.\n\n'
          'Upgrade to Premium for unlimited accountability buddies!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PremiumScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.xpGold,
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Future<void> _removeBuddy(String id) async {
    _buddies.removeWhere((b) => b['id'] == id);
    await _saveBuddies();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<PremiumService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accountability Circle'),
        actions: [
          IconButton(
            icon: Icon(premium.isPremium ? Icons.star : Icons.star_border),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PremiumScreen()),
            ),
            tooltip: premium.isPremium ? 'Premium Active' : 'Upgrade to Premium',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(context, premium),
    );
  }

  Widget _buildContent(BuildContext context, PremiumService premium) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(isDark, premium),
          const SizedBox(height: 24),
          _buildAddBuddyCard(isDark),
          const SizedBox(height: 24),
          _buildBuddiesList(isDark),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(bool isDark, PremiumService premium) {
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
        children: [
          Icon(Icons.people, size: 48, color: AppColors.levelPurple),
          const SizedBox(height: 12),
          Text(
            'Stay Accountable Together',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add buddies to share progress and keep each other motivated. Check in daily!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PremiumScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: premium.isPremium
                    ? AppColors.xpGold.withValues(alpha: 0.2)
                    : AppColors.textSecondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!premium.isPremium) ...[
                    Icon(Icons.lock, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    premium.isPremium ? '⭐ Premium - Unlimited Buddies' : 'Free - 1 Buddy',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: premium.isPremium ? AppColors.xpGold : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddBuddyCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_add, color: AppColors.limeGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Add Buddy',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Enter buddy\'s name',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addBuddy,
              icon: const Icon(Icons.add),
              label: const Text('Add to Circle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.limeGreen,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuddiesList(bool isDark) {
    if (_buddies.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Your Circle',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.limeGreen.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${_buddies.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.limeGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._buddies.map((buddy) => _buildBuddyCard(context, buddy, isDark)),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            'No Buddies Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first accountability buddy to get started!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuddyCard(BuildContext context, Map<String, dynamic> buddy, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.levelPurple.withValues(alpha: 0.2),
                child: Text(
                  (buddy['displayName'] as String? ?? '?')[0].toUpperCase(),
                  style: TextStyle(
                    color: AppColors.levelPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      buddy['displayName'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildBuddyStat(Icons.star, 'Lv.${buddy['level']}', AppColors.xpGold),
                        const SizedBox(width: 12),
                        _buildBuddyStat(Icons.local_fire_department, '${buddy['streak']} day', AppColors.streakFire),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () => _showBuddyOptions(context, buddy),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCheckInProgress(buddy, isDark),
        ],
      ),
    );
  }

  Widget _buildBuddyStat(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildCheckInProgress(Map<String, dynamic> buddy, bool isDark) {
    final completed = buddy['completedToday'] ?? 0;
    final total = buddy['totalHabits'] ?? 0;
    final percent = total > 0 ? ((completed / total) * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Progress',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
              Text(
                '$completed/$total completed',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? completed / total : 0,
              minHeight: 6,
              backgroundColor: AppColors.textSecondary.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(
                percent >= 100 ? AppColors.limeGreen : AppColors.levelPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBuddyOptions(BuildContext context, Map<String, dynamic> buddy) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Send Encouragement'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Send encouragement feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh Status'),
              onTap: () {
                Navigator.pop(context);
                _loadLocalBuddies();
              },
            ),
            ListTile(
              leading: Icon(Icons.remove_circle, color: AppColors.healthRed),
              title: Text('Remove ${buddy['displayName']}', style: TextStyle(color: AppColors.healthRed)),
              onTap: () {
                Navigator.pop(context);
                _removeBuddy(buddy['id']);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
