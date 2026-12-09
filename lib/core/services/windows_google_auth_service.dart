import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// Kết quả đăng nhập Google trên Windows (định dạng giống [GoogleSignInAccount]
/// trên mobile) để `LoginLogic` re-dụng 100% luồng `signInWithSocial`.
class WindowsGoogleAuthResult {
  const WindowsGoogleAuthResult({
    required this.idToken,
    required this.userId,
    required this.email,
  });

  final String idToken;
  final String userId;
  final String email;
}

/// Google Sign-In cho Windows: OAuth 2.0 Authorization Code + PKCE, nhận
/// callback qua HTTP server loopback `http://127.0.0.1:<port>/callback`.
///
/// `google_sign_in` không có implementation Windows nên trên desktop app
/// mở trình duyệt hệ thống, Google redirect về loopback, app đổi `code`
/// lấy `id_token` rồi gửi vào `AuthGoogleOAuth2` như trên mobile.
class WindowsGoogleAuthService {
  /// TODO(release-windows): thay bằng OAuth 2.0 Client ID loại "Desktop app"
  /// tạo trong Google Cloud Console (cùng project với client Android/iOS) và
  /// thông báo cho backend chấp nhận `aud` này tại `AuthGoogleOAuth2`.
  static const String windowsClientId =
      'REPLACE_WITH_WINDOWS_DESKTOP_CLIENT_ID.apps.googleusercontent.com';

  static const _authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth';
  static const _tokenEndpoint = 'https://oauth2.googleapis.com/token';
  static const _callbackPath = '/callback';
  static const _signInTimeout = Duration(minutes: 3);

  HttpServer? _server;
  Completer<String>? _codeCompleter;
  String? _expectedState;

  Future<WindowsGoogleAuthResult> signIn() async {
    final codeVerifier = _randomToken(64);
    final codeChallenge = await _codeChallenge(codeVerifier);
    final state = _randomToken(32);

    final redirectUri = await _bindLoopbackServer();
    final authUri = Uri.parse(_authEndpoint).replace(
      queryParameters: {
        'client_id': windowsClientId,
        'redirect_uri': redirectUri.toString(),
        'response_type': 'code',
        'scope': 'openid email profile',
        'code_challenge': codeChallenge,
        'code_challenge_method': 'S256',
        'state': state,
        'prompt': 'select_account',
      },
    );

    try {
      final browserOpened = await launchUrl(
        authUri,
        mode: LaunchMode.externalApplication,
      );
      if (!browserOpened) {
        throw StateError('Could not open the browser for Google sign-in.');
      }

      final code = await _waitForAuthorizationCode(state);
      final tokens =
          await _exchangeCodeForTokens(code, codeVerifier, redirectUri);

      final idToken = tokens['id_token'];
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google response is missing id_token.');
      }

      final payload = _decodeJwtPayload(idToken);
      final userId = payload['sub']?.toString() ?? '';
      final email = payload['email']?.toString() ?? '';
      if (userId.isEmpty) {
        throw StateError('Google id_token is missing the subject id.');
      }
      return WindowsGoogleAuthResult(
        idToken: idToken,
        userId: userId,
        email: email,
      );
    } finally {
      await _teardown();
    }
  }

  /// Binds one ephemeral port on 127.0.0.1; Google chỉ cho phép loopback
  /// redirect dạng `http://127.0.0.1:<port>` cho desktop client.
  Future<Uri> _bindLoopbackServer() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server = server;
    server.listen(_handleCallback, onError: (Object error) {
      debugPrint('Google loopback server error: $error');
      _failPending(error);
    });
    return Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: server.port,
      path: _callbackPath,
    );
  }

  void _handleCallback(HttpRequest request) {
    try {
      final params = request.uri.queryParameters;
      final error = params['error'];
      final code = params['code'];
      final state = params['state'];

      if (error != null) {
        _respond(request, 400, 'Google sign-in failed: $error');
        _failPending(StateError('Google returned an error: $error'));
        return;
      }
      final expectedState = _expectedState;
      if (code == null || state == null || expectedState == null || state != expectedState) {
        _respond(request, 400, 'Invalid OAuth callback.');
        return;
      }

      _respond(request, 200, _successPageHtml);
      final completer = _codeCompleter;
      _codeCompleter = null;
      completer?.complete(code);
    } catch (error) {
      debugPrint('Failed to handle Google OAuth callback: $error');
    } finally {
      // Chỉ cần đúng 1 callback; đóng server luôn để không mở cổng thừa.
      unawaited(_teardown());
    }
  }

  void _respond(HttpRequest request, int status, String body) {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.html
      ..write(body)
      ..close();
  }

  Future<String> _waitForAuthorizationCode(String state) {
    _expectedState = state;
    _codeCompleter = Completer<String>();
    return _codeCompleter!.future.timeout(
      _signInTimeout,
      onTimeout: () => throw TimeoutException(
        'Google sign-in timed out. The browser callback was never received.',
      ),
    );
  }

  Future<Map<String, dynamic>> _exchangeCodeForTokens(
    String code,
    String codeVerifier,
    Uri redirectUri,
  ) async {
    final response = await http
        .post(
          Uri.parse(_tokenEndpoint),
          headers: const {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'client_id': windowsClientId,
            'code': code,
            'code_verifier': codeVerifier,
            'grant_type': 'authorization_code',
            'redirect_uri': redirectUri.toString(),
          },
        )
        .timeout(const Duration(seconds: 30));

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || payload['error'] != null) {
      throw StateError(
        'Failed to exchange authorization code: '
        '${payload['error_description'] ?? payload['error'] ?? response.statusCode}',
      );
    }
    return payload;
  }

  Map<String, dynamic> _decodeJwtPayload(String jwt) {
    final parts = jwt.split('.');
    if (parts.length < 2) {
      throw const FormatException('Malformed Google id_token.');
    }
    var base64 = parts[1].replaceAll('-', '+').replaceAll('_', '/');
    switch (base64.length % 4) {
      case 2:
        base64 += '==';
        break;
      case 3:
        base64 += '=';
        break;
    }
    final decoded = utf8.decode(base64Decode(base64));
    return jsonDecode(decoded) as Map<String, dynamic>;
  }

  Future<String> _codeChallenge(String codeVerifier) async {
    final digest = await Sha256().hash(utf8.encode(codeVerifier));
    final encoded = base64UrlEncode(digest.bytes);
    return encoded.replaceAll('=', '');
  }

  String _randomToken(int length) {
    const alphabet =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return List.generate(length, (_) => alphabet[random.nextInt(alphabet.length)])
        .join();
  }

  void _failPending(Object error) {
    final completer = _codeCompleter;
    _codeCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.completeError(error);
    }
  }

  Future<void> _teardown() async {
    final server = _server;
    _server = null;
    if (server != null) {
      await server.close(force: true);
    }
    final completer = _codeCompleter;
    _codeCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.completeError(
        StateError('Google sign-in was interrupted.'),
      );
    }
  }

  static String get _successPageHtml => '''
<!doctype html>
<html>
  <head><meta charset="utf-8"><title>X3 VPN</title></head>
  <body style="font-family: sans-serif; display:grid; place-items:center; height:100vh; margin:0; background:#0B132B; color:#fff;">
    <div style="text-align:center;">
      <h2>Đăng nhập thành công</h2>
      <p>Bạn có thể đóng tab này và quay lại X3 VPN.</p>
    </div>
  </body>
</html>
''';
}
