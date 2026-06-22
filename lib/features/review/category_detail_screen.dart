import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../models/period.dart';
import '../../models/category.dart' as cat_model;
import '../../models/flashcard.dart';
import '../../providers/cards_provider.dart';
import '../../providers/categories_provider.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/empty_state.dart';
import 'review_session_screen.dart';
import '../add_card/add_card_screen.dart';

class CategoryDetailScreen extends ConsumerWidget {
  final cat_model.Category category;
  final Period period;

  const CategoryDetailScreen({
    super.key,
    required this.category,
    required this.period,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(cardsStreamProvider(
        (periodId: period.id, categoryId: category.id)));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                _confirmDeleteCategory(context, ref);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text(S.deleteCategory,
                        style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: cardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${S.error}: $e')),
        data: (cards) {
          if (cards.isEmpty) {
            return EmptyStateWidget(
              title: S.noCards,
              subtitle: S.noCardsHint,
              icon: Icons.layers_outlined,
              actionLabel: S.addCard,
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddCardScreen(
                      initialPeriodId: period.id,
                      initialCategoryId: category.id,
                    ),
                  ),
                );
              },
            );
          }

          final dueCards = cards.where((c) => c.isDueForReview).toList();

          return Column(
            children: [
              // Category header with progress
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      category.colorValue.withValues(alpha: 0.15),
                      isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: category.colorValue.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: category.colorValue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          period.name,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: category.colorValue,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          '${cards.length} ${S.card}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GradientProgressBar(
                      value: category.progressPercent,
                      height: 10,
                      gradient: [
                        category.colorValue.withValues(alpha: 0.5),
                        category.colorValue,
                      ],
                      showPercentage: true,
                    ),
                    const SizedBox(height: 16),
                    // Start Review button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: dueCards.isNotEmpty
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ReviewSessionScreen(
                                      cards: dueCards,
                                      category: category,
                                      period: period,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: category.colorValue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          dueCards.isNotEmpty
                              ? '${S.startReview} (${dueCards.length})'
                              : S.allCardsMastered,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Card list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return _buildCardTile(context, ref, card, isDark);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddCardScreen(
                initialPeriodId: period.id,
                initialCategoryId: category.id,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCardTile(
      BuildContext context, WidgetRef ref, Flashcard card, bool isDark) {
    return Dismissible(
      key: Key(card.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text(S.deleteCard),
            content: const Text(S.deleteCardConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(S.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(S.delete,
                    style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref
            .read(cardsProvider)
            .deleteCard(period.id, category.id, card.id);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status indicator
            Container(
              width: 8,
              height: 40,
              decoration: BoxDecoration(
                color: _statusColor(card.status),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.front,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card.back,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Status badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _statusColor(card.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                card.status.displayName,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _statusColor(card.status),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(CardStatus status) {
    switch (status) {
      case CardStatus.newCard:
        return AppColors.primary;
      case CardStatus.learning:
        return AppColors.warning;
      case CardStatus.mastered:
        return AppColors.success;
    }
  }

  void _confirmDeleteCategory(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(S.deleteCategory),
        content: const Text(S.deleteCategoryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(S.cancel),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(categoriesProvider)
                  .deleteCategory(period.id, category.id);
              Navigator.pop(ctx);
              Navigator.of(context).pop();
            },
            child:
                const Text(S.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
