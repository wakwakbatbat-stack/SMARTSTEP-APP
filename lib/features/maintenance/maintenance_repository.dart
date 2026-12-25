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
      final list = _extractList(response.data);
      return list.map((e) => MaintenanceRequest.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  /// استجابات هذا النظام بتيجي بأشكال مختلفة حسب الـ endpoint:
  /// - مصفوفة مباشرة: [ ... ]
  /// - pagination مباشر: {"data": [ ... ]}
  /// - ملفوف داخل success wrapper (زي /maintenance-requests/supervisor):
  ///   {"success": true, "data": {"data": [ ... ], "meta": {...}, "links": {...}}}
  /// الدالة دي بتتعامل مع الثلاث حالات بدل ما تفترض شكل واحد بس (ده السبب اللي كان
  /// بيكسر تبويب "كل الطلبات" لأي حد بيستخدم endpoint الـ supervisor).
  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final inner = data['data'];
      if (inner is List) return inner;
      if (inner is Map && inner['data'] is List) return inner['data'] as List;
    }
    return const [];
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
