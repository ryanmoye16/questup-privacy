import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

class HabitCategory {
  final String id;
  final String name;
  final String icon;
  final Color color;
  final int order;

  const HabitCategory({
    String? id,
    required this.name,
    required this.icon,
    required this.color,
    this.order = 0,
  }) : id = id ?? const Uuid().v4();

  HabitCategory copyWith({
    String? name,
    String? icon,
    Color? color,
    int? order,
  }) {
    return HabitCategory(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': color.value,
    'order': order,
  };

  factory HabitCategory.fromJson(Map<String, dynamic> json) => HabitCategory(
    id: json['id'],
    name: json['name'],
    icon: json['icon'],
    color: Color(json['color']),
    order: json['order'] ?? 0,
  );
}

class DefaultCategories {
  static const health = HabitCategory(
    id: 'health',
    name: 'Health',
    icon: '❤️',
    color: Color(0xFFEF4444),
    order: 0,
  );

  static const fitness = HabitCategory(
    id: 'fitness',
    name: 'Fitness',
    icon: '💪',
    color: Color(0xFF10B981),
    order: 1,
  );

  static const mindfulness = HabitCategory(
    id: 'mindfulness',
    name: 'Mindfulness',
    icon: '🧘',
    color: Color(0xFF8B5CF6),
    order: 2,
  );

  static const productivity = HabitCategory(
    id: 'productivity',
    name: 'Productivity',
    icon: '🎯',
    color: Color(0xFFF59E0B),
    order: 3,
  );

  static const learning = HabitCategory(
    id: 'learning',
    name: 'Learning',
    icon: '📚',
    color: Color(0xFF3B82F6),
    order: 4,
  );

  static const social = HabitCategory(
    id: 'social',
    name: 'Social',
    icon: '👥',
    color: Color(0xFFEC4899),
    order: 5,
  );

  static const finance = HabitCategory(
    id: 'finance',
    name: 'Finance',
    icon: '💰',
    color: Color(0xFF14B8A6),
    order: 6,
  );

  static const home = HabitCategory(
    id: 'home',
    name: 'Home',
    icon: '🏠',
    color: Color(0xFFF97316),
    order: 7,
  );

  static const creative = HabitCategory(
    id: 'creative',
    name: 'Creative',
    icon: '🎨',
    color: Color(0xFF6366F1),
    order: 8,
  );

  static const other = HabitCategory(
    id: 'other',
    name: 'Other',
    icon: '✨',
    color: Color(0xFF6B7280),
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
