import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flashcard.dart';
import '../core/utils/spaced_repetition.dart';
import '../core/constants/app_constants.dart';
import '../services/firestore_service.dart';
import 'periods_provider.dart';

final cardsStreamProvider =
    StreamProvider.family<List<Flashcard>, ({String periodId, String categoryId})>(
        (ref, params) {
  final service = ref.watch(firestoreServiceProvider);
  return service.watchCards(params.periodId, params.categoryId);
});

final cardsProvider = Provider<CardsNotifier>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return CardsNotifier(service);
});

class CardsNotifier {
  final FirestoreService _service;

  CardsNotifier(this._service);

  Future<String> addCard({
    required String periodId,
    required String categoryId,
    required String front,
    required String back,
  }) async {
    final card = Flashcard(
      id: '',
      categoryId: categoryId,
      periodId: periodId,
      front: front,
      back: back,
      status: CardStatus.newCard,
      nextReviewAt: DateTime.now(),
      easeFactor: AppConstants.initialEaseFactor,
      intervalDays: 1,
      createdAt: DateTime.now(),
    );
    return await _service.addCard(periodId, categoryId, card);
  }

  Future<void> updateCard(
      String periodId, String categoryId, Flashcard card) async {
    await _service.updateCard(periodId, categoryId, card);
  }

  Future<void> deleteCard(
      String periodId, String categoryId, String cardId) async {
    await _service.deleteCard(periodId, categoryId, cardId);
  }

  Future<void> markRemembered({
    required String periodId,
    required String categoryId,
    required Flashcard card,
    required int maxIntervalDays,
  }) async {
    final result = SpacedRepetition.remembered(
      currentEaseFactor: card.easeFactor,
      currentIntervalDays: card.intervalDays,
      maxIntervalDays: maxIntervalDays,
    );

    final updatedCard = card.copyWith(
      status: result.newIntervalDays >= maxIntervalDays
          ? CardStatus.mastered
          : CardStatus.learning,
      lastReviewedAt: DateTime.now(),
      nextReviewAt: result.nextReviewAt,
      easeFactor: result.newEaseFactor,
      intervalDays: result.newIntervalDays,
    );

    await _service.updateCard(periodId, categoryId, updatedCard);
    await _service.incrementReviewedCards(periodId, categoryId);
  }

  Future<void> markNeedsPractice({
    required String periodId,
    required String categoryId,
    required Flashcard card,
  }) async {
    final result = SpacedRepetition.needsPractice(
      currentEaseFactor: card.easeFactor,
    );

    final updatedCard = card.copyWith(
      status: CardStatus.learning,
      lastReviewedAt: DateTime.now(),
      nextReviewAt: result.nextReviewAt,
      easeFactor: result.newEaseFactor,
      intervalDays: result.newIntervalDays,
    );

    await _service.updateCard(periodId, categoryId, updatedCard);
    await _service.incrementReviewedCards(periodId, categoryId);
  }
}
