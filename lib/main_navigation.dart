import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/quest_chain_list_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/social_circles_screen.dart';
import 'screens/insights_screen.dart';
import 'theme/colors.dart';
import 'utils/haptics.dart';

/// Custom tab body that only builds tabs the user has visited.
/// Preserves state across switches (like `IndexedStack`) but avoids
/// building and retaining all 6 screens at startup.
class _LazyTabScaffold extends StatefulWidget {
  const _LazyTabScaffold({
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<_LazyTabScaffold> createState() => _LazyTabScaffoldState();
}

class _LazyTabScaffoldState extends State<_LazyTabScaffold> {
  late final List<bool> _built;

  @override
  void initState() {
    super.initState();
    _built = List<bool>.filled(widget.children.length, false);
    _built[widget.index] = true;
  }

  @override
  void didUpdateWidget(covariant _LazyTabScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index < _built.length && !_built[widget.index]) {
      if (mounted) setState(() => _built[widget.index] = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (int i = 0; i < widget.children.length; i++)
          if (_built[i])
            Offstage(
              offstage: i != widget.index,
              child: widget.children[i],
            ),
      ],
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    QuestChainListScreen(),
    InsightsScreen(),
    SocialCirclesScreen(),
    CalendarScreen(),
    ProfileScreen(),
  ];

  // Themed tab labels - clear and expressive
  final List<String> _tabLabels = ['Home', 'Quests', 'Insights', 'Buddies', 'Calendar', 'Profile'];
  
  // Themed icons - diegetic RPG objects
  final List<IconData> _tabIcons = [
    Icons.local_fire_department_rounded,  // Fire = warmth/home
    Icons.map_rounded,                     // Quest map
    Icons.auto_stories_rounded,            // Tome/insights
    Icons.shield_rounded,                  // Shield = protection/buddies
    Icons.nightlight_round,                // Moon = calendar/time
    Icons.workspace_premium_rounded,       // Crown = profile/achievement
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _LazyTabScaffold(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.parchmentCardDark
              : AppColors.parchmentCardLight,
          boxShadow: [
            BoxShadow(
              color: AppColors.goldPrimary.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: AppColors.goldPrimary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, _tabIcons[0], _tabLabels[0]),
                _buildNavItem(1, _tabIcons[1], _tabLabels[1]),
                _buildNavItem(2, _tabIcons[2], _tabLabels[2]),
                _buildNavItem(3, _tabIcons[3], _tabLabels[3]),
                _buildNavItem(4, _tabIcons[4], _tabLabels[4]),
                _buildNavItem(5, _tabIcons[5], _tabLabels[5]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final goldColor = AppColors.goldPrimary;

    return Expanded(
      child: Semantics(
        label: '$label tab${isSelected ? ', selected' : ''}',
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: () {
            if (_currentIndex != index) {
              Haptics.selection();
              if (mounted) setState(() => _currentIndex = index);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? goldColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(
                      color: goldColor.withValues(alpha: 0.4),
                      width: 1,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? goldColor
                      : (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textWarmSecondaryLight
                          : AppColors.textWarmSecondaryDark),
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? goldColor
                        : (Theme.of(context).brightness == Brightness.dark
                            ? AppColors.textWarmSecondaryLight
                            : AppColors.textWarmSecondaryDark),
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}