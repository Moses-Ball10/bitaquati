import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';

enum CardStatus {
  newCard,
  learning,
  mastered;

  String get displayName {
    switch (this) {
      case CardStatus.newCard:
        return 'جديدة';
      case CardStatus.learning:
        return 'قيد التعلم';
      case CardStatus.mastered:
        return 'متقنة';
    }
  }

  String get firestoreValue {
    switch (this) {
      case CardStatus.newCard:
        return 'new';
      case CardStatus.learning:
        return 'learning';
      case CardStatus.mastered:
        return 'mastered';
    }
  }

  static CardStatus fromString(String value) {
    switch (value) {
      case 'learning':
        return CardStatus.learning;
      case 'mastered':
        return CardStatus.mastered;
      default:
        return CardStatus.newCard;
    }
  }
}

class Flashcard {
  final String id;
  final String categoryId;
  final String periodId;
  final String front;
  final String back;
  final CardStatus status;
  final DateTime? lastReviewedAt;
  final DateTime nextReviewAt;
  final double easeFactor;
  final int intervalDays;
  final DateTime createdAt;

  const Flashcard({
    required this.id,
    required this.categoryId,
    required this.periodId,
    required this.front,
    required this.back,
    this.status = CardStatus.newCard,
    this.lastReviewedAt,
    required this.nextReviewAt,
    this.easeFactor = AppConstants.initialEaseFactor,
    this.intervalDays = 1,
    required this.createdAt,
  });

  Flashcard copyWith({
    String? id,
    String? categoryId,
    String? periodId,
    String? front,
    String? back,
    CardStatus? status,
    DateTime? lastReviewedAt,
    DateTime? nextReviewAt,
    double? easeFactor,
    int? intervalDays,
    DateTime? createdAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      periodId: periodId ?? this.periodId,
      front: front ?? this.front,
      back: back ?? this.back,
      status: status ?? this.status,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'periodId': periodId,
      'front': front,
      'back': back,
      'status': status.firestoreValue,
      'lastReviewedAt': lastReviewedAt != null
          ? Timestamp.fromDate(lastReviewedAt!)
          : null,
      'nextReviewAt': Timestamp.fromDate(nextReviewAt),
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Flashcard.fromMap(String id, Map<String, dynamic> map) {
    return Flashcard(
      id: id,
      categoryId: map['categoryId'] as String? ?? '',
      periodId: map['periodId'] as String? ?? '',
      front: map['front'] as String? ?? '',
      back: map['back'] as String? ?? '',
      status: CardStatus.fromString(map['status'] as String? ?? 'new'),
      lastReviewedAt: (map['lastReviewedAt'] as Timestamp?)?.toDate(),
      nextReviewAt:
          (map['nextReviewAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      easeFactor:
          (map['easeFactor'] as num?)?.toDouble() ?? AppConstants.initialEaseFactor,
      intervalDays: map['intervalDays'] as int? ?? 1,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isDueForReview {
    return DateTime.now().isAfter(nextReviewAt) ||
        DateTime.now().isAtSameMomentAs(nextReviewAt) ||
        _isSameDay(DateTime.now(), nextReviewAt);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
