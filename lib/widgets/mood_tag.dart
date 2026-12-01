import 'package:flutter/material.dart';

import '../models/mood.dart';

class MoodTag extends StatelessWidget {
  const MoodTag({super.key, required this.mood});
  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('${mood.emoji} ${mood.label}',
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onPrimaryContainer)),
    );
  }
}