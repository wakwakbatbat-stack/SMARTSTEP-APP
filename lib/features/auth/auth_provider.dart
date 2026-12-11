import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../models/staff_user.dart';
import 'auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// حالة تسجيل الدخول للتطبيق بالكامل — متاحة لأي شاشة عبر Provider.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  AuthStatus status = AuthStatus.unknown;
  StaffUser? user;
  String? lastError;
  bool isLoading = false;

  /// يتنفذ عند فتح التطبيق: لو فيه توكن محفوظ، بيجرب يجيب بيانات المستخدم بيه.
  Future<void> bootstrap() async {
    final token = await TokenStorage.instance.readToken();
    if (token == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      user = await _repository.fetchMe();
      status = AuthStatus.authenticated;
    } catch (_) {
      await TokenStorage.instance.clear();
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String emailOrPhone, String password) async {
    isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      user = await _repository.login(emailOrPhone: emailOrPhone, password: password);
      status = AuthStatus.authenticated;
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      lastError = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      lastError = 'حدث خطأ غير متوقع، برجاء المحاولة مرة أخرى.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// تحديث بيانات المستخدم (مثلاً بعد تعديل البروفايل أو تغيير اللغة).
  void updateUser(StaffUser updated) {
    user = updated;
    notifyListeners();
  }
}
