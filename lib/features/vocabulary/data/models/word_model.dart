import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/word.dart';

class WordModel extends Word {
  const WordModel({
    required super.id,
    required super.word,
    required super.meaning,
    required super.translation,
    super.createdAt,
  });

  // From Firestore document
  factory WordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WordModel(
      id: doc.id,
      word: data['word'] as String? ?? '',
      meaning: data['meaning'] as String? ?? '',
      translation: data['translation'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // From Node.js API response JSON
  factory WordModel.fromJson(Map<String, dynamic> json) {
    return WordModel(
      id: json['id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'word': word,
        'meaning': meaning,
        'translation': translation,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
