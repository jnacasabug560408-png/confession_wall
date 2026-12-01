import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../core/date_utils.dart';
import 'mood.dart';

/// PUBLIC record shown on the public wall or a community feed.
/// It has NO author information. Its id equals the private submission id.
class Confession {
  const Confession({
    required this.id,
    required this.communityId,
    required this.text,
    required this.mood,
    required this.publishedAt,
  });

  final String id;
  final String communityId;
  final String text;
  final Mood? mood;
  final DateTime publishedAt;

  factory Confession.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Confession(
      id: doc.id,
      communityId: (m['communityId'] ?? AppConstants.publicWallId) as String,
      text: (m['text'] ?? '') as String,
      mood: Mood.fromName(m['mood'] as String?),
      publishedAt: readDate(m['publishedAt']),
    );
  }
}