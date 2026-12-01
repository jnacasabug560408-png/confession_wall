import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/submission.dart';
import '../services/submission_service.dart';

/// Footer used by an admin on a published confession: looks up the
/// private submission (same id) to show who wrote it, and offers Remove.
class PublishedAdminFooter extends StatelessWidget {
  const PublishedAdminFooter({
    super.key,
    required this.confessionId,
    required this.onRemove,
  });

  final String confessionId;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<Submission?>(
          future: context.read<SubmissionService>().getById(confessionId),
          builder: (context, snap) {
            String text = 'Loading submitter...';
            if (snap.connectionState == ConnectionState.done) {
              final s = snap.data;
              text = s == null
                  ? 'Submitter record not found'
                  : 'Submitted by: ${s.authorName} • ${s.authorEmail}';
            }
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(text, style: const TextStyle(fontSize: 13)),
            );
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remove'),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
          ),
        ),
      ],
    );
  }
}