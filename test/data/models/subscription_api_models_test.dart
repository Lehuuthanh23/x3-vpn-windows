import 'package:flutter_test/flutter_test.dart';
import 'package:x3vpn/data/models/api_models.dart';

void main() {
  group('subscription API models', () {
    test('maps sharing fields and string int64 values', () {
      final response = SubscriptionResponse.fromJson({
        'error': {'code': 'ERROR_CODE_SUCCESS'},
        'subscription': [
          {
            'idSubscription': 'subscription-id',
            'idPlan': 'plan-id',
            'expiredAt': '1799208131',
            'currentDevice': '1',
            'maxDevice': '5',
            'isOwner': true,
            'maxMember': '3',
          },
        ],
      });

      final subscription = response.subscription.single;
      expect(subscription.isOwner, isTrue);
      expect(subscription.maxMember, 3);
      expect(subscription.currentDevice, 1);
      expect(subscription.maxDevice, 5);
    });

    test('uses protobuf JSON defaults for omitted sharing fields', () {
      final subscription = SubscriptionData.fromJson({});

      expect(subscription.isOwner, isFalse);
      expect(subscription.maxMember, 0);
    });

    test('maps member list and omitted deviceCount', () {
      final response = SubscriptionMemberResponse.fromJson({
        'error': {'code': 'ERROR_CODE_SUCCESS'},
        'members': [
          {
            'idUser': 'user-id',
            'email': 'a@example.com',
            'createdAt': '1796617347',
          },
        ],
        'maxMember': '3',
      });

      expect(response.isSuccess, isTrue);
      expect(response.maxMember, 3);
      expect(response.members.single.deviceCount, 0);
    });

    test('preserves business error code and message', () {
      final response = AddSubscriptionMemberResponse.fromJson({
        'error': {
          'code': 'ERROR_CODE_SUBSCRIPTION_EXIST',
          'message': 'Already a member',
        },
      });

      expect(response.isSuccess, isFalse);
      expect(response.errorCode, 'ERROR_CODE_SUBSCRIPTION_EXIST');
      expect(response.errorMessage, 'Already a member');
      expect(response.member, isNull);
    });

    test('maps app config and free VPN state numeric strings', () {
      final config = AppConfigResponse.fromJson({
        'config': {'freeSecondsPerDay': '7200'},
      });
      final state = FreeVpnState.fromJson({
        'remainingFree': '-1',
        'isFreeVpnOn': true,
      });

      expect(config.freeSecondsPerDay, 7200);
      expect(state.remainingFree, -1);
      expect(state.isFreeVpnOn, isTrue);
    });

    test('maps remaining free state from Me response', () {
      final me = RoleResponse.fromJson({
        'remainingFree': '3599',
        'isFreeVpnOn': false,
      });

      expect(me.remainingFree, 3599);
      expect(me.isFreeVpnOn, isFalse);
    });
  });
}
