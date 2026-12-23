import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../models/staff_user.dart';

/// يطابق مسارات app/Http/Controllers/Api/ProfileController.php فعليًا
/// (تم التأكد من الراوتس والميثودز، وكمان شكل الفورم ريكوست UpdateProfileRequest).
class ProfileRepository {
  final Dio _dio = ApiClient.instance.dio;

  Future<StaffUser> updateProfile({String? name, String? email, String? phone}) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (email != null) body['email'] = email;
      if (phone != null) body['phone'] = phone;
      final response = await _dio.put('/profile', data: body);
      return StaffUser.fromJson(response.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<StaffUser> updateLanguage(String preferredLanguage) async {
    try {
      final response = await _dio.put('/profile/language', data: {'preferred_language': preferredLanguage});
      return StaffUser.fromJson(response.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<StaffUser> uploadPhoto(File photo) async {
    try {
      final form = FormData.fromMap({
        'photo': await MultipartFile.fromFile(photo.path),
      });
      final response = await _dio.post('/profile/photo', data: form);
      return StaffUser.fromJson(response.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    try {
      await _dio.put('/profile/password', data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      });
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }

  Future<void> deleteAccount({required String password}) async {
    try {
      await _dio.post('/profile/delete', data: {'password': password});
    } on DioException catch (e) {
      throw ApiClient.instance.mapError(e);
    }
  }
}
