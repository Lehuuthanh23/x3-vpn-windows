import 'dart:convert';

import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/data/models/api_models.dart';

class AppWhiteListController {
  Future<List<AllowApp>> fetchApps(String token) async {
    final response = await ApiService.instance.post(
      'https://api.x3vpn.com/allowapp.v1.CustomerAllowAppService/FetchAllowApp',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'name_search': '',
        'pagination': {'page': 1, 'limit': 200},
      },
      name: 'FetchAllowApp',
    );
    if (response.statusCode != 200) {
      throw StateError('Failed to load apps: HTTP ${response.statusCode}');
    }
    final data = json.decode(response.body) as Map<String, dynamic>;
    if (data['error']?['code'] != 'ERROR_CODE_SUCCESS') {
      throw StateError('API Error: ${data['error']?['code']}');
    }
    return (data['allowApps'] as List<dynamic>? ?? const []).map((item) {
      final json = item as Map<String, dynamic>;
      return AllowApp(
        idAllowApp: json['idAllowApp']?.toString() ?? '',
        appName: json['name']?.toString() ?? json['appName']?.toString() ?? '',
      );
    }).toList();
  }

  Future<Set<String>> fetchEnabledAppIds({
    required String token,
    required String deviceId,
  }) async {
    final response = await fetchAllowAppOfDevice(
      token: token,
      idDevice: deviceId,
    );
    return response.allowApps.map((app) => app.idAllowApp).toSet();
  }

  Future<void> setAppEnabled({
    required String token,
    required String deviceId,
    required String appId,
    required bool enabled,
  }) =>
      configAllowAppOfDevice(
        authToken: token,
        idDevice: deviceId,
        idAllowApp: appId,
        isEnable: enabled,
      );
}
