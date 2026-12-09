import 'package:x3vpn/core/enum/user_state.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/data/api/internal_api.dart';

enum LoginAuthFailure { invalidOtp, invalidAccount, missingTokens }

class LoginAuthException implements Exception {
  const LoginAuthException(this.failure);

  final LoginAuthFailure failure;

  @override
  String toString() => failure.name;
}

/// Authentication API and secure-storage operations used by the login flow.
class LoginAuthController {
  LoginAuthController({
    AuthService? authService,
    DeviceService? deviceService,
  })  : _authService = authService ?? AuthService(),
        _deviceService = deviceService ?? DeviceService();

  final AuthService _authService;
  final DeviceService _deviceService;

  Future<void> requestEmailOtp(String email) async {
    await ApiService.instance.post(
      loginWithEmailUrl,
      headers: {'Content-Type': 'application/json'},
      body: {'email': email, 'isOtp': true},
      name: 'LoginWithEmail',
    );
  }

  Future<String> verifyEmailOtp({
    required String email,
    required String otp,
    Future<void> Function()? beforeSaveTokens,
  }) async {
    final fingerprint = await _deviceService.getDeviceFingerprint();
    final deviceName = await _deviceService.getDeviceName();
    final tokenResponse = await fetchAuthToken(
      email: email,
      otp: otp,
      deviceFingerprint: fingerprint,
      deviceName: deviceName,
    );

    await beforeSaveTokens?.call();
    await _authService.saveTokens(
      accessToken: tokenResponse.accessToken,
      refreshToken: tokenResponse.refreshToken,
    );
    await _saveNormalUserProfile(tokenResponse.accessToken,
        failure: LoginAuthFailure.invalidOtp);
    return tokenResponse.accessToken;
  }

  Future<String> signInWithSocial({
    required String provider,
    required String identityToken,
    required String userIdentifier,
    required String email,
    required String authorizationCode,
    Future<void> Function()? beforeSaveTokens,
  }) async {
    final response = await socialAuth(
      signWith: provider,
      identityToken: identityToken,
      userIdentifier: userIdentifier,
      email: email,
      authorizationCode: authorizationCode,
    );
    final accessToken = response['accessToken'] as String?;
    final refreshToken = response['refreshToken'] as String?;
    if (accessToken == null ||
        accessToken.isEmpty ||
        (provider == 'apple' && refreshToken == null)) {
      throw const LoginAuthException(LoginAuthFailure.missingTokens);
    }

    await beforeSaveTokens?.call();
    await _authService.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken ?? '',
    );
    await _saveNormalUserProfile(accessToken,
        failure: LoginAuthFailure.invalidAccount);
    return accessToken;
  }

  Future<void> _saveNormalUserProfile(
    String accessToken, {
    required LoginAuthFailure failure,
  }) async {
    final profile = await fetchMe(token: accessToken);
    if (profile.roleName != 'Normal User') {
      await _authService.clearTokens();
      throw LoginAuthException(failure);
    }

    await _authService.saveUserEmail(profile.email);
    await _authService.saveUserId(profile.idUser);
    await _authService.saveUserState(UserState.authenticated);
  }
}
