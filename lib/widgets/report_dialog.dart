import 'package:flutter/material.dart';

/// Asks the user why they are reporting a post.
/// Returns null if cancelled, otherwise the reason text.
Future<String?> showReportDialog(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.flag_outlined),
      title: const Text('Report this post'),
      content: TextField(
        controller: controller,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'What is wrong with this post? (optional)',
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(90, 40)),
          onPressed: () {
            final t = controller.text.trim();
            Navigator.pop(ctx, t.isEmpty ? 'Inappropriate content' : t);
          },
          child: const Text('Report'),
        ),
      ],
    ),
  );
}