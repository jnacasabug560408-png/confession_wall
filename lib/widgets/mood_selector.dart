import 'package:flutter/material.dart';

import '../models/mood.dart';

/// Optional mood picker. Tap the selected chip again to clear it.
class MoodSelector extends StatelessWidget {
  const MoodSelector(
      {super.key, required this.selected, required this.onChanged});

  final Mood? selected;
  final ValueChanged<Mood?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final mood in Mood.values)
          ChoiceChip(
            label: Text('${mood.emoji} ${mood.label}'),
            selected: mood == selected,
            onSelected: (_) => onChanged(mood == selected ? null : mood),
          ),
      ],
    );
  }
}