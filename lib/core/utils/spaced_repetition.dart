import '../constants/app_constants.dart';

/// Simple SM-2 style spaced repetition result.
class SpacedRepetitionResult {
  final double newEaseFactor;
  final int newIntervalDays;
  final DateTime nextReviewAt;

  const SpacedRepetitionResult({
    required this.newEaseFactor,
    required this.newIntervalDays,
    required this.nextReviewAt,
  });
}

class SpacedRepetition {
  SpacedRepetition._();

  /// Called when the user remembers the card.
  /// Increases interval and bumps ease factor.
  static SpacedRepetitionResult remembered({
    required double currentEaseFactor,
    required int currentIntervalDays,
    required int maxIntervalDays,
  }) {
    // Bump ease factor
    final newEase = (currentEaseFactor + AppConstants.easeFactorIncrement)
        .clamp(AppConstants.minEaseFactor, AppConstants.maxEaseFactor);

    // Calculate new interval: multiply by a factor between 1.5 and 2.0
    // based on the ease factor
    final multiplier = AppConstants.intervalMultiplierMin +
        ((newEase - AppConstants.minEaseFactor) /
                (AppConstants.maxEaseFactor - AppConstants.minEaseFactor)) *
            (AppConstants.intervalMultiplierMax -
                AppConstants.intervalMultiplierMin);

    int newInterval = (currentIntervalDays * multiplier).ceil();
    // Cap at the category's period interval
    if (newInterval > maxIntervalDays) {
      newInterval = maxIntervalDays;
    }
    if (newInterval < 1) newInterval = 1;

    return SpacedRepetitionResult(
      newEaseFactor: newEase,
      newIntervalDays: newInterval,
      nextReviewAt: DateTime.now().add(Duration(days: newInterval)),
    );
  }

  /// Called when the user needs more practice.
  /// Resets interval and lowers ease factor.
  static SpacedRepetitionResult needsPractice({
    required double currentEaseFactor,
  }) {
    final newEase = (currentEaseFactor - AppConstants.easeFactorDecrement)
        .clamp(AppConstants.minEaseFactor, AppConstants.maxEaseFactor);

    return SpacedRepetitionResult(
      newEaseFactor: newEase,
      newIntervalDays: 1,
      nextReviewAt: DateTime.now().add(const Duration(days: 1)),
    );
  }
}
