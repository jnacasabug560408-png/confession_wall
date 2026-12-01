import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/confession.dart';
import '../models/reaction_summary.dart';
import '../models/reaction_type.dart';
import '../models/submission.dart';

/// PUBLIC data: the public wall, community feeds, and reactions.
class ConfessionService {
  ConfessionService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _confessions =>
      _db.collection(AppConstants.confessionsCollection);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _db.collection(AppConstants.submissionsCollection);

  /// Feed for one destination ('public' or a community id), newest first.
  /// Sorted on the device so no composite index is needed.
  Stream<List<Confession>> streamConfessions(String communityId) {
    return _confessions
        .where('communityId', isEqualTo: communityId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Confession.fromDoc).toList();
      list.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return list;
    });
  }

  Stream<ReactionSummary> streamReactions(String confessionId, String uid) {
    return _confessions
        .doc(confessionId)
        .collection(AppConstants.reactionsCollection)
        .snapshots()
        .map((snap) {
      final counts = {for (final t in ReactionType.values) t: 0};
      ReactionType? mine;
      for (final d in snap.docs) {
        final type = ReactionType.fromName(d.data()['type'] as String?);
        if (type == null) continue;
        counts[type] = (counts[type] ?? 0) + 1;
        if (d.id == uid) mine = type;
      }
      return ReactionSummary(counts: counts, mine: mine);
    });
  }

  Future<void> toggleReaction({
    required String confessionId,
    required String uid,
    required ReactionType type,
    required ReactionType? current,
  }) async {
    final ref = _confessions
        .doc(confessionId)
        .collection(AppConstants.reactionsCollection)
        .doc(uid);
    if (current == type) {
      await ref.delete();
    } else {
      await ref.set({
        'type': type.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Admin removal of a published post. Marks the private submission "removed".
  Future<void> remove(Confession c) async {
    final subRef = _submissions.doc(c.id);
    final sub = await subRef.get();
    final batch = _db.batch();
    batch.delete(_confessions.doc(c.id));
    if (sub.exists) {
      batch.update(subRef, {
        'status': SubmissionStatus.removed.name,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}