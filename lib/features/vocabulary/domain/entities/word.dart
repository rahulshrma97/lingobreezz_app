class Word {
  final String id;
  final String word;
  final String meaning;
  final String translation;
  final DateTime? createdAt;

  const Word({
    required this.id,
    required this.word,
    required this.meaning,
    required this.translation,
    this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Word && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
