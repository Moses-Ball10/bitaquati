import 'package:cloud_firestore/cloud_firestore.dart';

class Period {
  final String id;
  final String name;
  final int intervalDays;
  final int order;
  final bool isDefault;
  final DateTime createdAt;

  const Period({
    required this.id,
    required this.name,
    required this.intervalDays,
    required this.order,
    this.isDefault = false,
    required this.createdAt,
  });

  Period copyWith({
    String? id,
    String? name,
    int? intervalDays,
    int? order,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Period(
      id: id ?? this.id,
      name: name ?? this.name,
      intervalDays: intervalDays ?? this.intervalDays,
      order: order ?? this.order,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'intervalDays': intervalDays,
      'order': order,
      'isDefault': isDefault,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Period.fromMap(String id, Map<String, dynamic> map) {
    return Period(
      id: id,
      name: map['name'] as String? ?? '',
      intervalDays: map['intervalDays'] as int? ?? 1,
      order: map['order'] as int? ?? 0,
      isDefault: map['isDefault'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Default periods
  static List<Period> get defaults => [
    Period(
      id: 'daily',
      name: 'يومي',
      intervalDays: 1,
      order: 0,
      isDefault: true,
      createdAt: DateTime.now(),
    ),
    Period(
      id: 'weekly',
      name: 'أسبوعي',
      intervalDays: 7,
      order: 1,
      isDefault: true,
      createdAt: DateTime.now(),
    ),
    Period(
      id: 'monthly',
      name: 'شهري',
      intervalDays: 30,
      order: 2,
      isDefault: true,
      createdAt: DateTime.now(),
    ),
  ];

  String get displayInterval {
    if (intervalDays == 1) return 'يومياً';
    if (intervalDays == 7) return 'أسبوعياً';
    if (intervalDays == 30) return 'شهرياً';
    return 'كل $intervalDays يوم';
  }
}
