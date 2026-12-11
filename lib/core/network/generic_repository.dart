import 'package:dio/dio.dart';
import 'api_client.dart';

/// Repository عام لأي endpoint لسه مش محتاج شاشة مخصصة بالكامل —
/// بيرجع الـ JSON خام عشان الـ widgets العامة (JsonListView / JsonDetailView) تعرضه.
/// لما تحدد شكل الحقول بالظبط من استجابة حقيقية، اعمل Model + Repository مخصص
/// (زي اللي اتعمل لطلبات الصيانة في features/maintenance) بدل الاعتماد على ده.
class GenericRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<Map<String, dynamic>>> fetchList(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get(path, queryParameters: query);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<Map<String, dynamic>> fetchObject(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get(path, queryParameters: query);
      final data = response.data;
      return (data is Map && data['data'] is Map) ? (data['data'] as Map).cast<String, dynamic>() : (data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<void> post(String path, {Map<String, dynamic>? data}) async {
    try {
      await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
