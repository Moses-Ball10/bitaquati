import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../models/period.dart';
import '../../models/category.dart' as cat_model;
import '../../models/flashcard.dart';
import '../../providers/cards_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/streak_provider.dart';
import '../../widgets/progress_bar.dart';

/// Convert integer to Arabic-Indic numerals (٠١٢٣٤٥٦٧٨٩)
String _toArabicNumerals(int number) {
  const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((d) {
    final digit = int.tryParse(d);
    return digit != null ? arabicDigits[digit] : d;
  }).join();
}

class ReviewSessionScreen extends ConsumerStatefulWidget {
  final List<Flashcard> cards;
  final cat_model.Category category;
  final Period period;

  const ReviewSessionScreen({
    super.key,
    required this.cards,
    required this.category,
    required this.period,
  });

  @override
  ConsumerState<ReviewSessionScreen> createState() =>
      _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends ConsumerState<ReviewSessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  bool _showFront = true;
  bool _isFlipped = false;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();

    // Flip animation — 550ms, easeInOut
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _flipController.addListener(() {
      if (_flipController.value > 0.5 && _showFront) {
        setState(() => _showFront = false);
      } else if (_flipController.value < 0.5 && !_showFront) {
        setState(() => _showFront = true);
      }
    });

    // Slide transition for next card (start completed so first card is visible)
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
      value: 1.0,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    // Start session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reviewSessionProvider.notifier).startSession(widget.cards);
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isAnimating || _isFlipped) return;
    _isAnimating = true;
    _flipController.forward().then((_) {
      _isAnimating = false;
      setState(() => _isFlipped = true);
    });
    ref.read(reviewSessionProvider.notifier).flipCard();
  }

  void _resetAndAdvance() {
    setState(() {
      _showFront = true;
      _isFlipped = false;
    });
    _flipController.reset();
    // Play slide-in animation for next card
    _slideController.reset();
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(reviewSessionProvider);
    final catColor = widget.category.colorValue;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (session.isComplete) {
      return _buildCompletionScreen(context, session);
    }

    final currentCard = session.currentCard;
    if (currentCard == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(S.reviewSession),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, size: 26),
            onPressed: () {
              ref.read(reviewSessionProvider.notifier).endSession();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 4),
              // ── Top bar: category badge + progress ──
              _buildTopBar(context, session, catColor),
              const SizedBox(height: 16),
              // ── Flip card ──
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: GestureDetector(
                    onTap: _flipCard,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, child) {
                        final angle = _flipAnimation.value * math.pi;
                        final isFront = _flipAnimation.value < 0.5;

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          child: isFront
                              ? _buildFrontFace(currentCard, catColor, isDark)
                              : Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(math.pi),
                                  child:
                                      _buildBackFace(currentCard, isDark),
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ── Tap hint (hidden after flip) ──
              if (!_isFlipped)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh, size: 16, color: Colors.grey.shade500),
                    const SizedBox(width: 6),
                    Text(
                      'اضغط على البطاقة لقلبها',
                      style: GoogleFonts.tajawal(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              // ── Action buttons (visible after flip) ──
              if (_isFlipped)
                _buildActionButtons(context, currentCard),
              const SizedBox(height: 16),
              // ── Dot progress row ──
              _buildDotProgress(session, catColor),
              const SizedBox(height: 8),
              // ── Card counter ──
              Text(
                'البطاقة ${_toArabicNumerals(session.currentIndex + 1)} من ${_toArabicNumerals(session.totalCards)}',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top bar ──
  Widget _buildTopBar(
      BuildContext context, ReviewSession session, Color catColor) {
    return Row(
      children: [
        // Category badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: catColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: catColor.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: catColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.category.name,
                style: GoogleFonts.tajawal(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: catColor,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        // Progress counter + bar
        Row(
          children: [
            Text(
              '${_toArabicNumerals(session.currentIndex + 1)} / ${_toArabicNumerals(session.totalCards)}',
              style: GoogleFonts.tajawal(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: catColor,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 80,
              child: GradientProgressBar(
                value: session.progress,
                height: 6,
                gradient: [catColor.withValues(alpha: 0.6), catColor],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Front face ──
  Widget _buildFrontFace(Flashcard card, Color catColor, bool isDark) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 340),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2E3D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Front label pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: catColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              S.frontSide,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: catColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Front text (Arabic, large, bold)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              card.front,
              style: GoogleFonts.tajawal(
                fontSize: 54,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: isDark ? const Color(0xFFE8F0F8) : null,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  // ── Back face ──
  Widget _buildBackFace(Flashcard card, bool isDark) {
    final bgColor = isDark ? const Color(0xFF1E3A5F) : const Color(0xFFEEF4FF);
    final textColor = isDark ? const Color(0xFF8EC5FC) : const Color(0xFF2B5EA7);
    final borderColor = isDark ? const Color(0xFF3A6B9F) : const Color(0xFFB3CEFF);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 340),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2E3D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Back label pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              S.backSide,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Back text (translation, semi-bold)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              card.back,
              style: GoogleFonts.tajawal(
                fontSize: 46,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: isDark ? const Color(0xFFE8F0F8) : null,
              ),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
            ),
          ),
        ],
      ),
    );
  }

  // ── Action buttons ──
  Widget _buildActionButtons(BuildContext context, Flashcard card) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          // "تحتاج مراجعة" — red tint
          Expanded(
            child: _buildActionBtn(
              label: S.needsPractice,
              icon: Icons.refresh,
              bgColor: const Color(0xFFFFF1F0),
              textColor: const Color(0xFFB03A32),
              borderColor: const Color(0xFFFFB3AE),
              onTap: () async {
                await ref.read(cardsProvider).markNeedsPractice(
                      periodId: widget.period.id,
                      categoryId: widget.category.id,
                      card: card,
                    );
                ref.read(reviewSessionProvider.notifier).markNeedsPractice();
                ref.read(streakProvider.notifier).recordReview();
                _resetAndAdvance();
              },
            ),
          ),
          const SizedBox(width: 12),
          // "أتذكرها" — green tint
          Expanded(
            child: _buildActionBtn(
              label: S.remembered,
              icon: Icons.check,
              bgColor: const Color(0xFFF0F9F2),
              textColor: const Color(0xFF236B36),
              borderColor: const Color(0xFFA8DDB5),
              onTap: () async {
                await ref.read(cardsProvider).markRemembered(
                      periodId: widget.period.id,
                      categoryId: widget.category.id,
                      card: card,
                      maxIntervalDays: widget.period.intervalDays,
                    );
                ref.read(reviewSessionProvider.notifier).markRemembered();
                ref.read(streakProvider.notifier).recordReview();
                _resetAndAdvance();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: textColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.tajawal(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Dot progress ──
  Widget _buildDotProgress(ReviewSession session, Color catColor) {
    const doneColor = Color(0xFF50B870);
    final upcomingColor = Colors.grey.shade300;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(session.totalCards, (i) {
        final isDone = i < session.currentIndex;
        final isCurrent = i == session.currentIndex;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isCurrent ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: isDone
                  ? doneColor
                  : isCurrent
                      ? catColor
                      : upcomingColor,
              borderRadius: BorderRadius.circular(isCurrent ? 4 : 3),
            ),
          ),
        );
      }),
    );
  }

  // ── Completion screen ──
  Widget _buildCompletionScreen(BuildContext context, ReviewSession session) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalReviewed = session.rememberedCount + session.practiceCount;
    final rememberedPercent =
        totalReviewed > 0 ? session.rememberedCount / totalReviewed : 0.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Celebration
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFF0F9F2),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: isDark ? const Color(0xFF3A6B9F) : const Color(0xFFA8DDB5), width: 2),
                  ),
                  child: const Center(
                    child: Text('🎉', style: TextStyle(fontSize: 48)),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'أحسنت! انتهت جلسة المراجعة',
                  style: GoogleFonts.tajawal(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Summary card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1F2E3D) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        S.sessionSummary,
                        style: GoogleFonts.tajawal(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CircularProgressIndicatorWidget(
                        value: rememberedPercent,
                        size: 80,
                        strokeWidth: 8,
                        progressColor: const Color(0xFF50B870),
                        child: Text(
                          '${(rememberedPercent * 100).round()}%',
                          style: GoogleFonts.tajawal(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF236B36),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _summaryChip(
                            _toArabicNumerals(session.rememberedCount),
                            S.rememberedCount,
                            const Color(0xFF236B36),
                          ),
                          _summaryChip(
                            _toArabicNumerals(session.practiceCount),
                            S.practiceCount,
                            const Color(0xFFB03A32),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(reviewSessionProvider.notifier).endSession();
                      Navigator.of(context).pop();
                    },
                    child: const Text(S.backToCategory),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryChip(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.tajawal(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.tajawal(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
