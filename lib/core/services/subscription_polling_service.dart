import 'dart:async';
import 'package:flutter/material.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/core/helpers/device_subscription_helper.dart';

class SubscriptionPollingService {
  static const int _maxPollAttempts = 20;
  static const Duration _pollInterval = Duration(seconds: 1);

  static Future<bool> startPollingAfterPurchase({
    required String accessToken,
    required BuildContext context,
    required Function(String) onStatusUpdate,
  }) async {
    print(
        '🔄 [SubscriptionPolling] Starting subscription polling after purchase...');

    int baselineCount = 0;
    List<String> baselineSubscriptionIds = [];

    try {
      onStatusUpdate('Getting baseline subscription status...');
      print('📊 [SubscriptionPolling] Fetching baseline subscription count...');

      final baselineResponse = await fetchSubscription(token: accessToken);
      baselineCount = baselineResponse.subscription.length;
      baselineSubscriptionIds = baselineResponse.subscription
          .map((sub) => sub.idSubscription)
          .toList();
    } catch (e) {
      onStatusUpdate('Failed to get baseline subscription status');
      return false;
    }

    // STEP 2: Start polling with comparison
    int attempts = 0;

    while (attempts < _maxPollAttempts) {
      attempts++;

      try {
        onStatusUpdate('On progress...');
        print(
            '🔍 [SubscriptionPolling] Poll attempt $attempts/$_maxPollAttempts');

        // Fetch current subscriptions
        final subscriptionResponse =
            await fetchSubscription(token: accessToken);
        final subscriptions = subscriptionResponse.subscription;
        final currentCount = subscriptions.length;
        final currentSubscriptionIds =
            subscriptions.map((sub) => sub.idSubscription).toList();

        print(
            '📦 [SubscriptionPolling] Current: $currentCount subscriptions (baseline: $baselineCount)');

        if (currentCount > baselineCount) {
          final newSubscriptionIds = currentSubscriptionIds
              .where((id) => !baselineSubscriptionIds.contains(id))
              .toList();

          print('✅ [SubscriptionPolling] New subscription(s) detected!');
          print(
              '✅ [SubscriptionPolling] Baseline: $baselineCount → Current: $currentCount (+${currentCount - baselineCount})');
          print(
              '✅ [SubscriptionPolling] New subscription IDs: $newSubscriptionIds');

          onStatusUpdate('New subscription detected! Setting up device...');

          try {
            final latestSubscription =
                subscriptions.isNotEmpty ? subscriptions.last : null;
            print(
                '🎯 [SubscriptionPolling] Using latest subscription: ${latestSubscription?.idSubscription}');

            final setupSuccess = await DeviceSubscriptionHelper
                .setupUserSubscriptionAndDeviceOptimized(
              accessToken: accessToken,
              context: context,
              subscriptions: subscriptions,
              forceSubscriptionId: latestSubscription?.idSubscription,
              showErrorMessages: false,
            );

            if (setupSuccess) {
              print(
                  "✅ [SubscriptionPolling] Device and subscription setup completed successfully");
              onStatusUpdate('Setup completed successfully!');
              return true;
            } else {
              print(
                  "⚠️ [SubscriptionPolling] Device setup failed after subscription detection");
              onStatusUpdate('Setup failed, but subscription was detected');
              return false;
            }
          } catch (e) {
            print("⚠️ [SubscriptionPolling] Device setup error: $e");
            onStatusUpdate('Setup error occurred');
            return false;
          }
        } else if (currentCount == baselineCount) {
          print(
              '⏳ [SubscriptionPolling] No change detected (still $currentCount subscriptions)');
        } else {
          print(
              '⚠️ [SubscriptionPolling] Subscription count decreased: $baselineCount → $currentCount');
        }

        // If not the last attempt, wait before next poll
        if (attempts < _maxPollAttempts) {
          await Future.delayed(_pollInterval);
        }
      } catch (e) {
        print(
            '❌ [SubscriptionPolling] Error during poll attempt $attempts: $e');

        // If not the last attempt, wait before next poll
        if (attempts < _maxPollAttempts) {
          await Future.delayed(_pollInterval);
        }
      }
    }

    print(
        '⏰ [SubscriptionPolling] Polling timeout reached after ${_maxPollAttempts} attempts');
    onStatusUpdate('Subscription check completed');
    return false;
  }

  static void cancelPolling() {
    print('🛑 [SubscriptionPolling] Polling cancelled');
  }
}
