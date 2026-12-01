import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/mood.dart';
import '../models/submission.dart';

/// PRIVATE submissions: creating (users) and reviewing (admins).
class SubmissionService {
  SubmissionService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _submissions =>
      _db.collection(AppConstants.submissionsCollection);
  CollectionReference<Map<String, dynamic>> get _confessions =>
      _db.collection(AppConstants.confessionsCollection);

  // ---------- User side ----------

  /// CREATE: saves a new private submission with status Pending.
  Future<void> submit({
    required AppUser user,
    required String text,
    required Mood? mood,
    required String communityId,
    required String communityName,
    String? imageUrl,
  }) async {
    await _submissions.add({
      'authorUid': user.uid,
      'authorName': user.name,
      'authorEmail': user.email,
      'communityId': communityId,
      'communityName': communityName,
      'text': text.trim(),
      'mood': mood?.name,
      'imageUrl': imageUrl,
      'status': SubmissionStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// UPDATE: only allowed while the submission is still pending.
  /// Throws a [StateError] if it was already reviewed or no longer exists.
  Future<void> updatePending(String id,
      {required String text, required Mood? mood}) async {
    final ref = _submissions.doc(id);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw StateError('This confession no longer exists.');
      }
      if (snap.data()?['status'] != SubmissionStatus.pending.name) {
        throw StateError('This confession can no longer be edited.');
      }
      tx.update(ref, {
        'text': text.trim(),
        'mood': mood?.name,
      });
    });
  }

  /// DELETE: removes the author's own submission. If it was already
  /// published, the public post is deleted too.
  Future<void> deleteOwn(Submission s) async {
    final batch = _db.batch();
    if (s.status == SubmissionStatus.approved) {
      batch.delete(_confessions.doc(s.id));
    }
    batch.delete(_submissions.doc(s.id));
    await batch.commit();
  }

  /// READ: live list of the user's own submissions, newest first.
  Stream<List<Submission>> streamMySubmissions(String uid) {
    return _submissions.where('authorUid', isEqualTo: uid).snapshots().map(
      (snap) {
        final list = snap.docs.map(Submission.fromDoc).toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      },
    );
  }

  // ---------- Admin side ----------

  /// Pending submissions for one destination (a community id or 'public').
  Stream<List<Submission>> streamPending(String communityId) {
    return _submissions
        .where('communityId', isEqualTo: communityId)
        .where('status', isEqualTo: SubmissionStatus.pending.name)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Submission.fromDoc).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  Future<Submission?> getById(String id) async {
    final doc = await _submissions.doc(id).get();
    return doc.exists ? Submission.fromDoc(doc) : null;
  }

  /// Publishes anonymously: only text, mood, destination and date are copied.
  /// The image (if any) stays private and is NOT copied to the public wall.
  Future<void> approve(Submission s) async {
    final batch = _db.batch();
    batch.set(_confessions.doc(s.id), {
      'communityId': s.communityId,
      'text': s.text,
      'mood': s.mood?.name,
      'publishedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_submissions.doc(s.id), {
      'status': SubmissionStatus.approved.name,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> reject(Submission s, {String? note}) async {
    await _submissions.doc(s.id).update({
      'status': SubmissionStatus.rejected.name,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewNote': (note ?? '').trim().isEmpty ? null : note!.trim(),
    });
  }
}