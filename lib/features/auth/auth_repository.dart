import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../models/staff_user.dart';

class AuthRepository {
  final Dio _dio = ApiClient.instance.dio;

  /// تسجيل الدخول: بيقبل الإيميل أو رقم الهاتف. السيرفر بيحدد تلقائيًا نوعه.
  Future<StaffUser> login({
    required String emailOrPhone,
    required String password,
  }) async {
    const deviceName = 'android-staff-app';
    try {
      final response = await _dio.post('/login', data: {
        'email_or_phone': emailOrPhone,
        'password': password,
        'device_name': deviceName,
      });

      final token = response.data['token'] as String;
      final userJson = response.data['user'] as Map<String, dynamic>;
      final user = StaffUser.fromJson(userJson);

      // الباب على البوابة (EnsureStaff): لو مستخدم عادي (app_user) من غير دور وظيفي،
      // منمنعه من دخول تطبيق الموظفين من هنا بدل ما ياخد أخطاء 403 متفرقة في كل شاشة.
      if (!user.isSuperAdmin && (user.roles.isEmpty || user.roles.contains('app_user'))) {
        throw ApiException('هذا الحساب غير مخصص لموظفي الشركة. استخدم تطبيق العملاء بدلاً من ذلك.');
      }

      await TokenStorage.instance.saveToken(token);
      await TokenStorage.instance.saveDeviceName(deviceName);
      return user;
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  /// جلب بيانات المستخدم الحالي وصلاحياته (يُستخدم عند فتح التطبيق لو فيه توكن محفوظ).
  Future<StaffUser> fetchMe() async {
    try {
      final response = await _dio.get('/me');
      return StaffUser.fromJson(response.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } on DioException {
      // حتى لو السيرفر رفض (توكن منتهي أصلاً)، امسح بيانات الجلسة محليًا على أي حال.
    } finally {
      await TokenStorage.instance.clear();
    }
  }
}
