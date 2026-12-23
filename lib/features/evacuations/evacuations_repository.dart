import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/evacuation.dart';

class EvacuationsRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<Evacuation>> fetchEvacuations() async {
    try {
      final response = await _dio.get('/mobile/evacuations');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.map((e) => Evacuation.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
