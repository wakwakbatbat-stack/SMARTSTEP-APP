import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/store_request.dart';

class StoreRequestsRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<StoreRequest>> fetchRequests() async {
    try {
      final response = await _dio.get('/mobile/store/requests');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : (data as List);
      return list.map((e) => StoreRequest.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
