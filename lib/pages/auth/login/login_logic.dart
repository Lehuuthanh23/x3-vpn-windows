import 'dart:async';

import 'package:flutter/material.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:x3vpn/core/services/windows_google_auth_service.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:x3vpn/core/helpers/device_subscription_helper.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/data/controllers/login_auth_controller.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/pages/home/home_logic.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/routes/app_routes.dart';

class LoginLogic extends GetxController {
  LoginLogic(this._authController);

  final LoginAuthController _authController;
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final otpController = TextEditingController();

  bool showOtpField = false;
  bool isLoading = false;
  String? email;

  Future<void> continueWithEmail(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (!await _confirmDisconnectBeforeLogin(context)) return;

    email = emailController.text;
    showOtpField = true;
    update();
    try {
      await _authController.requestEmailOtp(emailController.text);
    } catch (error) {
      if (context.mounted) _showError(context, error.toString());
    }
  }

  Future<void> verifyOtp(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (!await _confirmDisconnectBeforeLogin(context)) return;
    _setLoading(true);
    try {
      final accessToken = await _authController.verifyEmailOtp(
        email: email!,
        otp: otpController.text,
        beforeSaveTokens: _disconnectVpnBeforeTokenSwap,
      );

      // Keep device/subscription setup non-blocking for OTP login.
      try {
        if (context.mounted) {
          final setupSucceeded =
              await DeviceSubscriptionHelper.setupUserSubscriptionAndDevice(
            accessToken: accessToken,
            context: context,
            showErrorMessages: true,
          );
          // ignore: avoid_print
          print(setupSucceeded
              ? '✅ Device and subscription setup completed successfully'
              : '⚠️ Device and subscription setup failed, but allowing login to continue');
        }
      } catch (error) {
        debugPrint('⚠️ Device setup error (non-blocking): $error');
      }

      await _goToHome();
    } on LoginAuthException catch (error) {
      if (context.mounted) {
        _showError(context, _localizedAuthError(context, error.failure));
      }
    } catch (error) {
      if (context.mounted) _showError(context, error.toString());
      // ignore: avoid_print
      print('Error on VerifyOtp: $error');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginWithApple(BuildContext context) async {
    if (!AppPlatform.supportsAppleSignIn) {
      _showError(context, 'Apple Sign-In is only available on iOS');
      return;
    }
    if (!await _confirmDisconnectBeforeLogin(context)) return;

    _setLoading(true);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      debugPrint(
          'Apple sign-in successful - credential ready for backend integration');
      debugPrint('User ID: ${credential.userIdentifier}');
      debugPrint(
          'Authorization Code available: ${credential.authorizationCode.isNotEmpty}');
      debugPrint('email: ${credential.email}');
      debugPrint('autho code: ${credential.authorizationCode}');
      debugPrint('identity token: ${credential.identityToken}');

      final accessToken = await _authController.signInWithSocial(
        provider: 'apple',
        identityToken: credential.identityToken!,
        userIdentifier: credential.userIdentifier!,
        email: credential.email ?? '',
        authorizationCode: credential.authorizationCode,
        beforeSaveTokens: _disconnectVpnBeforeTokenSwap,
      );
      if (context.mounted) {
        await _setupDeviceForSocialLogin(context, accessToken);
      }
      await _goToHome();
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        debugPrint('Apple sign-in canceled by user');
      } else {
        debugPrint('Apple sign-in error: $error');
        if (context.mounted) {
          _showError(context, 'Apple sign-in failed: $error');
        }
      }
    } on LoginAuthException catch (error) {
      if (context.mounted) {
        _showError(context, _localizedAuthError(context, error.failure));
      }
    } catch (error) {
      debugPrint('Apple sign-in error: $error');
      if (context.mounted) _showError(context, 'Apple sign-in failed: $error');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loginWithGoogle(BuildContext context) async {
    if (!await _confirmDisconnectBeforeLogin(context)) return;
    _setLoading(true);
    try {
      // Mobile dùng SDK `google_sign_in`; Windows dùng OAuth 2.0 PKCE + loopback
      // (plugin không hỗ trợ nền tảng đó). Cả hai đều trả về cùng bộ
      // (idToken, userId, email) để tái dùng toàn bộ luồng phía sau.
      final _GoogleIdentity identity = AppPlatform.supportsNativeGoogleSignIn
          ? await _googleIdentityNative()
          : await _googleIdentityWindows();

      debugPrint('ID Token received: ${identity.identityToken.isNotEmpty}');
      debugPrint('Sending ID Token to backend - no second dialog needed');
      final accessToken = await _authController.signInWithSocial(
        provider: 'google',
        identityToken: identity.identityToken,
        userIdentifier: identity.userId,
        email: identity.email,
        authorizationCode: '',
        beforeSaveTokens: _disconnectVpnBeforeTokenSwap,
      );
      if (context.mounted) {
        await _setupDeviceForSocialLogin(context, accessToken);
      }
      await _goToHome();
    } on GoogleSignInException catch (error) {
      debugPrint('GoogleSignInException: ${error.code} - ${error.description}');
      if (error.code == GoogleSignInExceptionCode.canceled) {
        debugPrint('Google sign-in canceled by user');
        return;
      }
      if (context.mounted) {
        _showError(context,
            'Google sign-in failed: ${error.description ?? 'Unknown error'}');
      }
    } on LoginAuthException catch (error) {
      if (context.mounted) {
        _showError(context, _localizedAuthError(context, error.failure));
      }
    } catch (error) {
      debugPrint('Google sign-in error: $error');
      if (context.mounted) _showError(context, 'Google sign-in failed: $error');
    } finally {
      _setLoading(false);
    }
  }

  Future<_GoogleIdentity> _googleIdentityNative() async {
    await GoogleSignIn.instance.initialize(
      clientId: null,
      serverClientId: null,
    );
    final user = await GoogleSignIn.instance.authenticate();
    debugPrint('Google sign-in successful');
    debugPrint('User: ${user.displayName}');
    debugPrint('Email: ${user.email}');
    debugPrint('ID: ${user.id}');

    final identityToken = user.authentication.idToken;
    if (identityToken == null || identityToken.isEmpty) {
      throw Exception('Failed to get Google ID token');
    }
      return _GoogleIdentity(
        identityToken: identityToken,
        userId: user.id,
        email: user.email,
      );
  }

  Future<_GoogleIdentity> _googleIdentityWindows() async {
    final result = await WindowsGoogleAuthService().signIn();
    debugPrint('Google sign-in successful via PKCE loopback');
    debugPrint('Email: ${result.email}');
    debugPrint('ID: ${result.userId}');
    return _GoogleIdentity(
      identityToken: result.idToken,
      userId: result.userId,
      email: result.email,
    );
  }

  Future<void> resendCode(BuildContext context) async {
    CustomSnackBar.show(
      context,
      message: '${L10n.of(context).codeResentTo} $email',
    );
    try {
      await _authController.requestEmailOtp(emailController.text);
    } catch (error) {
      if (context.mounted) _showError(context, error.toString());
    }
  }

  void backToEmail() {
    showOtpField = false;
    otpController.clear();
    update();
  }

  Future<void> _setupDeviceForSocialLogin(
    BuildContext context,
    String accessToken,
  ) async {
    try {
      final setupSucceeded =
          await DeviceSubscriptionHelper.setupUserSubscriptionAndDevice(
        accessToken: accessToken,
        context: context,
        showErrorMessages: true,
      );
      if (!setupSucceeded) {
        // ignore: avoid_print
        print('⚠️ Device and subscription setup failed for social login');
      }
    } catch (error) {
      debugPrint('⚠️ Device setup error during social login: $error');
      if (context.mounted) _showError(context, 'Device setup failed: $error');
    }
  }

  Future<void> _goToHome() async {
    await AppSP.set(AppSPKey.isLoggedIn, true);

    if (Get.isRegistered<VpnLogic>()) {
      await Get.find<VpnLogic>().prepareForAuthenticatedSession();
    }
    if (Get.isRegistered<HomeLogic>()) {
      Get.find<HomeLogic>().changeSection(AppRoutes.vpnScreen);
    }

    // ProfileLogic can survive behind the login route (fenix) and still hold
    // the guest snapshot created during logout. Refresh it immediately after
    // authentication so opening/backing into Profile never requires a manual
    // pull-to-refresh to show the signed-in user.
    if (Get.isRegistered<ProfileLogic>()) {
      unawaited(_refreshProfileAfterAuthentication());
    }

    AppNavigator.replace(AppRoutes.privacyOnboardingScreen);
  }

  Future<void> _refreshProfileAfterAuthentication() async {
    try {
      await Get.find<ProfileLogic>().reloadAccount();
    } catch (error) {
      debugPrint('Profile refresh after authentication failed: $error');
    }
  }

  Future<void> _disconnectVpnBeforeTokenSwap() async {
    if (!Get.isRegistered<VpnLogic>()) return;
    await Get.find<VpnLogic>().disconnectBeforeLogin();
  }

  Future<bool> _confirmDisconnectBeforeLogin(BuildContext context) async {
    if (!Get.isRegistered<VpnLogic>()) return true;
    final vpn = Get.find<VpnLogic>();
    if (!await vpn.hasActiveTunnel()) return true;
    if (!context.mounted) return false;

    final l10n = L10n.of(context);
    final confirmed = await CustomDialog.show<bool>(
      context: context,
      title: l10n.loginDisconnectVpnTitle,
      message: l10n.loginDisconnectVpnMessage,
      icon: Icons.vpn_lock_outlined,
      type: CustomDialogType.warning,
      primaryText: l10n.loginDisconnectVpnConfirm,
      primaryResult: true,
      secondaryText: l10n.cancel,
      secondaryResult: false,
    );
    if (confirmed != true || !context.mounted) return false;

    final disconnected = await vpn.disconnectBeforeLogin();
    if (!disconnected && context.mounted) {
      _showError(context, l10n.loginDisconnectVpnFailed);
    }
    return disconnected;
  }

  String _localizedAuthError(BuildContext context, LoginAuthFailure failure) {
    final l10n = L10n.of(context);
    switch (failure) {
      case LoginAuthFailure.invalidOtp:
        return l10n.invalidOtp;
      case LoginAuthFailure.invalidAccount:
        return l10n.invalidAccount;
      case LoginAuthFailure.missingTokens:
        return l10n.somethingWentWrong;
    }
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    CustomSnackBar.error(context, message);
  }

  void _setLoading(bool value) {
    isLoading = value;
    update();
  }

  @override
  void onClose() {
    emailController.dispose();
    otpController.dispose();
    super.onClose();
  }
}

/// Google identity collected from either the native SDK or the Windows
/// PKCE loopback flow. Kept as a small value object so the shared tail of
/// [LoginLogic.loginWithGoogle] is identical on every platform.
class _GoogleIdentity {
  const _GoogleIdentity({
    required this.identityToken,
    required this.userId,
    required this.email,
  });

  final String identityToken;
  final String userId;
  final String email;
}
