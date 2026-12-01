import 'package:flutter/material.dart';

import '../core/date_utils.dart';
import '../models/confession.dart';
import 'mood_tag.dart';

/// Shows ONE public confession. It can only display what the Confession
/// model has, so it can never leak the author.
class ConfessionCard extends StatelessWidget {
  const ConfessionCard({super.key, required this.confession, this.footer});

  final Confession confession;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                    radius: 16, child: Icon(Icons.person_outline, size: 18)),
                const SizedBox(width: 8),
                const Text('Anonymous',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                if (confession.mood != null) MoodTag(mood: confession.mood!),
              ],
            ),
            const SizedBox(height: 12),
            Text(confession.text,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(formatDateTime(confession.publishedAt),
                style: Theme.of(context).textTheme.bodySmall),
            if (footer != null) ...[
              const Divider(height: 24),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}