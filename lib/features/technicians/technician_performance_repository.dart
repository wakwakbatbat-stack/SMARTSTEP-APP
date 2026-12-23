import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/technician_performance.dart';

class TechnicianPerformanceRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<TechnicianPerformance> fetchMe() => _fetch('/mobile/technicians/me/performance');

  Future<TechnicianPerformance> fetchFor(int technicianId) =>
      _fetch('/mobile/technicians/$technicianId/performance');

  Future<TechnicianPerformance> _fetch(String path) async {
    try {
      final response = await _dio.get(path);
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data;
      return TechnicianPerformance.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
