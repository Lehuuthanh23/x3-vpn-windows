import 'package:x3vpn/core/enum/user_state.dart';
import 'package:x3vpn/core/storage/app_secure_storage.dart';
import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'dart:convert';
import 'package:x3vpn/data/api/api_routes.dart';

class AuthService {
  // lưu trữ token
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userEmailKey = 'user_email';
  static const _lastAppOpenTimeKey = 'last_app_open_time';
  static const _userIdKey = 'user_id';
  static const _userStateKey = 'user_state';

  static const guestLoginUrl =
      "https://x3-be.biexce.com/auth.user.v1.UserService/GuestLogin";

  // Private constructor để đảm bảo chỉ có một instance (Singleton pattern)
  AuthService._internal();
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  /// Lưu access token và refresh token
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    UserState? userState,
  }) async {
    await AppSecureStorage.write(_accessTokenKey, accessToken);
    await AppSecureStorage.write(_refreshTokenKey, refreshToken);
    await _saveUserState(userState ?? UserState.authenticated);
  }

  /// Lưu user state
  Future<void> _saveUserState(UserState state) async {
    await AppSecureStorage.write(_userStateKey, state.name);
  }

  /// Public method to save user state
  Future<void> saveUserState(UserState state) async {
    await _saveUserState(state);
  }

  /// Lấy current user state
  Future<UserState> getUserState() async {
    final stateString = await AppSecureStorage.read(_userStateKey);
    if (stateString == null) return UserState.guest; // Default to guest

    try {
      return UserState.values.firstWhere((e) => e.name == stateString);
    } catch (e) {
      return UserState.guest;
    }
  }

  /// Lấy access token
  Future<String?> getAccessToken() async {
    return AppSecureStorage.read(_accessTokenKey);
  }

  /// Lấy refresh token
  Future<String?> getRefreshToken() async {
    return AppSecureStorage.read(_refreshTokenKey);
  }

  /// Lưu email người dùng
  Future<void> saveUserEmail(String email) async {
    await AppSecureStorage.write(_userEmailKey, email);
  }

  /// Lấy email người dùng
  Future<String?> getUserEmail() async {
    return AppSecureStorage.read(_userEmailKey);
  }

  /// Lưu thời gian mở app cuối cùng
  Future<void> saveLastAppOpenTime() async {
    final currentTime = DateTime.now().millisecondsSinceEpoch.toString();
    await AppSecureStorage.write(_lastAppOpenTimeKey, currentTime);
  }

  /// Lưu id người dùng
  Future<void> saveUserId(String userId) async {
    await AppSecureStorage.write(_userIdKey, userId);
  }

  /// Lấy id người dùng
  Future<String?> getUserId() async {
    return AppSecureStorage.read(_userIdKey);
  }

  /// Lấy thời gian mở app cuối cùng
  Future<DateTime?> getLastAppOpenTime() async {
    final timeString = await AppSecureStorage.read(_lastAppOpenTimeKey);
    if (timeString == null) return null;
    try {
      final timestamp = int.parse(timeString);
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } catch (e) {
      return null;
    }
  }

  /// Kiểm tra xem có cần refresh token không (nếu lần mở app cuối > 12 tiếng)
  Future<bool> shouldRefreshToken() async {
    final lastOpenTime = await getLastAppOpenTime();
    if (lastOpenTime == null) {
      // Lần đầu mở app, lưu thời gian hiện tại
      await saveLastAppOpenTime();
      return false;
    }

    final now = DateTime.now();
    final timeDifference = now.difference(lastOpenTime);
    print("timeDifference: ${timeDifference.inHours}");

    // Nếu đã qua 12 tiếng (43200000 milliseconds)
    return timeDifference.inHours >= 12;
  }

  /// Xóa token và thông tin người dùng (khi logout) - giữ lại device fingerprint
  Future<void> clearTokens() async {
    print('clearTokens nè');
    // Chỉ xóa những thông tin liên quan đến authentication
    // Giữ lại device fingerprint để không phải tạo lại
    await AppSecureStorage.delete(_accessTokenKey);
    await AppSecureStorage.delete(_refreshTokenKey);
    await AppSecureStorage.delete(_userEmailKey);
    await AppSecureStorage.delete(_lastAppOpenTimeKey);
    await AppSecureStorage.delete(
        _userStateKey); // Clear user state to prevent conflicts
  }

  /// Authenticate with Apple
  Future<Map<String, dynamic>> authWithApple({
    required String identityToken,
    required String authorizationCode,
    String? email,
    String? fullName,
  }) async {
    final response = await ApiService.instance.post(
      '${ApiRoutes.baseUrl}${ApiRoutes.appleAuth}',
      headers: {'Content-Type': 'application/json'},
      body: {
        'identityToken': identityToken,
        'authorizationCode': authorizationCode,
        'email': email,
        'fullName': fullName,
      },
      name: 'AuthApple',
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'access': data['accessToken'],
        'refresh': data['refreshToken'],
      };
    } else {
      throw Exception('Apple authentication failed: ${response.body}');
    }
  }

  /// Authenticate with Google
  Future<Map<String, dynamic>> authWithGoogle({
    required String idToken,
    String? email,
    String? displayName,
  }) async {
    final response = await ApiService.instance.post(
      '${ApiRoutes.baseUrl}${ApiRoutes.googleAuth}',
      headers: {'Content-Type': 'application/json'},
      body: {
        'idToken': idToken,
        'email': email,
        'displayName': displayName,
      },
      name: 'AuthGoogle',
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'access': data['accessToken'],
        'refresh': data['refreshToken'],
      };
    } else {
      throw Exception('Google authentication failed: ${response.body}');
    }
  }

  Future<bool> loginAsGuest() async {
    try {
      final response = await guestLogin();
      final errorCode = response['error']?['code'];
      if (errorCode == "ERROR_CODE_SUCCESS") {
        final accessToken = response['accessToken'];
        final refreshToken = response['refreshToken'];
        if (accessToken != null) {
          // Save tokens with guest state directly
          await saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
            userState: UserState.guest,
          );
          return true;
        }
      }

      print('[Auth] Guest login failed: $errorCode');
      return false;
    } catch (e) {
      print('[Auth] Error during guest login: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> guestLogin() async {
    final wgPublicKey = await DeviceService().getDeviceFingerprint();
    final phoneName = await DeviceService().getDeviceName();
    final bodyRequest = {'clientPublicWg': wgPublicKey, 'phoneName': phoneName};
    final resp = await ApiService.instance.post(
      guestLoginUrl,
      headers: {'Content-Type': 'application/json'},
      body: bodyRequest,
      name: 'GuestLogin',
    );
    final data = jsonDecode(resp.body);
    return data;
  }
}
