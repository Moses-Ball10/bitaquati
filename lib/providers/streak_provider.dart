import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';

class StreakState {
  final int currentStreak;
  final int bestStreak;
  final String lastReviewDate;

  const StreakState({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastReviewDate = '',
  });

  StreakState copyWith({
    int? currentStreak,
    int? bestStreak,
    String? lastReviewDate,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastReviewDate: lastReviewDate ?? this.lastReviewDate,
    );
  }
}

final streakProvider =
    StateNotifierProvider<StreakNotifier, StreakState>((ref) {
  return StreakNotifier();
});

class StreakNotifier extends StateNotifier<StreakState> {
  StreakNotifier() : super(const StreakState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(AppConstants.streakCountKey) ?? 0;
    final best = prefs.getInt(AppConstants.bestStreakKey) ?? 0;
    final lastDate = prefs.getString(AppConstants.lastReviewDateKey) ?? '';

    // Check if streak should be broken (missed a day)
    if (lastDate.isNotEmpty) {
      final today = AppDateUtils.dateKey(DateTime.now());
      final yesterday = AppDateUtils.dateKey(
          DateTime.now().subtract(const Duration(days: 1)));

      if (lastDate != today && lastDate != yesterday) {
        // Streak broken
        state = StreakState(
          currentStreak: 0,
          bestStreak: best,
          lastReviewDate: lastDate,
        );
        await prefs.setInt(AppConstants.streakCountKey, 0);
        return;
      }
    }

    state = StreakState(
      currentStreak: current,
      bestStreak: best,
      lastReviewDate: lastDate,
    );
  }

  Future<void> recordReview() async {
    final prefs = await SharedPreferences.getInstance();
    final today = AppDateUtils.dateKey(DateTime.now());

    if (state.lastReviewDate == today) return; // Already recorded today

    int newStreak = state.currentStreak + 1;
    int newBest = newStreak > state.bestStreak ? newStreak : state.bestStreak;

    state = StreakState(
      currentStreak: newStreak,
      bestStreak: newBest,
      lastReviewDate: today,
    );

    await prefs.setInt(AppConstants.streakCountKey, newStreak);
    await prefs.setInt(AppConstants.bestStreakKey, newBest);
    await prefs.setString(AppConstants.lastReviewDateKey, today);
  }
}
