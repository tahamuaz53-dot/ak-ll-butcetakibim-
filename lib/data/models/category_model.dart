import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  Color get color => Color(colorValue);

  CategoryModel copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    bool? isDefault,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'isDefault': isDefault,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  static CategoryModel fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        name: json['name'] as String,
        iconKey: json['iconKey'] as String,
        colorValue: json['colorValue'] as int,
        isDefault: json['isDefault'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
      );

  static List<CategoryModel> defaults({required DateTime now}) {
    const uuid = Uuid();
    final base = now;
    return [
      _d(uuid.v4(), 'Market', 'shopping_cart', 0xFF2563EB, base),
      _d(uuid.v4(), 'Ulaşım', 'directions_bus', 0xFF0EA5E9, base),
      _d(uuid.v4(), 'Fatura', 'receipt_long', 0xFF7C3AED, base),
      _d(uuid.v4(), 'Eğlence', 'movie', 0xFFF97316, base),
      _d(uuid.v4(), 'Sağlık', 'health_and_safety', 0xFFEF4444, base),
      _d(uuid.v4(), 'Kira', 'home', 0xFF334155, base),
      _d(uuid.v4(), 'Maaş', 'payments', 0xFF16A34A, base),
      _d(uuid.v4(), 'Diğer', 'category', 0xFF64748B, base),
    ];
  }

  static CategoryModel _d(String id, String name, String iconKey, int colorValue, DateTime now) => CategoryModel(
        id: id,
        name: name,
        iconKey: iconKey,
        colorValue: colorValue,
        isDefault: true,
        createdAt: now,
        updatedAt: now,
      );
}
