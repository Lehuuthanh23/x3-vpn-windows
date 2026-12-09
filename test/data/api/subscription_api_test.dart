import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/data/api/internal_api.dart';

void main() {
  test('subscription sharing APIs map request bodies', () async {
    final requests = <String, List<Map<String, dynamic>>>{};
    ApiService.bind(ApiService(client: MockClient((request) async {
      requests
          .putIfAbsent(request.url.path, () => [])
          .add(jsonDecode(request.body) as Map<String, dynamic>);
      if (request.url.path.endsWith('/FetchSubscriptionMember')) {
        return http.Response(
          jsonEncode({
            'error': {'code': 'ERROR_CODE_SUCCESS'},
            'members': [],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/AddSubscriptionMember')) {
        return http.Response(
          jsonEncode({
            'error': {'code': 'ERROR_CODE_SUCCESS'},
            'member': {'idUser': 'user-id', 'email': 'a@example.com'},
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'error': {'code': 'ERROR_CODE_SUCCESS'},
        }),
        200,
      );
    })));

    await fetchSubscriptionMember(
      token: 'token',
      idSubscription: 'subscription-id',
    );
    await addSubscriptionMember(
      token: 'token',
      idSubscription: 'subscription-id',
      email: 'a@example.com',
    );
    await removeSubscriptionMember(
      token: 'token',
      idSubscription: 'subscription-id',
      idUser: 'user-id',
    );
    await removeSubscriptionMember(
      token: 'token',
      idSubscription: 'subscription-id',
    );

    expect(
      requests['/subscription.v1.CustomerSubscriptionService/'
              'FetchSubscriptionMember']!
          .single,
      {'idSubscription': 'subscription-id'},
    );
    expect(
      requests['/subscription.v1.CustomerSubscriptionService/'
              'AddSubscriptionMember']!
          .single,
      {
        'idSubscription': 'subscription-id',
        'email': 'a@example.com',
      },
    );
    expect(
      requests['/subscription.v1.CustomerSubscriptionService/'
          'RemoveSubscriptionMember'],
      [
        {
          'idSubscription': 'subscription-id',
          'idUser': 'user-id',
        },
        {'idSubscription': 'subscription-id'},
      ],
    );
  });

  test('available location APIs include subscription tier filter', () async {
    final requests = <String, Map<String, dynamic>>{};
    ApiService.bind(ApiService(client: MockClient((request) async {
      requests[request.url.path] =
          jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'error': {'code': 'ERROR_CODE_SUCCESS'},
          'countries': [],
          'nodeVpns': [],
        }),
        200,
      );
    })));

    await fetchAvailableCountry(
      token: 'token',
      idSubscription: 'subscription-id',
    );
    await fetchAvailableServerOfCountry(
      token: 'token',
      idCountry: 1,
      idSubscription: 'subscription-id',
    );

    expect(
      requests['/subscription.v1.CustomerSubscriptionService/'
          'FetchAvailableCountry'],
      {'idSubscription': 'subscription-id'},
    );
    expect(
      requests['/subscription.v1.CustomerSubscriptionService/'
          'FetchAvailableServerOfCountry'],
      {
        'idCountry': 1,
        'idSubscription': 'subscription-id',
      },
    );
  });

  test('free VPN APIs use POST JSON and map backend state', () async {
    final requests = <http.Request>[];
    ApiService.bind(ApiService(client: MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/FetchAppConfig')) {
        return http.Response(
          jsonEncode({
            'config': {'freeSecondsPerDay': '7200'},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/Me')) {
        return http.Response(
          jsonEncode({
            'error': {'code': 'ERROR_CODE_SUCCESS'},
            'remainingFree': '3700',
            'isFreeVpnOn': true,
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'error': {'code': 'ERROR_CODE_SUCCESS'},
          'state': {
            'remainingFree':
                request.url.path.endsWith('/StartFreeVpn') ? '3600' : '3500',
            'isFreeVpnOn': request.url.path.endsWith('/StartFreeVpn'),
          },
        }),
        200,
      );
    })));

    final config = await fetchAppConfig();
    final me = await fetchMe(token: 'token');
    final started = await startFreeVpn(token: 'token');
    final stopped = await stopFreeVpn(token: 'token');

    expect(config.freeSecondsPerDay, 7200);
    expect(me.remainingFree, 3700);
    expect(me.isFreeVpnOn, isTrue);
    expect(started.remainingFree, 3600);
    expect(started.isFreeVpnOn, isTrue);
    expect(stopped.remainingFree, 3500);
    expect(stopped.isFreeVpnOn, isFalse);
    expect(requests, hasLength(4));
    expect(requests.every((request) => request.method == 'POST'), isTrue);
    expect(
        requests.every((request) => jsonDecode(request.body) is Map), isTrue);
    expect(requests[1].headers['authorization'], 'Bearer token');
    expect(requests[2].headers['authorization'], 'Bearer token');
    expect(requests[3].headers['authorization'], 'Bearer token');
  });
}
