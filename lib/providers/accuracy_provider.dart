import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard.dart';
import 'periods_provider.dart';
import 'cards_provider.dart';

/// Holds accuracy data for a single category in the current period
class CategoryAccuracy {
  final int totalReviewed;
  final int masteredCount;
  final double accuracy; // 0.0 to 1.0

  const CategoryAccuracy({
    required this.totalReviewed,
    required this.masteredCount,
    required this.accuracy,
  });

  static const empty = CategoryAccuracy(
    totalReviewed: 0,
    masteredCount: 0,
    accuracy: 0.0,
  );
}

/// Compute accuracy for a category within its period window.
/// Looks at cards reviewed within the current period (today for daily, this week, etc.)
final categoryAccuracyProvider = Provider.family<AsyncValue<CategoryAccuracy>,
    ({String periodId, String categoryId, int intervalDays})>((ref, params) {
  final cardsAsync = ref.watch(cardsStreamProvider(
      (periodId: params.periodId, categoryId: params.categoryId)));

  return cardsAsync.whenData((cards) {
    if (cards.isEmpty) return CategoryAccuracy.empty;

  // Determine the period window start
  final now = DateTime.now();
  final windowStart = _periodWindowStart(now, params.intervalDays);

  // Filter cards that were reviewed within this period window
  final reviewedInPeriod = cards.where((card) {
    if (card.lastReviewedAt == null) return false;
    return card.lastReviewedAt!.isAfter(windowStart) ||
        _isSameDay(card.lastReviewedAt!, windowStart);
  }).toList();

  if (reviewedInPeriod.isEmpty) return CategoryAccuracy.empty;

  // Count "good" cards: cards that are either fully mastered, 
  // or have an easeFactor >= 2.5 (meaning the user has been mostly pressing "Remembered")
  final goodCardsCount = reviewedInPeriod
      .where((c) => c.status == CardStatus.mastered || c.easeFactor >= 2.5)
      .length;

  // Accuracy = good cards / total reviewed in period
  final accuracy = reviewedInPeriod.isNotEmpty
      ? goodCardsCount / reviewedInPeriod.length
      : 0.0;

    return CategoryAccuracy(
      totalReviewed: reviewedInPeriod.length,
      masteredCount: goodCardsCount,
      accuracy: accuracy.clamp(0.0, 1.0),
    );
  });
});

/// Get the start of the current period window based on interval days
DateTime _periodWindowStart(DateTime now, int intervalDays) {
  if (intervalDays <= 1) {
    // Daily — start of today
    return DateTime(now.year, now.month, now.day);
  } else if (intervalDays <= 7) {
    // Weekly — start of this week (Saturday for Arabic locale)
    final weekday = now.weekday; // 1=Mon ... 7=Sun
    // Arabic week starts on Saturday (6)
    final daysSinceSaturday = (weekday + 1) % 7;
    return DateTime(now.year, now.month, now.day - daysSinceSaturday);
  } else if (intervalDays <= 31) {
    // Monthly — start of this month
    return DateTime(now.year, now.month, 1);
  } else {
    // Custom — go back intervalDays
    return now.subtract(Duration(days: intervalDays));
  }
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
