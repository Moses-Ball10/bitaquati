import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'periods_provider.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.authStateChanges;
});

final authProvider = Provider<AuthNotifier>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return AuthNotifier(service);
});

class AuthNotifier {
  final FirestoreService _service;

  AuthNotifier(this._service);

  User? get currentUser => _service.currentUser;

  Future<User?> signInAnonymously() async {
    return await _service.signInAnonymously();
  }

  Future<User?> signInWithEmail(String email, String password) async {
    return await _service.signInWithEmail(email, password);
  }

  Future<User?> registerWithEmail(String email, String password) async {
    return await _service.registerWithEmail(email, password);
  }

  Future<User?> linkAnonymousToEmail(String email, String password) async {
    return await _service.linkAnonymousToEmail(email, password);
  }

  Future<void> signOut() async {
    await _service.signOut();
  }
}
