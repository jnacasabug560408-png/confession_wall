import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants.dart';
import '../models/app_user.dart';

/// Talks to Firebase Authentication and the `users` collection.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn? _googleSignIn = kIsWeb ? null : GoogleSignIn();

  Stream<User?> authChanges() => _auth.authStateChanges();

  /// Live profile of the signed-in user (emits null if the document
  /// does not exist yet, e.g. right after registration).
  Stream<AppUser?> userStream(String uid) => _db
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromMap(s.id, s.data()!) : null);

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    // Everyone registers as a normal user. The System Admin role is set
    // manually in the Firebase console.
    await _db.collection(AppConstants.usersCollection).doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': AppConstants.roleUser,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Send the verification email, then sign out so the user
    // can't enter the app until they verify.
    await user.sendEmailVerification();
    await _auth.signOut();
  }

  Future<void> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);

    if (!(cred.user?.emailVerified ?? false)) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'email-not-verified');
    }
  }

  /// Returns true if signed in, false if the user cancelled the Google popup.
  Future<bool> signInWithGoogle() async {
    UserCredential cred;

    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      final googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) return false; // user cancelled

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      cred = await _auth.signInWithCredential(credential);
    }

    final user = cred.user;
    if (user == null) return false;

    // Create the profile only the first time, so we never overwrite an
    // existing profile (for example a System Admin).
    final ref = _db.collection(AppConstants.usersCollection).doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'name': user.displayName ?? (user.email ?? 'User').split('@').first,
        'email': user.email ?? '',
        'role': AppConstants.roleUser,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return true;
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _googleSignIn?.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  /// Turns Firebase error codes into short, friendly messages.
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'That email address is not valid.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Password is too weak. Try a longer one.';
        case 'network-request-failed':
          return 'No internet connection. Please try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait and try again.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'email-not-verified':
          return 'Please verify your email first. Check your inbox.';
        case 'account-exists-with-different-credential':
          return 'This email is already registered with a password. '
              'Log in with your email and password instead.';
      }
      return error.message ?? 'Authentication failed.';
    }
    return 'Something went wrong. Please try again.';
  }
}