import 'package:cloud_firestore/cloud_firestore.dart';

class StatsSnapshot {
  final String categoryId;
  final String date; // YYYY-MM-DD
  final double progressPercent;
  final int totalCards;
  final int reviewedCards;

  const StatsSnapshot({
    required this.categoryId,
    required this.date,
    required this.progressPercent,
    required this.totalCards,
    required this.reviewedCards,
  });

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'progressPercent': progressPercent,
      'totalCards': totalCards,
      'reviewedCards': reviewedCards,
      'timestamp': Timestamp.now(),
    };
  }

  factory StatsSnapshot.fromMap(String categoryId, Map<String, dynamic> map) {
    return StatsSnapshot(
      categoryId: categoryId,
      date: '',
      progressPercent: (map['progressPercent'] as num?)?.toDouble() ?? 0.0,
      totalCards: map['totalCards'] as int? ?? 0,
      reviewedCards: map['reviewedCards'] as int? ?? 0,
    );
  }
}
