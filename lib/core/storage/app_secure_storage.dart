import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class AppSecureStorageKeys {
  AppSecureStorageKeys._();

  static const token = 'token';
  static const encryptedToken = 'encrypted_token';
  static const savedPassword = 'saved_password';
}

final class AppSecureStorage {
  AppSecureStorage._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked,
    ),
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm:
          KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
  );

  static FlutterSecureStorage init() => _storage;

  static Future<void> write(String key, String? value) {
    return _storage.write(key: key, value: value);
  }

  static Future<String?> read(String key) => _storage.read(key: key);

  static Future<void> delete(String key) => _storage.delete(key: key);

  static Future<void> deleteAll() => _storage.deleteAll();

  static Future<void> setToken(String? token) {
    return write(AppSecureStorageKeys.token, token);
  }

  static Future<String?> getToken() => read(AppSecureStorageKeys.token);

  static Future<void> clearToken() => delete(AppSecureStorageKeys.token);

  static Future<void> resetToken() => clearToken();

  static Future<void> setEncryptedToken(String? token) {
    return write(AppSecureStorageKeys.encryptedToken, token);
  }

  static Future<String?> getEncryptedToken() {
    return read(AppSecureStorageKeys.encryptedToken);
  }

  static Future<void> setEncToken(String? token) => setEncryptedToken(token);

  static Future<String?> getEncToken() => getEncryptedToken();

  static Future<void> setSavedPassword(String password) {
    return write(AppSecureStorageKeys.savedPassword, password);
  }

  static Future<String?> getSavedPassword() {
    return read(AppSecureStorageKeys.savedPassword);
  }

  static Future<void> clearSavedPassword() {
    return delete(AppSecureStorageKeys.savedPassword);
  }
}
