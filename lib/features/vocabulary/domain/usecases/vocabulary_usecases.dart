import '../entities/word.dart';
import '../repositories/vocabulary_repository.dart';

class GetWordsUseCase {
  final VocabularyRepository _repository;
  GetWordsUseCase(this._repository);

  Future<List<Word>> call() => _repository.getWords();
}

class SaveWordUseCase {
  final VocabularyRepository _repository;
  SaveWordUseCase(this._repository);

  Future<void> call({
    required String word,
    required String meaning,
    required String translation,
  }) =>
      _repository.saveWord(
        word: word,
        meaning: meaning,
        translation: translation,
      );
}
