import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/cleaning_unit.dart';

class CleaningRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<CleaningUnit>> fetchUnits() async {
    try {
      final response = await _dio.get('/cleaning/units');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.map((e) => CleaningUnit.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
