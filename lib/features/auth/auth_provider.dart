import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firestore_service.dart';

final authServiceProvider = Provider<FirebaseAuthService>((ref) => FirebaseAuthService());
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._authService, this._firestoreService) : super(const AsyncData(null));
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncLoading();
    try {
      await _authService.login(email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final credential = await _authService.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Ab Firestore mein poora profile document bhi ban raha hai —
      // pehle sirf displayName save hota tha, phone kahin nahi jata tha.
      await _firestoreService.createUserProfile(uid, {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': 'user',
        'isDonor': false,
        'bloodGroup': null,
        'createdAt': DateTime.now().toIso8601String(),
      });

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.watch(authServiceProvider), ref.watch(firestoreServiceProvider));
});