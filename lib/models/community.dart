import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/date_utils.dart';

class Community {
  const Community({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.ownerUid,
    required this.requireApproval,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String ownerUid;
  final bool requireApproval;
  final DateTime createdAt;

  factory Community.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Community(
      id: doc.id,
      name: (m['name'] ?? '') as String,
      description: (m['description'] ?? '') as String,
      category: (m['category'] ?? 'Other') as String,
      ownerUid: (m['ownerUid'] ?? '') as String,
      requireApproval: (m['requireApproval'] ?? false) as bool,
      createdAt: readDate(m['createdAt']),
    );
  }
}