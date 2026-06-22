import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class GradientProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double height;
  final List<Color>? gradient;
  final Color? backgroundColor;
  final Duration animationDuration;
  final bool showPercentage;

  const GradientProgressBar({
    super.key,
    required this.value,
    this.height = 8.0,
    this.gradient,
    this.backgroundColor,
    this.animationDuration = const Duration(milliseconds: 600),
    this.showPercentage = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = gradient ??
        (isDark ? AppColors.progressGradientDark : AppColors.progressGradient);
    final bgColor = backgroundColor ??
        (isDark
            ? AppColors.primaryLight.withValues(alpha: 0.1)
            : AppColors.primary.withValues(alpha: 0.1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                // Background
                Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
                // Filled portion
                AnimatedFractionallySizedBox(
                  duration: animationDuration,
                  curve: Curves.easeInOut,
                  widthFactor: value.clamp(0.0, 1.0),
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colors,
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                      ),
                      borderRadius: BorderRadius.circular(height / 2),
                      boxShadow: [
                        BoxShadow(
                          color: colors.last.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showPercentage) ...[
          const SizedBox(height: 4),
          Text(
            '${(value * 100).round()}%',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ],
    );
  }
}

class CircularProgressIndicatorWidget extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color? progressColor;
  final Color? backgroundColor;
  final Widget? child;

  const CircularProgressIndicatorWidget({
    super.key,
    required this.value,
    this.size = 140.0,
    this.strokeWidth = 12.0,
    this.progressColor,
    this.backgroundColor,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = progressColor ??
        (isDark ? AppColors.primaryLight : AppColors.primary);
    final bgColor = backgroundColor ??
        (isDark
            ? AppColors.primaryLight.withValues(alpha: 0.1)
            : AppColors.primary.withValues(alpha: 0.1));

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation(bgColor),
            ),
          ),
          // Progress circle
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            builder: (context, animValue, _) {
              return SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: animValue,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              );
            },
          ),
          // Center content
          ?child,
        ],
      ),
    );
  }
}
