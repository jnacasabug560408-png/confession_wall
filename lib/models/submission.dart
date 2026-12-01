import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import 'mood.dart';

enum SubmissionStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  removed('Removed');

  const SubmissionStatus(this.label);
  final String label;

  static SubmissionStatus fromName(String? name) =>
      SubmissionStatus.values.firstWhere((s) => s.name == name,
          orElse: () => SubmissionStatus.pending);
}

/// PRIVATE record. Contains the author's identity, so only the author,
/// the admin of the destination community, and the System Admin can read it.
class Submission {
  const Submission({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.authorEmail,
    required this.communityId,
    required this.communityName,
    required this.text,
    required this.mood,
    required this.status,
    required this.createdAt,
    this.reviewedAt,
    this.reviewNote,
  });

  final String id;
  final String authorUid;
  final String authorName;
  final String authorEmail;
  final String communityId;
  final String communityName;
  final String text;
  final Mood? mood;
  final SubmissionStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewNote;

  bool get isPublicWall => communityId == AppConstants.publicWallId;

  factory Submission.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Submission(
      id: doc.id,
      authorUid: (m['authorUid'] ?? '') as String,
      authorName: (m['authorName'] ?? '') as String,
      authorEmail: (m['authorEmail'] ?? '') as String,
      communityId: (m['communityId'] ?? AppConstants.publicWallId) as String,
      communityName:
          (m['communityName'] ?? AppConstants.publicWallName) as String,
      text: (m['text'] ?? '') as String,
      mood: Mood.fromName(m['mood'] as String?),
      status: SubmissionStatus.fromName(m['status'] as String?),
      createdAt: readDate(m['createdAt']),
      reviewedAt: m['reviewedAt'] == null ? null : readDate(m['reviewedAt']),
      reviewNote: m['reviewNote'] as String?,
    );
  }
}