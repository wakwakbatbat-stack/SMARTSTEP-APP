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

  Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveDeviceName(String name) => _storage.write(key: _deviceNameKey, value: name);

  Future<String?> readDeviceName() => _storage.read(key: _deviceNameKey);

  Future<void> clear() => _storage.deleteAll();
}
