// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../data/datasources/local_data_source.dart';
// import '../../data/datasources/remote_data_source.dart';
// import '../../data/repositories/vocabulary_repository_impl.dart';
// import '../../domain/entities/word.dart';
// import '../../domain/repositories/vocabulary_repository.dart';
// import '../../domain/usecases/vocabulary_usecases.dart';

// // ─── Infrastructure Providers ────────────────────────────────────────────────

// final remoteDataSourceProvider = Provider<RemoteDataSource>(
//   (_) => RemoteDataSourceImpl(),
// );

// final localDataSourceProvider = Provider<LocalDataSource>(
//   (_) => LocalDataSourceImpl(),
// );

// final vocabularyRepositoryProvider = Provider<VocabularyRepository>(
//   (ref) => VocabularyRepositoryImpl(
//     remote: ref.watch(remoteDataSourceProvider),
//     local: ref.watch(localDataSourceProvider),
//   ),
// );

// // ─── Use Case Providers ───────────────────────────────────────────────────────

// final getWordsUseCaseProvider = Provider<GetWordsUseCase>(
//   (ref) => GetWordsUseCase(ref.watch(vocabularyRepositoryProvider)),
// );

// final saveWordUseCaseProvider = Provider<SaveWordUseCase>(
//   (ref) => SaveWordUseCase(ref.watch(vocabularyRepositoryProvider)),
// );

// // ─── State Notifier ───────────────────────────────────────────────────────────

// class VocabularyNotifier extends StateNotifier<AsyncValue<List<Word>>> {
//   final GetWordsUseCase _getWords;
//   final SaveWordUseCase _saveWord;

//   VocabularyNotifier({
//     required GetWordsUseCase getWords,
//     required SaveWordUseCase saveWord,
//   })  : _getWords = getWords,
//         _saveWord = saveWord {
//     loadWords();
//   }

//   Future<void> loadWords() async {
//     state = const AsyncValue.loading();
//     try {
//       final words = await _getWords();
//       state = AsyncValue.data(words);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }

//   Future<bool> addWord({
//     required String word,
//     required String meaning,
//     required String translation,
//   }) async {
//     try {
//       await _saveWord(word: word, meaning: meaning, translation: translation);
//       await loadWords(); // refresh list
//       return true;
//     } catch (_) {
//       return false;
//     }
//   }
// }

// final vocabularyProvider =
//     StateNotifierProvider<VocabularyNotifier, AsyncValue<List<Word>>>(
//   (ref) => VocabularyNotifier(
//     getWords: ref.watch(getWordsUseCaseProvider),
//     saveWord: ref.watch(saveWordUseCaseProvider),
//   ),
// );

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/datasources/remote_data_source.dart';
import '../../data/repositories/vocabulary_repository_impl.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

// ─── Infrastructure Providers ────────────────────────────────────────────────

final remoteDataSourceProvider = Provider<RemoteDataSource>(
  (_) => RemoteDataSourceImpl(),
);

final localDataSourceProvider = Provider<LocalDataSource>(
  (_) => LocalDataSourceImpl(),
);

final vocabularyRepositoryProvider = Provider<VocabularyRepository>(
  (ref) => VocabularyRepositoryImpl(
    remote: ref.watch(remoteDataSourceProvider),
    local: ref.watch(localDataSourceProvider),
  ),
);

// ─── Use Case Providers ───────────────────────────────────────────────────────

final getWordsUseCaseProvider = Provider<GetWordsUseCase>(
  (ref) => GetWordsUseCase(ref.watch(vocabularyRepositoryProvider)),
);

final saveWordUseCaseProvider = Provider<SaveWordUseCase>(
  (ref) => SaveWordUseCase(ref.watch(vocabularyRepositoryProvider)),
);

// ─── Notifier (Riverpod 2.x) ─────────────────────────────────────────────────

class VocabularyNotifier extends AsyncNotifier<List<Word>> {
  late GetWordsUseCase _getWords;
  late SaveWordUseCase _saveWord;

  @override
  Future<List<Word>> build() async {
    _getWords = ref.read(getWordsUseCaseProvider);
    _saveWord = ref.read(saveWordUseCaseProvider);
    return _getWords.call();
  }

  Future<void> loadWords() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getWords.call());
  }

  // Future<bool> addWord({
  //   required String word,
  //   required String meaning,
  //   required String translation,
  // }) async {
  //   try {
  //     await _saveWord.call(
  //       word: word,
  //       meaning: meaning,
  //       translation: translation,
  //     );
  //     await loadWords();
  //     return true;
  //   } catch (_) {
  //     return false;
  //   }
  // }
  Future<bool> addWord({
  required String word,
  required String meaning,
  required String translation,
}) async {
  try {
    await _saveWord.call(word: word, meaning: meaning, translation: translation);

    // ✅ Optimistic update — seedha current list mein add karo
    final currentList = state.value ?? [];
    final newWord = Word(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      word: word.trim(),
      meaning: meaning.trim(),
      translation: translation.trim(),
      createdAt: DateTime.now(),
    );
    state = AsyncValue.data([newWord, ...currentList]);

    // Background mein quietly refresh (user ko wait nahi karna)
    _getWords.call().then((words) {
      state = AsyncValue.data(words);
    });

    return true;
  } catch (_) {
    return false;
  }
}
}

final vocabularyProvider =
    AsyncNotifierProvider<VocabularyNotifier, List<Word>>(
  VocabularyNotifier.new,
);