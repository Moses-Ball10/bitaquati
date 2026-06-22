import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/period.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference get _userDoc =>
      _db.collection(AppConstants.usersCollection).doc(_uid);

  CollectionReference get _periodsCol =>
      _userDoc.collection(AppConstants.periodsCollection);

  CollectionReference _categoriesCol(String periodId) =>
      _periodsCol.doc(periodId).collection(AppConstants.categoriesCollection);

  CollectionReference _cardsCol(String periodId, String categoryId) =>
      _periodsCol
          .doc(periodId)
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId)
          .collection(AppConstants.cardsCollection);

  // ── Auth ──

  Future<User?> signInAnonymously() async {
    final result = await _auth.signInAnonymously();
    await _ensureUserDoc(result.user);
    return result.user;
  }

  Future<User?> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _ensureUserDoc(result.user);
    return result.user;
  }

  Future<User?> registerWithEmail(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _ensureUserDoc(result.user);
    return result.user;
  }

  Future<User?> linkAnonymousToEmail(String email, String password) async {
    if (currentUser != null && currentUser!.isAnonymous) {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      final result = await currentUser!.linkWithCredential(credential);
      return result.user;
    }
    return null;
  }

  Future<void> _ensureUserDoc(User? user) async {
    if (user != null) {
      await _db.collection(AppConstants.usersCollection).doc(user.uid).set({
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signOut() async => await _auth.signOut();

  // ── Periods ──

  Future<void> initDefaultPeriods() async {
    final snapshot = await _periodsCol.get();
    if (snapshot.docs.isEmpty) {
      final batch = _db.batch();
      for (final period in Period.defaults) {
        batch.set(_periodsCol.doc(period.id), period.toMap());
      }
      await batch.commit();
    }
  }

  Stream<List<Period>> watchPeriods() {
    return _periodsCol.orderBy('order').snapshots().map((snap) {
      return snap.docs.map((doc) {
        return Period.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<String> addPeriod(Period period) async {
    final doc = await _periodsCol.add(period.toMap());
    return doc.id;
  }

  Future<void> updatePeriod(Period period) async {
    await _periodsCol.doc(period.id).update(period.toMap());
  }

  Future<void> deletePeriod(String periodId) async {
    // Delete all categories and cards within this period
    final cats = await _categoriesCol(periodId).get();
    for (final cat in cats.docs) {
      final cards = await _cardsCol(periodId, cat.id).get();
      for (final card in cards.docs) {
        await card.reference.delete();
      }
      await cat.reference.delete();
    }
    await _periodsCol.doc(periodId).delete();
  }

  // ── Categories ──

  Stream<List<Category>> watchCategories(String periodId) {
    return _categoriesCol(periodId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        return Category.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Category>> watchAllCategories() {
    // Listen to all categories across all periods by using a collection group query
    return _db
        .collectionGroup(AppConstants.categoriesCollection)
        .snapshots()
        .map((snap) {
      return snap.docs
          .where((doc) {
            // Only include docs belonging to the current user
            final path = doc.reference.path;
            return path.startsWith('${AppConstants.usersCollection}/$_uid/');
          })
          .map((doc) {
            return Category.fromMap(
                doc.id, doc.data());
          })
          .toList();
    });
  }

  Future<String> addCategory(String periodId, Category category) async {
    final doc = await _categoriesCol(periodId).add(category.toMap());
    return doc.id;
  }

  Future<void> updateCategory(String periodId, Category category) async {
    await _categoriesCol(periodId).doc(category.id).update(category.toMap());
  }

  Future<void> deleteCategory(String periodId, String categoryId) async {
    final cards = await _cardsCol(periodId, categoryId).get();
    for (final card in cards.docs) {
      await card.reference.delete();
    }
    await _categoriesCol(periodId).doc(categoryId).delete();
  }

  Future<void> resetCycleIfNeeded(
      String periodId, Category category, int intervalDays) async {
    if (AppDateUtils.shouldResetCycle(category.cycleStart, intervalDays)) {
      await _categoriesCol(periodId).doc(category.id).update({
        'reviewedCards': 0,
        'cycleStart': Timestamp.fromDate(DateTime.now()),
      });
    }
  }

  Future<void> incrementReviewedCards(String periodId, String categoryId) async {
    await _categoriesCol(periodId).doc(categoryId).update({
      'reviewedCards': FieldValue.increment(1),
    });
  }

  // ── Cards ──

  Stream<List<Flashcard>> watchCards(String periodId, String categoryId) {
    return _cardsCol(periodId, categoryId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        return Flashcard.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<List<Flashcard>> getCards(String periodId, String categoryId) async {
    final snap = await _cardsCol(periodId, categoryId).get();
    return snap.docs.map((doc) {
      return Flashcard.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  }

  Future<String> addCard(
      String periodId, String categoryId, Flashcard card) async {
    final doc = await _cardsCol(periodId, categoryId).add(card.toMap());
    // Increment total cards count
    await _categoriesCol(periodId).doc(categoryId).update({
      'totalCards': FieldValue.increment(1),
    });
    return doc.id;
  }

  Future<void> updateCard(
      String periodId, String categoryId, Flashcard card) async {
    await _cardsCol(periodId, categoryId).doc(card.id).update(card.toMap());
  }

  Future<void> deleteCard(
      String periodId, String categoryId, String cardId) async {
    await _cardsCol(periodId, categoryId).doc(cardId).delete();
    await _categoriesCol(periodId).doc(categoryId).update({
      'totalCards': FieldValue.increment(-1),
    });
  }

  // ── Stats Snapshots ──

  Future<void> writeStatsSnapshot(
    String categoryId,
    double progressPercent,
    int totalCards,
    int reviewedCards,
  ) async {
    final dateKey = AppDateUtils.dateKey(DateTime.now());
    await _userDoc
        .collection(AppConstants.statsSnapshotsCollection)
        .doc(dateKey)
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .set({
      'progressPercent': progressPercent,
      'totalCards': totalCards,
      'reviewedCards': reviewedCards,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ── Export ──

  Future<Map<String, dynamic>> exportAllData() async {
    final periods = await _periodsCol.get();
    final data = <String, dynamic>{};
    final periodsList = <Map<String, dynamic>>[];

    for (final pDoc in periods.docs) {
      final pData = pDoc.data() as Map<String, dynamic>;
      pData['id'] = pDoc.id;
      final categoriesList = <Map<String, dynamic>>[];

      final categories = await _categoriesCol(pDoc.id).get();
      for (final cDoc in categories.docs) {
        final cData = cDoc.data() as Map<String, dynamic>;
        cData['id'] = cDoc.id;
        final cardsList = <Map<String, dynamic>>[];

        final cards = await _cardsCol(pDoc.id, cDoc.id).get();
        for (final cardDoc in cards.docs) {
          final cardData = cardDoc.data() as Map<String, dynamic>;
          cardData['id'] = cardDoc.id;
          cardsList.add(cardData);
        }
        cData['cards'] = cardsList;
        categoriesList.add(cData);
      }
      pData['categories'] = categoriesList;
      periodsList.add(pData);
    }

    data['periods'] = periodsList;
    data['exportedAt'] = DateTime.now().toIso8601String();
    return data;
  }
}
