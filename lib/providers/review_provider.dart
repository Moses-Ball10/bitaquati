import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard.dart';

class ReviewSession {
  final List<Flashcard> cards;
  final int currentIndex;
  final bool isFlipped;
  final int rememberedCount;
  final int practiceCount;
  final bool isComplete;

  const ReviewSession({
    required this.cards,
    this.currentIndex = 0,
    this.isFlipped = false,
    this.rememberedCount = 0,
    this.practiceCount = 0,
    this.isComplete = false,
  });

  ReviewSession copyWith({
    List<Flashcard>? cards,
    int? currentIndex,
    bool? isFlipped,
    int? rememberedCount,
    int? practiceCount,
    bool? isComplete,
  }) {
    return ReviewSession(
      cards: cards ?? this.cards,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      rememberedCount: rememberedCount ?? this.rememberedCount,
      practiceCount: practiceCount ?? this.practiceCount,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  Flashcard? get currentCard {
    if (currentIndex < cards.length) return cards[currentIndex];
    return null;
  }

  double get progress {
    if (cards.isEmpty) return 0;
    return (currentIndex / cards.length).clamp(0.0, 1.0);
  }

  int get totalCards => cards.length;
  int get remaining => (cards.length - currentIndex).clamp(0, cards.length);
}

final reviewSessionProvider =
    StateNotifierProvider<ReviewSessionNotifier, ReviewSession?>((ref) {
  return ReviewSessionNotifier();
});

class ReviewSessionNotifier extends StateNotifier<ReviewSession?> {
  ReviewSessionNotifier() : super(null);

  void startSession(List<Flashcard> cards) {
    // Shuffle cards for variety
    final shuffled = List<Flashcard>.from(cards)..shuffle();
    state = ReviewSession(cards: shuffled);
  }

  void flipCard() {
    if (state == null) return;
    state = state!.copyWith(isFlipped: !state!.isFlipped);
  }

  void markRemembered() {
    if (state == null) return;
    final nextIndex = state!.currentIndex + 1;
    final isComplete = nextIndex >= state!.cards.length;

    state = state!.copyWith(
      currentIndex: nextIndex,
      isFlipped: false,
      rememberedCount: state!.rememberedCount + 1,
      isComplete: isComplete,
    );
  }

  void markNeedsPractice() {
    if (state == null) return;
    final nextIndex = state!.currentIndex + 1;
    final isComplete = nextIndex >= state!.cards.length;

    state = state!.copyWith(
      currentIndex: nextIndex,
      isFlipped: false,
      practiceCount: state!.practiceCount + 1,
      isComplete: isComplete,
    );
  }

  void endSession() {
    state = null;
  }
}
