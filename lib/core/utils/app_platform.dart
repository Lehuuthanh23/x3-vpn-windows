import 'dart:io';

import 'package:flutter/foundation.dart';

/// Tập trung mọi kiểm tra nền tảng/năng lực của app để không phải rải
/// `Platform.isIOS` / `Platform.isAndroid` khắp View và Logic.
abstract final class AppPlatform {
  static bool get isWindows => !kIsWeb && Platform.isWindows;
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get isIOS => !kIsWeb && Platform.isIOS;
  static bool get isMacOS => !kIsWeb && Platform.isMacOS;
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);
  static bool get isMobile => isAndroid || isIOS;

  /// App Store / Google Play Billing chỉ tồn tại trên di động. Trên Windows
  /// `in_app_purchase` không có implementation nên mọi gọi phải được guard.
  static bool get supportsNativeIap => isAndroid || isIOS;

  /// `google_sign_in` không hỗ trợ Windows; trên Windows dùng
  /// OAuth 2.0 PKCE + loopback (xem `WindowsGoogleAuthService`).
  /// macOS dùng implementation darwin của plugin (cần `GIDClientID` + URL
  /// scheme trong `macos/Runner/Info.plist`).
  static bool get supportsNativeGoogleSignIn => isAndroid || isIOS || isMacOS;

  static bool get supportsAppleSignIn => isIOS;

  /// Split tunneling theo tên ứng dụng (Android `ExcludedApplications`)
  /// không được `wireguard-windows` hỗ trợ.
  static bool get supportsPerAppTunneling => isAndroid;
}
