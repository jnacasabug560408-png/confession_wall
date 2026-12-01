import 'package:flutter/material.dart';

/// Reminder that the app is not a replacement for professional help.
Future<void> showSupportNotice(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.favorite_outline),
      title: const Text('You are not alone'),
      content: const Text(
        'Confession Wall is a place to share feelings, but it is not a '
        'replacement for professional help.\n\n'
        'If you feel unsafe or are thinking about hurting yourself, please '
        'talk to someone you trust, a school guidance counselor, or contact '
        'your local crisis hotline or emergency number right away.',
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}