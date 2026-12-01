import 'constants.dart';

class Validators {
  Validators._();

  static String? name(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Please enter your name';
    if (t.length < 2) return 'Name is too short';
    return null;
  }

  static String? email(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Please enter your email';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
    return ok ? null : 'Enter a valid email address';
  }

  static String? password(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Please enter a password';
    if (t.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if ((v ?? '').isEmpty) return 'Please confirm your password';
    return v == original ? null : 'Passwords do not match';
  }

  static String? confession(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Write something before submitting';
    if (t.length < AppConstants.minConfessionLength) {
      return 'Please write at least ${AppConstants.minConfessionLength} characters';
    }
    if (t.length > AppConstants.maxConfessionLength) {
      return 'Maximum is ${AppConstants.maxConfessionLength} characters';
    }
    return null;
  }

  static String? communityName(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Enter a community name';
    if (t.length < 3) return 'Name must be at least 3 characters';
    if (t.length > 50) return 'Name must be 50 characters or less';
    return null;
  }

  static String? communityDescription(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Add a short description';
    if (t.length > 300) return 'Description must be 300 characters or less';
    return null;
  }
}