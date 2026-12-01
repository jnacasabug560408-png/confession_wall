import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Holds the login state and the current user's profile/role.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _authSub = _service.authChanges().listen(_onAuthChanged);
  }

  final AuthService _service;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;

  User? _firebaseUser;
  AppUser? _appUser;
  bool _initializing = true;

  bool get initializing => _initializing;
  bool get isSignedIn => _firebaseUser != null;
  User? get firebaseUser => _firebaseUser;
  AppUser? get appUser => _appUser;
  bool get isAdmin => _appUser?.isAdmin ?? false;

  void _onAuthChanged(User? user) {
    _userSub?.cancel();
    _firebaseUser = user;
    _appUser = null;

    if (user == null) {
      _initializing = false;
      notifyListeners();
      return;
    }

    _userSub = _service.userStream(user.uid).listen(
      (profile) {
        _appUser = profile;
        _initializing = false;
        notifyListeners();
      },
      onError: (_) {
        _initializing = false;
        notifyListeners();
      },
    );
  }

  /// Each method returns null on success or an error message to display.
  Future<String?> login(String email, String password) async {
    try {
      await _service.signIn(email, password);
      return null;
    } catch (e) {
      return AuthService.friendlyError(e);
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      await _service.register(name: name, email: email, password: password);
      return null;
    } catch (e) {
      return AuthService.friendlyError(e);
    }
  }

   /// Returns null on success or when the user cancels, else an error message.
  Future<String?> loginWithGoogle() async {
    try {
      await _service.signInWithGoogle();
      return null;
    } catch (e) {
      return AuthService.friendlyError(e);
    }
  }

  Future<void> logout() => _service.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}