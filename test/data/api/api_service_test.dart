import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:x3vpn/data/api/api_service.dart';

void main() {
  group('ApiService retries', () {
    test('retries an opted-in POST after a transport failure', () async {
      var attempts = 0;
      final service = ApiService(
        client: MockClient((request) async {
          attempts++;
          if (attempts == 1) throw http.ClientException('connection reset');
          return http.Response('{}', 200);
        }),
      );

      final response = await service.post(
        'https://example.com/read-only-rpc',
        body: const <String, dynamic>{},
        maxRetries: 2,
        retryDelay: Duration.zero,
      );

      expect(response.statusCode, 200);
      expect(attempts, 2);
    });

    test('does not retry a POST unless the caller opts in', () async {
      var attempts = 0;
      final service = ApiService(
        client: MockClient((request) async {
          attempts++;
          throw http.ClientException('connection reset');
        }),
      );

      await expectLater(
        service.post('https://example.com/mutation'),
        throwsA(isA<http.ClientException>()),
      );
      expect(attempts, 1);
    });

    test('retries a guest unauthorized response once with the renewed token',
        () async {
      final tokens = <String?>[];
      final service = ApiService(
        client: MockClient((request) async {
          tokens.add(request.headers['authorization']);
          if (tokens.length == 1) {
            return http.Response(
              '{"error":{"code":"ERROR_CODE_UNAUTHORIZED"}}',
              200,
            );
          }
          return http.Response('{"error":{"code":"ERROR_CODE_SUCCESS"}}', 200);
        }),
      );
      service.recoverGuestToken = () async => 'renewed-guest-token';

      final response = await service.post(
        'https://example.com/subscription',
        headers: const {'Authorization': 'Bearer expired'},
      );

      expect(response.statusCode, 200);
      expect(tokens, ['Bearer expired', 'Bearer renewed-guest-token']);
    });

    test('retries temporary gateway responses', () async {
      var attempts = 0;
      final service = ApiService(
        client: MockClient((request) async {
          attempts++;
          return http.Response('{}', attempts == 1 ? 503 : 200);
        }),
      );

      final response = await service.post(
        'https://example.com/read-only-rpc',
        maxRetries: 1,
        retryDelay: Duration.zero,
      );

      expect(response.statusCode, 200);
      expect(attempts, 2);
    });
  });
}
