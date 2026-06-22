import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class Category {
  final String id;
  final String periodId;
  final String name;
  final String color;
  final int totalCards;
  final int reviewedCards;
  final DateTime cycleStart;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.periodId,
    required this.name,
    required this.color,
    this.totalCards = 0,
    this.reviewedCards = 0,
    required this.cycleStart,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? periodId,
    String? name,
    String? color,
    int? totalCards,
    int? reviewedCards,
    DateTime? cycleStart,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      name: name ?? this.name,
      color: color ?? this.color,
      totalCards: totalCards ?? this.totalCards,
      reviewedCards: reviewedCards ?? this.reviewedCards,
      cycleStart: cycleStart ?? this.cycleStart,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'periodId': periodId,
      'name': name,
      'color': color,
      'totalCards': totalCards,
      'reviewedCards': reviewedCards,
      'cycleStart': Timestamp.fromDate(cycleStart),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(
      id: id,
      periodId: map['periodId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      color: map['color'] as String? ?? 'FF5B8DBF',
      totalCards: map['totalCards'] as int? ?? 0,
      reviewedCards: map['reviewedCards'] as int? ?? 0,
      cycleStart: (map['cycleStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  double get progressPercent {
    if (totalCards == 0) return 0.0;
    return (reviewedCards / totalCards).clamp(0.0, 1.0);
  }

  Color get colorValue {
    try {
      return Color(int.parse(color, radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  static String colorToHex(Color color) {
    return color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  }
}
