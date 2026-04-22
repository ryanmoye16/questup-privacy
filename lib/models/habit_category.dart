import 'package:flutter/material.dart';

class HabitCategory {
  final String id;
  final String name;
  final String icon;
  final int colorValue;
  final int order;

  Color get color => Color(colorValue);

  const HabitCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorValue,
    this.order = 0,
  });

  HabitCategory copyWith({
    String? name,
    String? icon,
    int? colorValue,
    int? order,
  }) {
    return HabitCategory(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': colorValue,
    'order': order,
  };

  factory HabitCategory.fromJson(Map<String, dynamic> json) => HabitCategory(
    id: json['id'],
    name: json['name'],
    icon: json['icon'],
    colorValue: json['color'],
    order: json['order'] ?? 0,
  );
}

class DefaultCategories {
  static const health = HabitCategory(
    id: 'health',
    name: 'Health',
    icon: '❤️',
    colorValue: 0xFFEF4444,
    order: 0,
  );

  static const fitness = HabitCategory(
    id: 'fitness',
    name: 'Fitness',
    icon: '💪',
    colorValue: 0xFF10B981,
    order: 1,
  );

  static const mindfulness = HabitCategory(
    id: 'mindfulness',
    name: 'Mindfulness',
    icon: '🧘',
    colorValue: 0xFF8B5CF6,
    order: 2,
  );

  static const productivity = HabitCategory(
    id: 'productivity',
    name: 'Productivity',
    icon: '🎯',
    colorValue: 0xFFF59E0B,
    order: 3,
  );

  static const learning = HabitCategory(
    id: 'learning',
    name: 'Learning',
    icon: '📚',
    colorValue: 0xFF3B82F6,
    order: 4,
  );

  static const social = HabitCategory(
    id: 'social',
    name: 'Social',
    icon: '👥',
    colorValue: 0xFFEC4899,
    order: 5,
  );

  static const finance = HabitCategory(
    id: 'finance',
    name: 'Finance',
    icon: '💰',
    colorValue: 0xFF14B8A6,
    order: 6,
  );

  static const home = HabitCategory(
    id: 'home',
    name: 'Home',
    icon: '🏠',
    colorValue: 0xFFF97316,
    order: 7,
  );

  static const creative = HabitCategory(
    id: 'creative',
    name: 'Creative',
    icon: '🎨',
    colorValue: 0xFF6366F1,
    order: 8,
  );

  static const other = HabitCategory(
    id: 'other',
    name: 'Other',
    icon: '✨',
    colorValue: 0xFF6B7280,
    order: 9,
  );

  static List<HabitCategory> get all => [
    health,
    fitness,
    mindfulness,
    productivity,
    learning,
    social,
    finance,
    home,
    creative,
    other,
  ];
}
