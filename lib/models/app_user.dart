import '../core/constants.dart';
import '../core/date_utils.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;

  bool get isSystemAdmin => role == AppConstants.roleSystemAdmin;
  bool get isAdmin => isSystemAdmin;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) => AppUser(
        uid: uid,
        name: (map['name'] ?? '') as String,
        email: (map['email'] ?? '') as String,
        role: (map['role'] ?? AppConstants.roleUser) as String,
        createdAt: readDate(map['createdAt']),
      );
}