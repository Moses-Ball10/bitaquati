class AppConstants {
  AppConstants._();

  // ── Sizes ──
  static const double borderRadius = 16.0;
  static const double borderRadiusSmall = 12.0;
  static const double borderRadiusTiny = 8.0;
  static const double progressBarHeight = 8.0;
  static const double progressBarHeightLarge = 12.0;
  static const double circularProgressSize = 140.0;
  static const double cardElevation = 2.0;
  static const double spacing = 8.0;
  static const double spacingSmall = 4.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingXLarge = 32.0;

  // ── Animation Durations ──
  static const Duration flipDuration = Duration(milliseconds: 400);
  static const Duration progressAnimDuration = Duration(milliseconds: 600);
  static const Duration fadeInDuration = Duration(milliseconds: 300);
  static const Duration slideInDuration = Duration(milliseconds: 350);

  // ── Spaced Repetition ──
  static const double initialEaseFactor = 2.5;
  static const double minEaseFactor = 1.3;
  static const double maxEaseFactor = 3.0;
  static const double easeFactorIncrement = 0.1;
  static const double easeFactorDecrement = 0.2;
  static const double intervalMultiplierMin = 1.5;
  static const double intervalMultiplierMax = 2.0;

  // ── Default Periods ──
  static const int dailyIntervalDays = 1;
  static const int weeklyIntervalDays = 7;
  static const int monthlyIntervalDays = 30;

  // ── SharedPreferences Keys ──
  static const String themeModeKey = 'theme_mode';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String streakCountKey = 'streak_count';
  static const String bestStreakKey = 'best_streak';
  static const String lastReviewDateKey = 'last_review_date';

  // ── Firestore Collections ──
  static const String usersCollection = 'users';
  static const String periodsCollection = 'periods';
  static const String categoriesCollection = 'categories';
  static const String cardsCollection = 'cards';
  static const String statsSnapshotsCollection = 'statsSnapshots';
}
