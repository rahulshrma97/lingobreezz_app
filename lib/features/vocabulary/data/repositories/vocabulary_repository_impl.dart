import '../../domain/entities/word.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../models/word_model.dart';

class VocabularyRepositoryImpl implements VocabularyRepository {
  final RemoteDataSource _remote;
  final LocalDataSource _local;

  VocabularyRepositoryImpl({
    required RemoteDataSource remote,
    required LocalDataSource local,
  })  : _remote = remote,
        _local = local;

  @override
  Future<List<Word>> getWords() async {
    try {
      // 1. Fetch from Node.js API
      final apiWords = await _remote.getWords();

      // 2. Sync new API words to Firestore (avoids duplicates)
      if (apiWords.isNotEmpty) {
        await _local.syncWords(apiWords);
      }
    } catch (_) {
      // If API fails, silently fall through to Firestore
    }

    // 3. Always return from Firestore as source of truth
    return _local.getWords();
  }

  @override
  Future<void> saveWord({
    required String word,
    required String meaning,
    required String translation,
  }) async {
    final model = WordModel(
      id: '',
      word: word.trim(),
      meaning: meaning.trim(),
      translation: translation.trim(),
    );
    await _local.saveWord(model);
  }
}
