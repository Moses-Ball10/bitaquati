import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/period.dart';
import '../services/firestore_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final periodsStreamProvider = StreamProvider<List<Period>>((ref) async* {
  final service = ref.watch(firestoreServiceProvider);
  // Ensure default periods exist before streaming
  await service.initDefaultPeriods();
  yield* service.watchPeriods();
});

final periodsProvider =
    StateNotifierProvider<PeriodsNotifier, AsyncValue<List<Period>>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return PeriodsNotifier(service, ref);
});

class PeriodsNotifier extends StateNotifier<AsyncValue<List<Period>>> {
  final FirestoreService _service;
  final Ref _ref;

  PeriodsNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _service.initDefaultPeriods();
      _ref.listen(periodsStreamProvider, (_, next) {
        state = next;
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<String> addPeriod({
    required String name,
    required int intervalDays,
  }) async {
    final period = Period(
      id: '',
      name: name,
      intervalDays: intervalDays,
      order: (state.valueOrNull?.length ?? 0) + 1,
      createdAt: DateTime.now(),
    );
    return await _service.addPeriod(period);
  }

  Future<void> deletePeriod(String periodId) async {
    await _service.deletePeriod(periodId);
  }
}
