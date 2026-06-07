import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/word_model.dart';

abstract class LocalDataSource {
  Future<List<WordModel>> getWords();
  Future<void> saveWord(WordModel word);
  Future<void> syncWords(List<WordModel> words);
}

class LocalDataSourceImpl implements LocalDataSource {
  final FirebaseFirestore _firestore;

  LocalDataSourceImpl() : _firestore = FirebaseFirestore.instance;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.vocabularyCollection);

  @override
  Future<List<WordModel>> getWords() async {
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => WordModel.fromFirestore(doc)).toList();
  }

  @override
  Future<void> saveWord(WordModel word) async {
    await _collection.add(word.toFirestore());
  }

  @override
  Future<void> syncWords(List<WordModel> words) async {
    // Only add words from API that don't exist in Firestore (by word text)
    final existing = await getWords();
    final existingWords = existing.map((w) => w.word.toLowerCase()).toSet();

    final batch = _firestore.batch();
    for (final word in words) {
      if (!existingWords.contains(word.word.toLowerCase())) {
        final ref = _collection.doc();
        batch.set(ref, word.toFirestore());
      }
    }
    await batch.commit();
  }
}
