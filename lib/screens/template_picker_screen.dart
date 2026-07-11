import 'package:flutter/material.dart';
import '../models/habit_template.dart';
import '../theme/colors.dart';

class TemplatePickerScreen extends StatefulWidget {
  const TemplatePickerScreen({super.key});

  @override
  State<TemplatePickerScreen> createState() => _TemplatePickerScreenState();
}

class _TemplatePickerScreenState extends State<TemplatePickerScreen> {
  String _searchQuery = '';
  String? _selectedTag;
  int? _selectedType;

  List<HabitTemplate> get _filteredTemplates {
    var templates = HabitTemplates.all;
    
    if (_searchQuery.isNotEmpty) {
      templates = HabitTemplates.search(_searchQuery);
    }
    
    if (_selectedTag != null) {
      templates = templates.where((t) => t.tags.contains(_selectedTag)).toList();
    }
    
    if (_selectedType != null) {
      templates = templates.where((t) => t.typeIndex == _selectedType).toList();
    }
    
    return templates;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Choose Template'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(
            child: _filteredTemplates.isEmpty
                ? _buildEmptyState()
                : _buildTemplateGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
      onChanged: (value) {
        if (mounted) setState(() => _searchQuery = value);
      },
        decoration: InputDecoration(
          hintText: 'Search templates...',
          prefixIcon: Icon(Icons.search, color: AppColors.forTextSecondary(context)),
          filled: true,
          fillColor: AppColors.cardBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('All', null),
          const SizedBox(width: 8),
          _buildFilterChip('Daily', 0),
          const SizedBox(width: 8),
          _buildFilterChip('Weekly', 1),
          const SizedBox(width: 8),
          _buildFilterChip('To-Do', 2),
          const SizedBox(width: 16),
          Container(
            width: 1,
            height: 24,
            color: AppColors.textSecondary.withValues(alpha: 0.2),
          ),
          const SizedBox(width: 8),
          _buildTagFilterChip('Morning', 'morning'),
          const SizedBox(width: 8),
          _buildTagFilterChip('Fitness', 'fitness'),
          const SizedBox(width: 8),
          _buildTagFilterChip('Health', 'health'),
          const SizedBox(width: 8),
          _buildTagFilterChip('Mindfulness', 'mindfulness'),
          const SizedBox(width: 8),
          _buildTagFilterChip('Productivity', 'productivity'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int? typeIndex) {
    final isSelected = _selectedType == typeIndex && _selectedTag == null;
    return GestureDetector(
      onTap: () {
        if (mounted) setState(() {
          _selectedType = typeIndex;
          _selectedTag = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.limeGreen : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.limeGreen : AppColors.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.forTextPrimary(context),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTagFilterChip(String label, String tag) {
    final isSelected = _selectedTag == tag;
    return GestureDetector(
      onTap: () {
        if (mounted) setState(() {
          _selectedTag = tag;
          _selectedType = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.levelPurple : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.levelPurple : AppColors.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.forTextPrimary(context),
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.forTextSecondary(context).withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No templates found',
            style: TextStyle(
              color: AppColors.forTextSecondary(context),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _filteredTemplates.length,
      itemBuilder: (context, index) {
        return _buildTemplateCard(_filteredTemplates[index]);
      },
    );
  }

  Widget _buildTemplateCard(HabitTemplate template) {
    return GestureDetector(
      onTap: () => _selectTemplate(template),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.limeGreen.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  template.icon,
                  style: const TextStyle(fontSize: 28),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTypeColor(template.typeIndex).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getTypeLabel(template.typeIndex),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getTypeColor(template.typeIndex),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              template.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                template.description,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.forTextSecondary(context),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: template.tags.take(2).map((tag) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.levelPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.levelPurple,
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(int typeIndex) {
    switch (typeIndex) {
      case 0:
        return AppColors.limeGreen;
      case 1:
        return AppColors.cyan;
      case 2:
        return AppColors.levelPurple;
      default:
        return AppColors.limeGreen;
    }
  }

  String _getTypeLabel(int typeIndex) {
    switch (typeIndex) {
      case 0:
        return 'Daily';
      case 1:
        return 'Weekly';
      case 2:
        return 'To-Do';
      default:
        return 'Daily';
    }
  }

  void _selectTemplate(HabitTemplate template) {
    Navigator.of(context).pop(template);
  }
}
