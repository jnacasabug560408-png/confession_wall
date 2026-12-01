import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Converts a Firestore value (Timestamp / null) into a DateTime.
/// A null value happens briefly while a server timestamp is still pending.
DateTime readDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}

String formatDateTime(DateTime date) =>
    DateFormat('MMM d, y  h:mm a').format(date);