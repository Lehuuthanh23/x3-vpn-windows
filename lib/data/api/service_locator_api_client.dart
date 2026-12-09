import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:x3vpn/app/utils/logger_utils.dart';

import 'package:x3vpn/data/api/api_routes.dart';
import 'package:x3vpn/app/services/service_locator.dart';

/// Dio-based client used by feature APIs that prefer Dio.
/// Request/response logging mirrors [ApiService].
class ApiClient {
  static BaseOptions defaultOptions = BaseOptions(
    baseUrl: ApiRoutes.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'accept': 'application/json',
      'Content-Type': 'application/json',
    },
  );

  Dio dio;

  ApiClient({BaseOptions? options}) : dio = Dio(options ?? defaultOptions) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.baseUrl = ApiRoutes.baseUrl;
          options.extra['startedAt'] = DateTime.now();
          _logDioRequest(options);
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logDioResponse(response);
          return handler.next(response);
        },
        onError: (DioException exception, handler) {
          _logDioError(exception);
          return handler.next(exception);
        },
      ),
    );
  }

  Future<Options> createOptions() async {
    String? token = await getToken();
    return Options(
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
  }

  Future<Response> delete(String path, {Map<String, dynamic>? data}) async {
    return dio.delete(
      path,
      data: data,
      options: await createOptions(),
    );
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return dio.get(
      path,
      queryParameters: queryParameters,
      options: await createOptions(),
    );
  }

  Future<String?> getToken() async {
    final sharedPrefsService = ServiceLocator.sharedPrefs;
    return sharedPrefsService.getUserToken();
  }

  Future<Response> post(String path, {Object? data}) async {
    return dio.post(
      path,
      data: data,
      options: await createOptions(),
    );
  }

  Future<Response> put(String path, {Map<String, dynamic>? data}) async {
    return dio.put(path, data: data, options: await createOptions());
  }

  String _apiName(RequestOptions options) {
    final segments =
        options.path.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isNotEmpty) return segments.last;
    return options.path.isEmpty ? 'UnknownApi' : options.path;
  }

  String _requestToken(Map<String, dynamic> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toString().toLowerCase() != 'authorization') continue;
      final value = entry.value?.toString() ?? '';
      if (value.isEmpty) return '(none)';
      // Dio request logging is debug-only; expose the exact bearer value for
      // authentication diagnostics while release builds continue to hide it.
      return kDebugMode ? value : '***';
    }
    return '(none)';
  }

  String _pretty(dynamic data) {
    if (data == null) return '(empty)';
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return data is String
          ? encoder.convert(_redactSensitiveFields(jsonDecode(data)))
          : encoder.convert(_redactSensitiveFields(data));
    } catch (_) {
      return data.toString();
    }
  }

  dynamic _redactSensitiveFields(dynamic value) {
    if (value is Map) {
      return value.map((key, nested) {
        final normalizedKey = key.toString().toLowerCase();
        final sensitive = normalizedKey.contains('token') ||
            normalizedKey.contains('password') ||
            normalizedKey.contains('otp') ||
            normalizedKey.contains('authorization') ||
            normalizedKey.contains('receiptdata');
        if (sensitive && nested is String && nested.isNotEmpty) {
          final preview =
              nested.length > 8 ? '${nested.substring(0, 8)}…***' : '***';
          return MapEntry(key, preview);
        }
        return MapEntry(key, _redactSensitiveFields(nested));
      });
    }
    if (value is List) return value.map(_redactSensitiveFields).toList();
    return value;
  }

  void _logDioRequest(RequestOptions options) {
    if (!kDebugMode) return;
    final buffer = StringBuffer()
      ..writeln('========== API REQUEST ==========')
      ..writeln('API: ${_apiName(options)}')
      ..writeln('Method: ${options.method}')
      ..writeln('URL: ${options.uri}')
      ..writeln('Token: ${_requestToken(options.headers)}')
      ..writeln('Body:')
      ..writeln(_pretty(options.data))
      ..writeln('=================================');
    logPlain(buffer.toString());
  }

  void _logDioResponse(Response response) {
    if (!kDebugMode) return;
    final startedAt = response.requestOptions.extra['startedAt'] as DateTime?;
    final elapsed = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    final status = response.statusCode ?? 0;
    final buffer = StringBuffer()
      ..writeln('========== API RESPONSE =========')
      ..writeln('API: ${_apiName(response.requestOptions)}')
      ..writeln('Method: ${response.requestOptions.method}')
      ..writeln('URL: ${response.requestOptions.uri}')
      ..writeln('Status: $status')
      ..writeln('Time: ${elapsed.inMilliseconds}ms')
      ..writeln('Body:')
      ..writeln(_pretty(response.data))
      ..writeln('=================================');
    if (status >= 200 && status < 300) {
      logPlain(buffer.toString());
    } else {
      logPlain(buffer.toString());
    }
  }

  void _logDioError(DioException exception) {
    if (!kDebugMode) return;
    final startedAt = exception.requestOptions.extra['startedAt'] as DateTime?;
    final elapsed = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    final buffer = StringBuffer()
      ..writeln('========== API ERROR ============')
      ..writeln('API: ${_apiName(exception.requestOptions)}')
      ..writeln('Method: ${exception.requestOptions.method}')
      ..writeln('URL: ${exception.requestOptions.uri}')
      ..writeln('Status: ${exception.response?.statusCode}')
      ..writeln('Time: ${elapsed.inMilliseconds}ms')
      ..writeln('Error: ${exception.message}')
      ..writeln('Body:')
      ..writeln(_pretty(exception.response?.data))
      ..writeln('=================================');
    logPlain(buffer.toString(), error: exception);
  }
}
