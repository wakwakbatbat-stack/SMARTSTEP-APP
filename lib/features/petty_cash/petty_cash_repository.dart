import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/petty_cash_summary.dart';

class PettyCashRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<PettyCashSummary> fetchMe() async {
    try {
      final response = await _dio.get('/mobile/petty-cash/me');
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data']
          : response.data;
      return PettyCashSummary.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
