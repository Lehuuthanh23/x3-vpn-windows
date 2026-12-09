import 'package:x3vpn/core/storage/app_shared_preferences.dart';

class SharedPreferencesService {
  Future<bool> clearAll() async {
    return AppSP.clear();
  }

  Future<bool> clearUserData() async {
    await AppSP.remove(AppSPKey.userToken);
    await AppSP.remove(AppSPKey.userId);
    await AppSP.remove(AppSPKey.userProfile);
    return true;
  }

  bool? getBool(String key) {
    return AppSP.get<bool>(key);
  }

  double? getDouble(String key) {
    return AppSP.get<double>(key);
  }

  int? getInt(String key) {
    return AppSP.get<int>(key);
  }

  bool getIsFirstTime() {
    return getBool(AppSPKey.isFirstTime) ?? true;
  }

  String? getString(String key) {
    return AppSP.get<String>(key);
  }

  List<String>? getStringList(String key) {
    return AppSP.get<List<String>>(key);
  }

  String? getUserId() {
    return getString(AppSPKey.userId);
  }

  String? getUserProfile() {
    return getString(AppSPKey.userProfile);
  }

  String? getUserToken() {
    return getString(AppSPKey.userToken);
  }

  // Check if key exists
  bool hasKey(String key) {
    return AppSP.get<Object>(key) != null;
  }

  // Boolean operations
  Future<bool> setBool(String key, bool value) async {
    return AppSP.set(key, value);
  }

  // Double operations
  Future<bool> setDouble(String key, double value) async {
    return AppSP.set(key, value);
  }

  // Int operations
  Future<bool> setInt(String key, int value) async {
    return AppSP.set(key, value);
  }

  Future<bool> setIsFirstTime(bool value) async {
    return await setBool(AppSPKey.isFirstTime, value);
  }

  // String operations
  Future<bool> setString(String key, String value) async {
    return AppSP.set(key, value);
  }

  // List<String> operations
  Future<bool> setStringList(String key, List<String> value) async {
    return AppSP.set(key, value);
  }

  Future<bool> setUserId(String id) async {
    return await setString(AppSPKey.userId, id);
  }

  Future<bool> setUserProfile(String profile) async {
    return await setString(AppSPKey.userProfile, profile);
  }

  // Helper methods
  Future<bool> setUserToken(String token) async {
    return await setString(AppSPKey.userToken, token);
  }
}
