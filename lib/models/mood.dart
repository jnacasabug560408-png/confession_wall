enum Mood {
  happy('Happy', '😊'),
  sad('Sad', '😢'),
  anxious('Anxious', '😰'),
  angry('Angry', '😠'),
  lonely('Lonely', '🥀'),
  hopeful('Hopeful', '🌱'),
  grateful('Grateful', '🙏'),
  other('Other', '💭');

  const Mood(this.label, this.emoji);
  final String label;
  final String emoji;

  /// Returns null when no mood was chosen (mood tag is optional).
  static Mood? fromName(String? name) {
    for (final m in Mood.values) {
      if (m.name == name) return m;
    }
    return null;
  }
}