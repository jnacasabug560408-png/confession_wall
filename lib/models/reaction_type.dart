enum ReactionType {
  hug('Hug', '🤗'),
  support('Support', '💪'),
  relate('Relate', '🤝'),
  sad('Sad', '😢');

  const ReactionType(this.label, this.emoji);
  final String label;
  final String emoji;

  static ReactionType? fromName(String? name) {
    for (final t in ReactionType.values) {
      if (t.name == name) return t;
    }
    return null;
  }
}