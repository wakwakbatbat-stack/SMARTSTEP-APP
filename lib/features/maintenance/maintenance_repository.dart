import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/maintenance_request.dart';

class MaintenanceRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<MaintenanceRequest>> fetchMine() => _fetchList('/mobile/maintenance-requests/mine');

  Future<List<MaintenanceRequest>> fetchTechnicianRequests() =>
      _fetchList('/mobile/maintenance-requests/technician');

  Future<List<MaintenanceRequest>> fetchSupervisorIndex() =>
      _fetchList('/mobile/maintenance-requests/supervisor');

  Future<List<MaintenanceRequest>> _fetchList(String path) async {
    try {
      final response = await _dio.get(path);
      final data = response.data;
      // بعض الـ endpoints في لارافيل بترجع pagination ({"data": [...]}), والبعض بيرجع مصفوفة مباشرة.
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.map((e) => MaintenanceRequest.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<MaintenanceRequest> fetchDetail(int id) async {
    try {
      final response = await _dio.get('/mobile/maintenance-requests/$id');
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data;
      return MaintenanceRequest.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<void> updateStatus(int id, String status) async {
    try {
      await _dio.put('/mobile/maintenance-requests/$id/status', data: {'status': status});
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
