import 'package:flutter/material.dart';

import '../core/date_utils.dart';
import '../models/report.dart';
import 'mood_tag.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    required this.onRemove,
    required this.onDismiss,
  });

  final Report report;
  final VoidCallback onRemove;
  final VoidCallback onDismiss;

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
            Row(
              children: [
                Icon(Icons.flag, size: 18, color: scheme.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Reported in ${report.communityName}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Text(formatDateTime(report.createdAt),
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text('Reason: ${report.reason}',
                style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (report.mood != null) ...[
                    MoodTag(mood: report.mood!),
                    const SizedBox(height: 8),
                  ],
                  Text(report.text),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                      onPressed: onDismiss, child: const Text('Dismiss')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onRemove,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(40),
                        backgroundColor: scheme.error),
                    child: const Text('Remove post'),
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