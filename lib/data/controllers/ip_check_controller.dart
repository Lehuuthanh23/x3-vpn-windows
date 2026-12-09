import 'package:x3vpn/data/api/api_service.dart';

class IpCheckController {
  Future<String> fetchPublicIp() async {
    final response = await ApiService.instance.get(
      'https://myip.x3vpn.com',
      headers: {
        'User-Agent': 'X3VPN-iOS/1.0',
        'Accept': 'text/plain',
      },
      name: 'FetchPublicIp',
      timeout: const Duration(seconds: 10),
      // A long-lived HTTP client may reuse a socket opened before WireGuard
      // connected, which would expose the physical IP. Force a new transport
      // so route selection happens against the current VPN state.
      freshConnection: true,
    );
    if (response.statusCode != 200) {
      throw StateError('Server error: ${response.statusCode}');
    }
    return response.body.trim();
  }
}
