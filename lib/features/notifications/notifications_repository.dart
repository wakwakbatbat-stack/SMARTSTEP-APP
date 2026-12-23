import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/staff_notification.dart';

class NotificationsRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<StaffNotification>> fetchAll() async {
    try {
      final response = await _dio.get('/mobile/notifications');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.map((e) => StaffNotification.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
