import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

final class AppSPKey {
  AppSPKey._();

  static const themeMode = 'theme_mode';
  static const userToken = 'user_token';
  static const userId = 'user_id';
  static const isFirstTime = 'is_first_time';
  static const userProfile = 'user_profile';
  static const language = 'language';
  static const languageCode = 'languageCode';
  static const tunnelingMode = 'tunneling_mode';
  static const onboardingV2 = 'isOnboarding_v2';
  static const isLoggedIn = 'isLoggedIn';
  static const lastFreeServerChange = 'last_free_server_change';
  static const hasConnectedVpnBefore = 'has_connected_vpn_before';
  static const guestBannerSnoozedUntil = 'guest_banner_snoozed_until';
  static const selectedLocationName = 'selected_location_name';
  static const selectedLocationFlag = 'selected_location_flag';
  static const selectedLocationServerId = 'selected_location_server_id';
  static const connectionStartTime = 'connection_start_time';
  static const isConnectedState = 'is_connected_state';
  static const vpnDisconnectDeadline = 'vpn_disconnect_deadline';
  static const hasShownFreeVpnIntro = 'has_shown_free_vpn_intro';
}

final class AppSP {
  AppSP._();

  static SharedPreferences? _preferences;

  static Future<void> init() async {
    _preferences ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('AppSP.init() must be called first.');
    }
    return preferences;
  }

  static Future<bool> set(String key, Object value) {
    return switch (value) {
      String value => _instance.setString(key, value),
      int value => _instance.setInt(key, value),
      double value => _instance.setDouble(key, value),
      bool value => _instance.setBool(key, value),
      List<String> value => _instance.setStringList(key, value),
      _ => Future<bool>.value(false),
    };
  }

  static T? get<T>(String key) {
    if (!_instance.containsKey(key)) return null;

    return switch (T) {
      const (String) => _instance.getString(key) as T?,
      const (int) => _instance.getInt(key) as T?,
      const (double) => _instance.getDouble(key) as T?,
      const (bool) => _instance.getBool(key) as T?,
      const (List<String>) => _instance.getStringList(key) as T?,
      _ => _instance.get(key) as T?,
    };
  }

  static Future<bool> remove(String key) => _instance.remove(key);

  static Future<bool> clear() => _instance.clear();

  static Future<bool> setJson(String key, Object? value) {
    return _instance.setString(key, jsonEncode(value));
  }

  static Object? getJson(String key) {
    final value = _instance.getString(key);
    return value == null ? null : jsonDecode(value);
  }
}

typedef AppSharedPreferences = AppSP;
