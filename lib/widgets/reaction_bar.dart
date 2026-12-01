import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reaction_summary.dart';
import '../models/reaction_type.dart';
import '../services/confession_service.dart';
import 'app_snackbar.dart';

/// Live reaction buttons for one confession.
class ReactionBar extends StatelessWidget {
  const ReactionBar({super.key, required this.confessionId, required this.uid});

  final String confessionId;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final service = context.read<ConfessionService>();
    return StreamBuilder<ReactionSummary>(
      stream: service.streamReactions(confessionId, uid),
      builder: (context, snapshot) {
        final summary = snapshot.data ?? ReactionSummary.empty();
        return Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in ReactionType.values)
              FilterChip(
                label: Text('${type.emoji} ${summary.countOf(type)}'),
                tooltip: type.label,
                selected: summary.mine == type,
                onSelected: (_) async {
                  try {
                    await service.toggleReaction(
                      confessionId: confessionId,
                      uid: uid,
                      type: type,
                      current: summary.mine,
                    );
                  } catch (_) {
                    if (context.mounted) {
                      showAppSnackBar(context, 'Could not save reaction.',
                          isError: true);
                    }
                  }
                },
              ),
          ],
        );
      },
    );
  }
}