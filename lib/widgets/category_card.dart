import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../models/category.dart' as cat_model;
import '../widgets/progress_bar.dart';

class CategoryCard extends StatelessWidget {
  final cat_model.Category category;
  final String periodName;
  final double? accuracy; // 0.0 to 1.0, null if no reviews yet
  final int? reviewedThisPeriod;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.periodName,
    this.accuracy,
    this.reviewedThisPeriod,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryColor = category.colorValue;
    
    final int effectiveReviewed = reviewedThisPeriod ?? category.reviewedCards;
    final double effectiveProgress = category.totalCards > 0 
        ? effectiveReviewed / category.totalCards 
        : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : categoryColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Color dot
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: categoryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: categoryColor.withValues(alpha: 0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Category name
                  Expanded(
                    child: Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Period badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      periodName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: categoryColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Card count + accuracy row
              Row(
                children: [
                  Icon(
                    Icons.layers_outlined,
                    size: 16,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${category.totalCards} بطاقة',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  // Accuracy badge
                  if (accuracy != null) _buildAccuracyBadge(context, isDark),
                  if (accuracy != null) const SizedBox(width: 10),
                  Text(
                    '$effectiveReviewed/${category.totalCards}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: categoryColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Progress bar
              GradientProgressBar(
                value: effectiveProgress,
                height: 6,
                gradient: [
                  categoryColor.withValues(alpha: 0.6),
                  categoryColor,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccuracyBadge(BuildContext context, bool isDark) {
    final acc = accuracy ?? 0.0;
    final percent = (acc * 100).round();

    // Color based on accuracy level
    final Color bgColor;
    final Color textColor;
    final Color iconColor;

    if (percent >= 80) {
      bgColor = const Color(0xFFF0F9F2);
      textColor = const Color(0xFF236B36);
      iconColor = const Color(0xFF50B870);
    } else if (percent >= 50) {
      bgColor = const Color(0xFFFFF8E1);
      textColor = const Color(0xFF8B6914);
      iconColor = const Color(0xFFFFB300);
    } else {
      bgColor = const Color(0xFFFFF1F0);
      textColor = const Color(0xFFB03A32);
      iconColor = const Color(0xFFEF5350);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.show_chart, size: 13, color: iconColor),
          const SizedBox(width: 3),
          Text(
            '$percent% ${S.accuracy}',
            style: GoogleFonts.tajawal(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
