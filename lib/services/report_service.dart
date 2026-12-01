import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/confession.dart';
import '../models/report.dart';
import '../models/submission.dart';

/// Reports about posts. Reviewed by the System Administrator.
class ReportService {
  ReportService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection(AppConstants.reportsCollection);

  Future<void> report({
    required AppUser reporter,
    required Confession confession,
    required String communityName,
    required String reason,
  }) async {
    await _reports.add({
      'confessionId': confession.id,
      'communityId': confession.communityId,
      'communityName': communityName,
      'text': confession.text,
      'mood': confession.mood?.name,
      'reason': reason,
      'reporterUid': reporter.uid,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Report>> streamOpen() {
    return _reports.where('status', isEqualTo: 'open').snapshots().map((snap) {
      final list = snap.docs.map(Report.fromDoc).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  Future<void> dismiss(Report r) =>
      _reports.doc(r.id).update({'status': 'dismissed'});

  /// Removes the reported post and closes the report.
  Future<void> removeReported(Report r) async {
    final confRef =
        _db.collection(AppConstants.confessionsCollection).doc(r.confessionId);
    final subRef = _db
        .collection(AppConstants.submissionsCollection)
        .doc(r.confessionId);
    final conf = await confRef.get();
    final sub = await subRef.get();

    final batch = _db.batch();
    if (conf.exists) batch.delete(confRef);
    if (sub.exists) {
      batch.update(subRef, {
        'status': SubmissionStatus.removed.name,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.update(_reports.doc(r.id), {'status': 'resolved'});
    await batch.commit();
  }
}