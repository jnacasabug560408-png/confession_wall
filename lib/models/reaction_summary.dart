import 'reaction_type.dart';

/// Reaction counts for one confession plus the current user's own reaction.
class ReactionSummary {
  const ReactionSummary({required this.counts, this.mine});

  final Map<ReactionType, int> counts;
  final ReactionType? mine;

  int countOf(ReactionType type) => counts[type] ?? 0;

  static ReactionSummary empty() => ReactionSummary(
        counts: {for (final t in ReactionType.values) t: 0},
      );
}