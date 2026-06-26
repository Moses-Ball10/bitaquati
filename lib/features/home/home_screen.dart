import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../models/period.dart';
import '../../models/category.dart' as cat_model;
import '../../providers/periods_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/streak_provider.dart';
import '../../providers/accuracy_provider.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/category_card.dart';
import '../../widgets/empty_state.dart';
import '../../core/utils/date_utils.dart';
import '../add_card/add_card_screen.dart';
import '../review/category_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodsAsync = ref.watch(periodsStreamProvider);
    final allCatsAsync = ref.watch(allCategoriesStreamProvider);
    final streak = ref.watch(streakProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: periodsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('${S.error}: $e')),
          data: (periods) {
            return allCatsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('${S.error}: $e')),
              data: (allCategories) {
                if (allCategories.isEmpty) {
                  return EmptyStateWidget(
                    title: S.emptyDashboard,
                    subtitle: S.emptyDashboardHint,
                    icon: Icons.school_outlined,
                    actionLabel: S.addCard,
                    onAction: () => _navigateToAddCard(context),
                  );
                }
                return _buildDashboard(
                    context, ref, periods, allCategories, streak, isDark);
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddCard(context),
        icon: const Icon(Icons.add),
        label: const Text(S.addCard),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    List<Period> periods,
    List<cat_model.Category> allCategories,
    StreakState streak,
    bool isDark,
  ) {
    // Calculate overall progress
    int totalCards = 0;
    int reviewedCards = 0;

    for (final cat in allCategories) {
      final period = periods.firstWhere(
        (p) => p.id == cat.periodId,
        orElse: () => Period.defaults.first,
      );
      totalCards += cat.totalCards;

      if (AppDateUtils.shouldResetCycle(cat.cycleStart, period.intervalDays)) {
        // Trigger a background reset
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(categoriesProvider).resetCycleIfNeeded(period.id, cat, period.intervalDays);
        });
      } else {
        reviewedCards += cat.reviewedCards;
      }
    }

    final overallProgress = totalCards > 0 ? reviewedCards / totalCards : 0.0;

    return CustomScrollView(
      slivers: [
        // Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text(
                  S.appName,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                // Streak badge
                if (streak.currentStreak > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.shade400,
                          Colors.deepOrange.shade400,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 4),
                        Text(
                          '${streak.currentStreak}',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Overall progress card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          AppColors.primaryContainerDark,
                          AppColors.surfaceDark,
                        ]
                      : [
                          AppColors.primaryContainer,
                          AppColors.surfaceLight,
                        ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Circular progress
                  CircularProgressIndicatorWidget(
                    value: overallProgress,
                    size: 100,
                    strokeWidth: 10,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${(overallProgress * 100).round()}%',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Stats
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.overallProgress,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        _buildStatRow(
                            context, S.reviewed, '$reviewedCards', isDark),
                        const SizedBox(height: 4),
                        _buildStatRow(
                            context,
                            S.remaining,
                            '${totalCards - reviewedCards}',
                            isDark),
                        const SizedBox(height: 4),
                        _buildStatRow(
                            context, S.total, '$totalCards ${S.card}', isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Categories grouped by period
        ...periods.map((period) {
          final periodCats = allCategories
              .where((c) => c.periodId == period.id)
              .toList();

          if (periodCats.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

          return SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        period.name,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${period.displayInterval})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                ...periodCats.map((cat) {
                  return _CategoryCardWithAccuracy(
                    category: cat,
                    period: period,
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          );
        }),
        // Bottom spacer for FAB
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildStatRow(
      BuildContext context, String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isDark ? AppColors.primaryLight : AppColors.primary,
              ),
        ),
      ],
    );
  }

  void _navigateToAddCard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddCardScreen()),
    );
  }
}

class _CategoryCardWithAccuracy extends ConsumerWidget {
  final cat_model.Category category;
  final Period period;

  const _CategoryCardWithAccuracy({
    required this.category,
    required this.period,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accuracyAsync = ref.watch(categoryAccuracyProvider((
      periodId: period.id,
      categoryId: category.id,
      intervalDays: period.intervalDays,
    )));

    final needsReset = AppDateUtils.shouldResetCycle(category.cycleStart, period.intervalDays);
    final fallbackReviewed = needsReset ? 0 : category.reviewedCards;

    return CategoryCard(
      category: category,
      periodName: period.name,
      accuracy: accuracyAsync.valueOrNull?.accuracy,
      reviewedThisPeriod: accuracyAsync.valueOrNull?.totalReviewed ?? fallbackReviewed,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CategoryDetailScreen(
              category: category,
              period: period,
            ),
          ),
        );
      },
    );
  }
}
