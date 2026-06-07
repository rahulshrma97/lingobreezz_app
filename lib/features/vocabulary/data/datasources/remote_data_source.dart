import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/word_model.dart';

abstract class RemoteDataSource {
  Future<List<WordModel>> getWords();
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final Dio _dio;

  RemoteDataSourceImpl()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        );

  @override
  Future<List<WordModel>> getWords() async {
    try {
      final response = await _dio.get(AppConstants.wordsEndpoint);
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List<dynamic>? ?? [];
      return list
          .map((e) => WordModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('API Error: ${e.message}');
    }
  }
}
