import 'package:flutter/material.dart';

import '../core/date_utils.dart';
import '../models/submission.dart';
import 'mood_tag.dart';

/// Admin card for a PENDING submission: shows the submitter's real identity
/// (admin only) plus Approve / Reject buttons.
class SubmissionReviewCard extends StatelessWidget {
  const SubmissionReviewCard({
    super.key,
    required this.submission,
    required this.onApprove,
    required this.onReject,
  });

  final Submission submission;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Submitted by (admin only)',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${submission.authorName}  •  ${submission.authorEmail}'),
                  Text('ID: ${submission.authorUid}',
                      style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (submission.mood != null) MoodTag(mood: submission.mood!),
                const Spacer(),
                Text(formatDateTime(submission.createdAt),
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            Text(submission.text,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close),
                    label: const Text('Reject'),
                    style:
                        OutlinedButton.styleFrom(foregroundColor: scheme.error),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(40)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}