import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accountability_service.dart';
import '../router.dart';
import '../services/premium_service.dart';
import '../services/snackbar_service.dart';
import '../theme/colors.dart';
import '../utils/haptics.dart';
import '../utils/input_validation.dart';
import '../widgets/common/confirm_dialog.dart';

class SocialCirclesScreen extends StatefulWidget {
  const SocialCirclesScreen({super.key});

  @override
  State<SocialCirclesScreen> createState() => _SocialCirclesScreenState();
}

class _SocialCirclesScreenState extends State<SocialCirclesScreen> {
  final _emailController = TextEditingController();
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AccountabilityService>().loadBuddies();
    });
  }

  Future<void> _addBuddy() async {
    final email = _emailController.text.trim();
    final emailError = InputValidation.validateEmail(email);
    if (emailError != null) {
      Haptics.error();
      SnackBars.error(context, emailError);
      return;
    }

    final accountability = context.read<AccountabilityService>();
    final premium = context.read<PremiumService>();

    if (!premium.isPremium && accountability.hasBuddy) {
      _showUpgradePrompt();
      return;
    }

    setState(() => _isAdding = true);
    final result = await accountability.addBuddyByEmail(email);
    setState(() => _isAdding = false);

    if (!mounted) return;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    if (result?['error'] != null) {
      Haptics.error();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(result!['error'])),
      );
    } else if (result?['invite_sent'] == true) {
      Haptics.success();
      _emailController.clear();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(
          'Invite sent! ${result!['email']} will be added as your buddy when they join QuestUp.',
        )),
      );
    } else {
      Haptics.success();
      _emailController.clear();
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Buddy added!')),
      );
      // Refresh to show latest data
      await accountability.syncBuddyData();
    }
  }

  Future<void> _removeBuddy(String buddyId) async {
    Haptics.heavy();
    await context.read<AccountabilityService>().removeBuddy(buddyId);
  }

  Future<void> _refresh() async {
    final svc = context.read<AccountabilityService>();
    await svc.loadBuddies();
    await svc.syncBuddyData();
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
            child: const Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pushNamed(RouteName.premium);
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

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('Social Circle'),
        backgroundColor: isDark ? AppColors.darkCard : AppColors.cardBackground,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Consumer<AccountabilityService>(
        builder: (context, accountability, _) {
          final premium = context.watch<PremiumService>();
          final buddies = accountability.buddies;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildAddBuddyCard(isDark, accountability),
                const SizedBox(height: 16),
                _buildBuddiesHeader(premium, buddies.length),
                const SizedBox(height: 12),
                if (accountability.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (buddies.isEmpty)
                  _buildEmptyState()
                else
                  ...buddies.map((buddy) => _buildBuddyCard(context, buddy, isDark)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddBuddyCard(bool isDark, AccountabilityService accountability) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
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
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: 'Enter buddy\'s email',
              prefixIcon: const Icon(Icons.email),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addBuddy(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isAdding ? null : _addBuddy,
              icon: _isAdding
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add),
              label: Text(_isAdding ? 'Adding...' : 'Add to Circle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.limeGreen,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuddiesHeader(PremiumService premium, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$count ${count == 1 ? 'buddy' : 'buddies'}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: premium.isPremium
                ? AppColors.xpGold.withValues(alpha: 0.2)
                : AppColors.textSecondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            premium.isPremium ? '⭐ Premium - Unlimited Buddies' : 'Free - 1 Buddy',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: premium.isPremium ? AppColors.xpGold : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 64, color: AppColors.forTextSecondary(context).withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'No buddies yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.forTextPrimary(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add an accountability buddy using their email — they\'ll see your daily progress and you\'ll see theirs.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.forTextSecondary(context).withValues(alpha: 0.8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuddyCard(BuildContext context, AccountabilityBuddy buddy, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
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
                  buddy.name.isNotEmpty ? buddy.name[0].toUpperCase() : '?',
                  style: const TextStyle(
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
                      buddy.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildBuddyStat(Icons.star, 'Lv.${buddy.level}', AppColors.xpGold),
                        const SizedBox(width: 12),
                        _buildBuddyStat(Icons.local_fire_department, '${buddy.streakDays} day', AppColors.streakFire),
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

  Widget _buildCheckInProgress(AccountabilityBuddy buddy, bool isDark) {
    final completed = buddy.completedToday;
    final total = buddy.totalHabits;
    final percent = total > 0 ? ((completed / total) * 100).round() : 0;
    final isDone = completed >= total && total > 0;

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
                "Today's Progress",
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
              Text(
                total > 0 ? '$completed/$total completed' : 'No habits yet',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDone
                      ? AppColors.limeGreen
                      : (isDark ? Colors.white70 : AppColors.textSecondary),
                ),
              ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 6,
                backgroundColor: AppColors.textSecondary.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation(
                  isDone ? AppColors.limeGreen : AppColors.levelPurple,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showBuddyOptions(BuildContext context, AccountabilityBuddy buddy) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh Status'),
              onTap: () {
                Navigator.pop(context);
                _refresh();
              },
            ),
            ListTile(
              leading: Icon(Icons.remove_circle, color: AppColors.healthRed),
              title: Text('Remove ${buddy.name}', style: TextStyle(color: AppColors.healthRed)),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await ConfirmDialog.show(
                  context,
                  title: 'Remove buddy?',
                  message:
                      "Remove ${buddy.name}? You'll stop seeing their progress, but they can re-invite you.",
                  confirmLabel: 'Remove',
                  isDestructive: true,
                  icon: Icons.person_remove,
                );
                if (confirmed && context.mounted) {
                  await _removeBuddy(buddy.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
