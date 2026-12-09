import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:x3vpn/app/utils/logger_utils.dart';

/// Central HTTP client for the whole app.
///
/// All network calls should go through [ApiService] so request/response
/// logging stays consistent and readable in debug console.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static ApiService? _instance;

  /// Shared singleton. Prefer [ServiceLocator.api] after app init.
  static ApiService get instance => _instance ??= ApiService();

  static void bind(ApiService service) {
    _instance = service;
  }

  final http.Client _client;
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// Renews a guest token after `ERROR_CODE_UNAUTHORIZED`. Registered during
  /// app startup. Authenticated sessions must not be replaced here.
  Future<String?> Function()? recoverGuestToken;

  Future<String?>? _guestTokenRenewal;
  bool _renewingGuestToken = false;

  Future<http.Response> get(
    String url, {
    Map<String, String>? headers,
    String? name,
    Duration? timeout,
    bool freshConnection = false,
  }) {
    return _send(
      method: 'GET',
      url: url,
      headers: headers,
      name: name,
      timeout: timeout,
      freshConnection: freshConnection,
    );
  }

  Future<http.Response> post(
    String url, {
    Map<String, String>? headers,
    Object? body,
    String? name,
    Duration? timeout,
    int maxRetries = 0,
    Duration retryDelay = const Duration(milliseconds: 300),
    bool freshConnection = false,
  }) {
    return _send(
      method: 'POST',
      url: url,
      headers: headers,
      body: body,
      name: name,
      timeout: timeout,
      maxRetries: maxRetries,
      retryDelay: retryDelay,
      freshConnection: freshConnection,
    );
  }

  Future<http.Response> put(
    String url, {
    Map<String, String>? headers,
    Object? body,
    String? name,
    Duration? timeout,
  }) {
    return _send(
      method: 'PUT',
      url: url,
      headers: headers,
      body: body,
      name: name,
      timeout: timeout,
    );
  }

  Future<http.Response> delete(
    String url, {
    Map<String, String>? headers,
    Object? body,
    String? name,
    Duration? timeout,
  }) {
    return _send(
      method: 'DELETE',
      url: url,
      headers: headers,
      body: body,
      name: name,
      timeout: timeout,
    );
  }

  Future<http.Response> _send({
    required String method,
    required String url,
    Map<String, String>? headers,
    Object? body,
    String? name,
    Duration? timeout,
    int maxRetries = 0,
    Duration retryDelay = const Duration(milliseconds: 300),
    bool freshConnection = false,
  }) async {
    if (maxRetries < 0) {
      throw ArgumentError.value(
          maxRetries, 'maxRetries', 'Must be non-negative');
    }

    final apiName = name ?? _apiNameFromUrl(url);
    final requestHeaders = _normalizeHeaders(headers);
    final encodedBody = _encodeBody(body);
    final uri = Uri.parse(url);
    var unauthorizedRetried = false;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      final startedAt = DateTime.now();
      _logRequest(
        apiName: apiName,
        method: method,
        url: url,
        headers: requestHeaders,
        body: encodedBody,
      );

      try {
        final requestClient = freshConnection ? http.Client() : _client;
        late final http.Response response;
        try {
          response = await _performRequest(
            client: requestClient,
            method: method,
            uri: uri,
            headers: requestHeaders,
            body: encodedBody,
            timeout: timeout ?? defaultTimeout,
          );
        } finally {
          if (freshConnection) requestClient.close();
        }
        final elapsed = DateTime.now().difference(startedAt);
        _logResponse(
          apiName: apiName,
          method: method,
          url: url,
          statusCode: response.statusCode,
          body: response.body,
          elapsed: elapsed,
        );

        if (_isRetryableStatus(response.statusCode) && attempt < maxRetries) {
          await _waitBeforeRetry(retryDelay, attempt);
          continue;
        }
        if (!unauthorizedRetried &&
            !_renewingGuestToken &&
            !_isGuestLoginRequest(url) &&
            _isUnauthorized(response)) {
          final token = await _renewGuestToken();
          if (token != null && token.isNotEmpty) {
            unauthorizedRetried = true;
            _setAuthorization(requestHeaders, token);
            attempt--;
            continue;
          }
        }
        return response;
      } on TimeoutException catch (error, stack) {
        if (attempt < maxRetries) {
          await _waitBeforeRetry(retryDelay, attempt);
          continue;
        }
        _logError(
          apiName: apiName,
          method: method,
          url: url,
          error: 'Timeout after ${timeout ?? defaultTimeout}',
          elapsed: DateTime.now().difference(startedAt),
          stack: stack,
        );
        Error.throwWithStackTrace(error, stack);
      } on http.ClientException catch (error, stack) {
        if (attempt < maxRetries) {
          await _waitBeforeRetry(retryDelay, attempt);
          continue;
        }
        _logError(
          apiName: apiName,
          method: method,
          url: url,
          error: error,
          elapsed: DateTime.now().difference(startedAt),
          stack: stack,
        );
        Error.throwWithStackTrace(error, stack);
      } catch (error, stack) {
        _logError(
          apiName: apiName,
          method: method,
          url: url,
          error: error,
          elapsed: DateTime.now().difference(startedAt),
          stack: stack,
        );
        Error.throwWithStackTrace(error, stack);
      }
    }

    throw StateError('HTTP request retry loop exited unexpectedly');
  }

  Future<http.Response> _performRequest({
    required http.Client client,
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    required String? body,
    required Duration timeout,
  }) {
    switch (method) {
      case 'GET':
        return client.get(uri, headers: headers).timeout(timeout);
      case 'POST':
        return client.post(uri, headers: headers, body: body).timeout(timeout);
      case 'PUT':
        return client.put(uri, headers: headers, body: body).timeout(timeout);
      case 'DELETE':
        return client
            .delete(uri, headers: headers, body: body)
            .timeout(timeout);
      default:
        throw UnsupportedError('HTTP method not supported: $method');
    }
  }

  bool _isRetryableStatus(int statusCode) =>
      statusCode == 502 || statusCode == 503 || statusCode == 504;

  bool _isGuestLoginRequest(String url) => url.contains('GuestLogin');

  bool _isUnauthorized(http.Response response) {
    if (response.statusCode == 401) return true;
    if (response.body.isEmpty) return false;
    try {
      final data = jsonDecode(response.body);
      if (data is! Map) return false;
      final error = data['error'];
      final code = error is Map ? error['code'] : data['code'];
      return code == 'ERROR_CODE_UNAUTHORIZED';
    } catch (_) {
      return false;
    }
  }

  Future<String?> _renewGuestToken() {
    final pending = _guestTokenRenewal;
    if (pending != null) return pending;

    late final Future<String?> run;
    run = _renewGuestTokenOnce().whenComplete(() {
      if (identical(_guestTokenRenewal, run)) {
        _guestTokenRenewal = null;
      }
    });
    _guestTokenRenewal = run;
    return run;
  }

  Future<String?> _renewGuestTokenOnce() async {
    final recover = recoverGuestToken;
    if (recover == null) return null;
    _renewingGuestToken = true;
    try {
      return await recover();
    } catch (error) {
      debugPrint('Guest token recovery failed: $error');
      return null;
    } finally {
      _renewingGuestToken = false;
    }
  }

  void _setAuthorization(Map<String, String> headers, String token) {
    String? authorizationKey;
    for (final key in headers.keys) {
      if (key.toLowerCase() == 'authorization') {
        authorizationKey = key;
        break;
      }
    }
    headers[authorizationKey ?? 'Authorization'] = 'Bearer $token';
  }

  Future<void> _waitBeforeRetry(Duration retryDelay, int attempt) {
    if (retryDelay == Duration.zero) return Future.value();
    return Future<void>.delayed(retryDelay * (attempt + 1));
  }

  Map<String, String> _normalizeHeaders(Map<String, String>? headers) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };
  }

  String? _encodeBody(Object? body) {
    if (body == null) return null;
    if (body is String) return body;
    return jsonEncode(body);
  }

  String _apiNameFromUrl(String url) {
    try {
      final path = Uri.parse(url).path;
      if (path.isEmpty || path == '/') return 'UnknownApi';
      final segments = path.split('/').where((s) => s.isNotEmpty).toList();
      return segments.isEmpty ? 'UnknownApi' : segments.last;
    } catch (_) {
      return 'UnknownApi';
    }
  }

  String _requestToken(Map<String, String> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() != 'authorization') continue;
      final value = entry.value;
      if (value.isEmpty) return '(none)';
      // Request logs only run in debug mode. Keep the complete Authorization
      // value here so the token sent to the backend can be inspected exactly.
      return kDebugMode ? value : '***';
    }
    return '(none)';
  }

  String _prettyBody(String? body) {
    if (body == null || body.isEmpty) return '(empty)';
    try {
      final decoded = jsonDecode(body);
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(_redactSensitiveFields(decoded));
    } catch (_) {
      return body;
    }
  }

  dynamic _redactSensitiveFields(dynamic value) {
    if (value is Map) {
      return value.map((key, nested) {
        final keyStr = key.toString().toLowerCase();
        final isSensitive = keyStr.contains('token') ||
            keyStr.contains('password') ||
            keyStr.contains('rawconfig') ||
            keyStr.contains('privatekey') ||
            keyStr.contains('otp') ||
            keyStr.contains('authorization') ||
            keyStr.contains('receiptdata') ||
            keyStr.contains('identitytoken') ||
            keyStr.contains('authorizationcode');
        if (isSensitive && nested is String && nested.isNotEmpty) {
          final preview =
              nested.length > 8 ? '${nested.substring(0, 8)}…***' : '***';
          return MapEntry(key, preview);
        }
        return MapEntry(key, _redactSensitiveFields(nested));
      });
    }
    if (value is List) {
      return value.map(_redactSensitiveFields).toList();
    }
    return value;
  }

  void _logRequest({
    required String apiName,
    required String method,
    required String url,
    required Map<String, String> headers,
    required String? body,
  }) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('========== API REQUEST ==========')
      ..writeln('API: $apiName')
      ..writeln('Method: $method')
      ..writeln('URL: $url')
      ..writeln('Token: ${_requestToken(headers)}')
      ..writeln('Body:')
      ..writeln(_prettyBody(body))
      ..writeln('=================================');
    logPlain(buffer.toString());
  }

  void _logResponse({
    required String apiName,
    required String method,
    required String url,
    required int statusCode,
    required String body,
    required Duration elapsed,
  }) {
    if (!kDebugMode) return;
    final ok = statusCode >= 200 && statusCode < 300;
    final buffer = StringBuffer()
      ..writeln('========== API RESPONSE =========')
      ..writeln('API: $apiName')
      ..writeln('Method: $method')
      ..writeln('URL: $url')
      ..writeln('Status: $statusCode')
      ..writeln('Time: ${elapsed.inMilliseconds}ms')
      ..writeln('Body:')
      ..writeln(_prettyBody(body))
      ..writeln('=================================');
    if (ok) {
      logPlain(buffer.toString());
    } else {
      logPlain(buffer.toString());
    }
  }

  void _logError({
    required String apiName,
    required String method,
    required String url,
    required Object error,
    required Duration elapsed,
    StackTrace? stack,
  }) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('========== API ERROR ============')
      ..writeln('API: $apiName')
      ..writeln('Method: $method')
      ..writeln('URL: $url')
      ..writeln('Time: ${elapsed.inMilliseconds}ms')
      ..writeln('Error: $error')
      ..writeln('=================================');
    logPlain(buffer.toString(), error: error, stackTrace: stack);
  }

  void dispose() {
    _client.close();
  }
}
