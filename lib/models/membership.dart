import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/date_utils.dart';

enum MembershipStatus {
  pending,
  active;

  static MembershipStatus fromName(String? name) =>
      name == 'active' ? MembershipStatus.active : MembershipStatus.pending;
}

/// One document per (community, user). The id is "communityId_uid".
class Membership {
  const Membership({
    required this.id,
    required this.communityId,
    required this.uid,
    required this.displayName,
    required this.status,
    required this.joinedAt,
  });

  final String id;
  final String communityId;
  final String uid;
  final String displayName;
  final MembershipStatus status;
  final DateTime joinedAt;

  static String idFor(String communityId, String uid) => '${communityId}_$uid';

  factory Membership.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Membership(
      id: doc.id,
      communityId: (m['communityId'] ?? '') as String,
      uid: (m['uid'] ?? '') as String,
      displayName: (m['displayName'] ?? '') as String,
      status: MembershipStatus.fromName(m['status'] as String?),
      joinedAt: readDate(m['joinedAt']),
    );
  }
}