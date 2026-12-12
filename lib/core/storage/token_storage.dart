import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// تخزين آمن (مشفّر) لتوكن الدخول — بيستخدم Keystore على أندرويد.
class TokenStorage {
  TokenStorage._internal();
  static final TokenStorage instance = TokenStorage._internal();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _tokenKey = 'auth_token';
  static const _deviceNameKey = 'device_name';
  static const _rememberedEmailKey = 'remembered_email_or_phone';
  static const _rememberedPasswordKey = 'remembered_password';

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveDeviceName(String name) => _storage.write(key: _deviceNameKey, value: name);

  Future<String?> readDeviceName() => _storage.read(key: _deviceNameKey);

  /// خاصية "تذكرني": بتحفظ بيانات الدخول مشفّرة عشان الموظف ما يضطرش
  /// يكتبها من الأول في كل مرة. بتتمسح لو الموظف شال علامة "تذكرني".
  Future<void> saveRememberedCredentials(String emailOrPhone, String password) async {
    await _storage.write(key: _rememberedEmailKey, value: emailOrPhone);
    await _storage.write(key: _rememberedPasswordKey, value: password);
  }

  Future<({String emailOrPhone, String password})?> readRememberedCredentials() async {
    try {
      final email = await _storage.read(key: _rememberedEmailKey);
      final password = await _storage.read(key: _rememberedPasswordKey);
      if (email == null || password == null) return null;
      return (emailOrPhone: email, password: password);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearRememberedCredentials() async {
    await _storage.delete(key: _rememberedEmailKey);
    await _storage.delete(key: _rememberedPasswordKey);
  }

  /// مسح التوكن بس (مش بيانات "تذكرني") — بيتستخدم وقت اللوج أوت أو انتهاء الجلسة.
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _deviceNameKey);
  }
}
