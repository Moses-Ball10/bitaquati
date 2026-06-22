import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../services/firestore_service.dart';
import 'periods_provider.dart';

final categoriesStreamProvider =
    StreamProvider.family<List<Category>, String>((ref, periodId) {
  final service = ref.watch(firestoreServiceProvider);
  return service.watchCategories(periodId);
});

final allCategoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.watchAllCategories();
});

final categoriesProvider = Provider<CategoriesNotifier>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return CategoriesNotifier(service);
});

class CategoriesNotifier {
  final FirestoreService _service;

  CategoriesNotifier(this._service);

  Future<String> addCategory({
    required String periodId,
    required String name,
    required String color,
  }) async {
    final category = Category(
      id: '',
      periodId: periodId,
      name: name,
      color: color,
      totalCards: 0,
      reviewedCards: 0,
      cycleStart: DateTime.now(),
      createdAt: DateTime.now(),
    );
    return await _service.addCategory(periodId, category);
  }

  Future<void> updateCategory(String periodId, Category category) async {
    await _service.updateCategory(periodId, category);
  }

  Future<void> deleteCategory(String periodId, String categoryId) async {
    await _service.deleteCategory(periodId, categoryId);
  }

  Future<void> resetCycleIfNeeded(
      String periodId, Category category, int intervalDays) async {
    await _service.resetCycleIfNeeded(periodId, category, intervalDays);
  }
}
