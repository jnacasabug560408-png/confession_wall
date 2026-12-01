import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/community.dart';
import '../models/membership.dart';

/// Communities (Anonymous Safe Circles) and their memberships.
class CommunityService {
  CommunityService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _communities =>
      _db.collection(AppConstants.communitiesCollection);
  CollectionReference<Map<String, dynamic>> get _memberships =>
      _db.collection(AppConstants.membershipsCollection);

  Stream<List<Community>> streamAll() {
    return _communities.snapshots().map((snap) {
      final list = snap.docs.map(Community.fromDoc).toList();
      list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  /// The creator automatically becomes the Community Admin (ownerUid).
  Future<void> create({
    required AppUser owner,
    required String name,
    required String description,
    required String category,
    required bool requireApproval,
  }) async {
    await _communities.add({
      'name': name.trim(),
      'description': description.trim(),
      'category': category,
      'ownerUid': owner.uid,
      'requireApproval': requireApproval,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(
    String id, {
    required String name,
    required String description,
    required String category,
    required bool requireApproval,
  }) async {
    await _communities.doc(id).update({
      'name': name.trim(),
      'description': description.trim(),
      'category': category,
      'requireApproval': requireApproval,
    });
  }

  Future<void> delete(String id) => _communities.doc(id).delete();

  // ---------- Memberships ----------

  Stream<List<Membership>> streamMyMemberships(String uid) {
    return _memberships
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((snap) => snap.docs.map(Membership.fromDoc).toList());
  }

  Stream<List<Membership>> streamCommunityMemberships(String communityId) {
    return _memberships
        .where('communityId', isEqualTo: communityId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Membership.fromDoc).toList();
      list.sort((a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
      return list;
    });
  }

  /// Joins directly, or sends a request if the community requires approval.
  Future<void> join(Community c, AppUser user) async {
    await _memberships.doc(Membership.idFor(c.id, user.uid)).set({
      'communityId': c.id,
      'uid': user.uid,
      'displayName': user.name,
      'status': c.requireApproval ? 'pending' : 'active',
      'joinedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> approveMember(String membershipId) =>
      _memberships.doc(membershipId).update({'status': 'active'});

  /// Used to leave, cancel a request, decline a request, or remove a member.
  Future<void> removeMembership(String membershipId) =>
      _memberships.doc(membershipId).delete();
}