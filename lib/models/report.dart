import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/date_utils.dart';
import 'mood.dart';

/// A report sent by a user about a confession. Reviewed by the System Admin.
class Report {
  const Report({
    required this.id,
    required this.confessionId,
    required this.communityId,
    required this.communityName,
    required this.text,
    required this.mood,
    required this.reason,
    required this.reporterUid,
    required this.createdAt,
  });

  final String id;
  final String confessionId;
  final String communityId;
  final String communityName;
  final String text;
  final Mood? mood;
  final String reason;
  final String reporterUid;
  final DateTime createdAt;

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Report(
      id: doc.id,
      confessionId: (m['confessionId'] ?? '') as String,
      communityId: (m['communityId'] ?? '') as String,
      communityName: (m['communityName'] ?? '') as String,
      text: (m['text'] ?? '') as String,
      mood: Mood.fromName(m['mood'] as String?),
      reason: (m['reason'] ?? '') as String,
      reporterUid: (m['reporterUid'] ?? '') as String,
      createdAt: readDate(m['createdAt']),
    );
  }
}