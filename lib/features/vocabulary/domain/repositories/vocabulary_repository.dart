import '../entities/word.dart';

abstract class VocabularyRepository {
  /// Fetch words from Node.js API then sync to Firestore, return merged list
  Future<List<Word>> getWords();

  /// Save a new word to Firestore
  Future<void> saveWord({
    required String word,
    required String meaning,
    required String translation,
  });
}
