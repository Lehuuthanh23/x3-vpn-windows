import 'package:flutter_test/flutter_test.dart';
import 'package:x3vpn/data/models/api_models.dart';

void main() {
  test('parses the connected country returned with WireGuard config', () {
    final config = WireGuardConfigResponse.fromJson({
      'error': {'code': 'ERROR_CODE_SUCCESS'},
      'rawConfig': '[Interface]',
      'publicIp': '64.176.83.97',
      'countryName': ' Singapore ',
    });

    expect(config.countryName, 'Singapore');
    expect(config.publicIp, '64.176.83.97');
  });
}
