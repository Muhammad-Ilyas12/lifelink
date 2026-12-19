import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Only this service talks directly to the Firebase Auth SDK.
/// UI or providers never call FirebaseAuth.instance directly.
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(fullName);
    return credential;
  }

  /// Opens the Google account list and signs in.
  /// Throws FirebaseAuthException with code 'cancelled' if the user closes it.
  Future<UserCredential> signInWithGoogle() async {
    UserCredential cred;

    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      final googleUser = await GoogleSignIn().signIn(); // shows the account list
      if (googleUser == null) {
        throw FirebaseAuthException(code: 'cancelled', message: 'Sign-in cancelled');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      cred = await _auth.signInWithCredential(credential);
    }

    // Create the profile document if this is the first time
    final user = cred.user;
    if (user != null) {
      final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({
          'fullName': user.displayName ?? 'User',
          'email': user.email ?? '',
          'phone': '',
          'role': 'user',
          'isDonor': false,
          'livesSaved': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    }
    return cred;
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await GoogleSignIn().signOut(); // so the account list shows again next time
    }
    await _auth.signOut();
  }

  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  /// Reloads the user and refreshes the token so Firestore rules see the new status.
  Future<bool> reloadAndCheckVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    await _auth.currentUser?.getIdToken(true);
    return _auth.currentUser?.emailVerified ?? false;
  }
}