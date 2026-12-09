import 'package:flutter/material.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/data/api/internal_api.dart';

import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/home/home_view.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';

/// Helper class for managing device subscription operations
/// Used to handle subscription selection and device registration across the app
class DeviceSubscriptionHelper {
  static final DeviceSubscriptionHelper _instance =
      DeviceSubscriptionHelper._internal();
  factory DeviceSubscriptionHelper() => _instance;
  DeviceSubscriptionHelper._internal();

  /// Main entry point for setting up user subscription and device
  /// Returns true if successful, false otherwise
  static Future<bool> setupUserSubscriptionAndDevice({
    required String accessToken,
    required BuildContext context,
    bool showErrorMessages = true,
    String?
        forceSubscriptionId, // Force specific subscription ID (for manual switching)
  }) async {
    try {
      print(
          '🔄 [DeviceSubscriptionHelper] Starting subscription and device setup...');

      // Step 1: Select subscription
      final subscriptionResult = await _selectSubscriptionWithSetup(
        accessToken: accessToken,
        context: context,
        forceSubscriptionId: forceSubscriptionId,
      );

      if (subscriptionResult == null) {
        print('❌ [DeviceSubscriptionHelper] No subscription selected');
        if (showErrorMessages && context.mounted) {
          _showError(context, 'No subscription found or selected');
        }
        return false;
      }

      // Step 2: Setup device for selected subscription
      final deviceSetupSuccess = await setupDeviceForSubscription(
        accessToken: accessToken,
        subscriptionData: subscriptionResult,
        context: context,
        showErrorMessages: showErrorMessages,
      );

      if (deviceSetupSuccess) {
        print(
            '✅ [DeviceSubscriptionHelper] Subscription and device setup completed successfully');
        return true;
      } else {
        print('❌ [DeviceSubscriptionHelper] Device setup failed');
        return false;
      }
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Setup error: $e');
      if (showErrorMessages && context.mounted) {
        _showError(context, 'Setup failed: ${e.toString()}');
      }
      return false;
    }
  }

  /// OPTIMIZED version: Setup using existing subscription data to avoid redundant API calls
  /// Used by SubscriptionPollingService after purchase detection
  static Future<bool> setupUserSubscriptionAndDeviceOptimized({
    required String accessToken,
    required BuildContext context,
    required List<SubscriptionData> subscriptions,
    String? forceSubscriptionId,
    bool showErrorMessages = true,
  }) async {
    try {
      print(
          '🚀 [DeviceSubscriptionHelper] OPTIMIZED setup with existing data...');
      print(
          '🚀 [DeviceSubscriptionHelper] Available subscriptions: ${subscriptions.length}');
      print('🚀 [DeviceSubscriptionHelper] Force ID: $forceSubscriptionId');

      if (subscriptions.isEmpty) {
        print('❌ [DeviceSubscriptionHelper] No subscriptions provided');
        if (showErrorMessages && context.mounted) {
          _showError(context, 'No subscription found');
        }
        return false;
      }

      // Step 1: Select subscription (WITHOUT additional API call)
      final selectedSubscription = await _selectSubscriptionFromExistingData(
        subscriptions: subscriptions,
        context: context,
        forceSubscriptionId: forceSubscriptionId,
      );

      if (selectedSubscription == null) {
        print(
            '❌ [DeviceSubscriptionHelper] No subscription selected from existing data');
        if (showErrorMessages && context.mounted) {
          _showError(context, 'No subscription selected');
        }
        return false;
      }

      print(
          '✅ [DeviceSubscriptionHelper] Selected subscription: ${selectedSubscription.idSubscription}');

      // Step 2: Setup device for selected subscription
      final deviceSetupSuccess = await setupDeviceForSubscription(
        accessToken: accessToken,
        subscriptionData: selectedSubscription,
        context: context,
        showErrorMessages: showErrorMessages,
      );

      if (deviceSetupSuccess) {
        print(
            '✅ [DeviceSubscriptionHelper] OPTIMIZED setup completed successfully');
        return true;
      } else {
        print('❌ [DeviceSubscriptionHelper] Device setup failed');
        return false;
      }
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] OPTIMIZED setup error: $e');
      if (showErrorMessages && context.mounted) {
        _showError(context, 'Setup failed: ${e.toString()}');
      }
      return false;
    }
  }

  /// Select subscription from existing data WITHOUT additional API calls
  /// Used by optimized setup flow to avoid redundant fetches
  static Future<SubscriptionData?> _selectSubscriptionFromExistingData({
    required List<SubscriptionData> subscriptions,
    required BuildContext context,
    String? forceSubscriptionId,
  }) async {
    try {
      print(
          '📋 [DeviceSubscriptionHelper] OPTIMIZED: Using existing subscription data (${subscriptions.length} items)');

      // Select subscription (force mode or latest)
      SubscriptionData selectedSubscription;

      if (forceSubscriptionId != null) {
        // Manual subscription switch - use forced ID
        print(
            '🎯 [DeviceSubscriptionHelper] FORCE MODE: Looking for subscription: $forceSubscriptionId');

        try {
          selectedSubscription = subscriptions
              .firstWhere((sub) => sub.idSubscription == forceSubscriptionId);
          print(
              '🎯 [DeviceSubscriptionHelper] FORCE MODE: Found subscription: ${selectedSubscription.idSubscription}');
        } catch (e) {
          print(
              '⚠️ [DeviceSubscriptionHelper] FORCE MODE: Subscription not found, using latest');
          selectedSubscription = subscriptions.last;
        }
      } else {
        selectedSubscription = subscriptions.last;
        print(
            '✅ [DeviceSubscriptionHelper] Selected LATEST subscription: ${selectedSubscription.idSubscription} (index: ${subscriptions.length - 1})');
      }

      // Save BOTH subscription ID and plan ID
      print(
          '💾 [DeviceSubscriptionHelper] Saving subscription: ${selectedSubscription.idSubscription}');
      print(
          '💾 [DeviceSubscriptionHelper] Saving plan: ${selectedSubscription.idPlan}');
      await DeviceService()
          .saveCurrentSubscriptionId(selectedSubscription.idSubscription);
      await DeviceService().saveCurrentIdPlan(selectedSubscription.idPlan);

      return selectedSubscription;
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Selection error: $e');
      return null;
    }
  }

  /// Select subscription and save basic subscription data
  /// Returns selected SubscriptionData or null if failed/cancelled
  static Future<SubscriptionData?> _selectSubscriptionWithSetup({
    required String accessToken,
    required BuildContext context,
    String? forceSubscriptionId,
  }) async {
    try {
      print('📋 [DeviceSubscriptionHelper] Fetching user subscriptions...');

      // Fetch subscriptions
      final subscriptionResponse = await fetchSubscription(token: accessToken);
      final subscriptions = subscriptionResponse.subscription;

      print(
          '📋 [DeviceSubscriptionHelper] Found ${subscriptions.length} subscriptions');

      if (subscriptions.isEmpty) {
        print('⚠️ [DeviceSubscriptionHelper] No subscriptions found');
        return null;
      }

      // Use forced subscription ID if provided (manual switching), otherwise use stored/index logic
      final SubscriptionData selectedSubscription;
      if (forceSubscriptionId != null) {
        // Manual subscription switch - use forced ID
        print(
            '🎯 [DeviceSubscriptionHelper] FORCE MODE: Looking for subscription: $forceSubscriptionId');
        print('🎯 [DeviceSubscriptionHelper] Available subscriptions:');
        for (int i = 0; i < subscriptions.length; i++) {
          print('   [$i] ID: ${subscriptions[i].idSubscription}');
        }

        try {
          selectedSubscription = subscriptions
              .firstWhere((s) => s.idSubscription == forceSubscriptionId);
          print(
              '✅ [DeviceSubscriptionHelper] FOUND forced subscription: ${selectedSubscription.idSubscription}');

          // Always save when manually switching
          await DeviceService()
              .saveCurrentSubscriptionId(selectedSubscription.idSubscription);
          await DeviceService().saveCurrentIdPlan(selectedSubscription.idPlan);
          print(
              '💾 [DeviceSubscriptionHelper] Manual switch - Saved subscription: ${selectedSubscription.idSubscription}');
          print(
              '💾 [DeviceSubscriptionHelper] Manual switch - Saved plan ID: ${selectedSubscription.idPlan}');

          // Notify HomeScreen to refresh using saved subscription ID
          HomeScreen.notifySubscriptionChanged();
          print(
              '📢 [DeviceSubscriptionHelper] Manual switch notification sent to HomeScreen');
        } catch (e) {
          print(
              '❌ [DeviceSubscriptionHelper] Forced subscription not found: $forceSubscriptionId');
          print('❌ [DeviceSubscriptionHelper] Error details: $e');
          throw Exception(
              'Requested subscription not found: $forceSubscriptionId');
        }
      } else {
        // Normal login flow - use stored ID or fallback to selection
        selectedSubscription =
            await _getCurrentSubscriptionInfo(subscriptions, context);

        print(
            '✅ [DeviceSubscriptionHelper] Selected subscription: ${selectedSubscription.idSubscription}');

        // Persist the resolved selection even when storage is non-empty. After
        // logout, guest setup stores its own subscription ID; when the user
        // logs in again that stale ID is not part of the authenticated user's
        // subscriptions. In that case the chooser result must replace it so
        // Profile/VPN load the same subscription that received the device.
        await DeviceService()
            .saveCurrentSubscriptionId(selectedSubscription.idSubscription);
        await DeviceService().saveCurrentIdPlan(selectedSubscription.idPlan);
        HomeScreen.notifySubscriptionChanged();
        print(
            '💾 [DeviceSubscriptionHelper] Saved resolved subscription: ${selectedSubscription.idSubscription}');
      }

      return selectedSubscription;
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Subscription selection error: $e');
      rethrow;
    }
  }

  /// Setup device for the selected subscription
  /// Handles device registration, finding existing device, or adding new device
  static Future<bool> setupDeviceForSubscription({
    required String accessToken,
    required SubscriptionData subscriptionData,
    required BuildContext context,
    bool showErrorMessages = true,
  }) async {
    try {
      print(
          '🔧 [DeviceSubscriptionHelper] Setting up device for subscription: ${subscriptionData.idSubscription}');

      // Fetch current devices for subscription
      final deviceResponse = await fetchSubscriptionDevice(
        token: accessToken,
        idSubscription: subscriptionData.idSubscription,
      );

      print(
          '🔧 [DeviceSubscriptionHelper] Found ${deviceResponse.devices.length} devices in subscription');

      // Try to find current device
      SubscriptionDevice? currentDevice;
      try {
        currentDevice = deviceResponse.devices
            .firstWhere((device) => device.isCurrentDevice == true);
        print(
            '✅ [DeviceSubscriptionHelper] Found existing current device: ${currentDevice.idSubscriptionDevice}');
      } catch (e) {
        print(
            '⚠️ [DeviceSubscriptionHelper] No current device found, will add device');
      }

      // If no current device found, add this device
      if (currentDevice == null) {
        print('➕ [DeviceSubscriptionHelper] Adding device to subscription...');

        final addDeviceResult = await _addDeviceToSubscription(
          accessToken: accessToken,
          subscriptionId: subscriptionData.idSubscription,
          context: context,
          showErrorMessages: showErrorMessages,
        );

        if (!addDeviceResult) {
          return false;
        }

        // Fetch devices again to get the newly added device
        final updatedDeviceResponse = await fetchSubscriptionDevice(
          token: accessToken,
          idSubscription: subscriptionData.idSubscription,
        );

        currentDevice = updatedDeviceResponse.devices
            .firstWhere((device) => device.isCurrentDevice == true);

        print(
            '✅ [DeviceSubscriptionHelper] Device added successfully: ${currentDevice.idSubscriptionDevice}');
      }

      // Save device ID
      await DeviceService()
          .saveCurrentDeviceId(currentDevice.idSubscriptionDevice);
      print(
          '💾 [DeviceSubscriptionHelper] Saved device ID: ${currentDevice.idSubscriptionDevice}');

      // 🎯 Notify HomeScreen of device/subscription change - ensures UI refresh
      HomeScreen.notifySubscriptionChanged();
      print(
          '📢 [DeviceSubscriptionHelper] Device setup notification sent to HomeScreen');

      return true;
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Device setup error: $e');
      if (showErrorMessages && context.mounted) {
        _showError(context, 'Device setup failed: ${e.toString()}');
      }
      return false;
    }
  }

  /// Add device to subscription with proper error handling
  static Future<bool> _addDeviceToSubscription({
    required String accessToken,
    required String subscriptionId,
    required BuildContext context,
    bool showErrorMessages = true,
  }) async {
    try {
      print(
          '➕ [DeviceSubscriptionHelper] Adding device to subscription: $subscriptionId');

      final response = await addDevice(
        token: accessToken,
        idSubscription: subscriptionId,
      );

      // Handle response based on error code
      return await _handleDeviceRegistrationResponse(
        response: response,
        context: context,
        accessToken: accessToken,
        subscriptionId: subscriptionId,
        showErrorMessages: showErrorMessages,
      );
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Add device error: $e');
      if (showErrorMessages && context.mounted) {
        _showError(context, L10n.of(context).deviceRegistrationFailed);
      }
      return false;
    }
  }

  /// Handle device registration API response with proper error categorization
  static Future<bool> _handleDeviceRegistrationResponse({
    required Map<String, dynamic> response,
    required BuildContext context,
    required String accessToken,
    required String subscriptionId,
    bool showErrorMessages = true,
  }) async {
    final error = response['error'] as Map<String, dynamic>?;
    final errorCode = error?['code'] as String?;

    print(
        '📋 [DeviceSubscriptionHelper] Device registration response - Error code: $errorCode');

    // Success case
    if (errorCode == "ERROR_CODE_SUCCESS") {
      print('✅ [DeviceSubscriptionHelper] Device registration successful');
      return true;
    }

    // Handle specific error cases
    switch (errorCode) {
      case "ERROR_CODE_SUBSCRIPTION_REACHED_MAX_DEVICE":
        print('⚠️ [DeviceSubscriptionHelper] Max device limit reached');
        if (context.mounted) {
          await _showMaxDeviceDialog(
            context,
            accessToken: accessToken,
            subscriptionId: subscriptionId,
          );
        }
        break;

      case "ERROR_CODE_INVALID_TOKEN":
        print('🔒 [DeviceSubscriptionHelper] Invalid token');
        if (showErrorMessages && context.mounted) {
          _showError(context,
              '${L10n.of(context).sessionExpired}. ${L10n.of(context).pleaseLoginAgain}.');
        }
        break;

      case "ERROR_CODE_SUBSCRIPTION_NOT_EXIST":
        print('❌ [DeviceSubscriptionHelper] Subscription not exist');
        if (showErrorMessages && context.mounted) {
          _showError(context, 'Subscription not found');
        }
        break;

      default:
        final errorMessage = error?['message'] as String? ?? 'Unknown error';
        print(
            '❌ [DeviceSubscriptionHelper] Device registration failed: $errorCode - $errorMessage');
        if (showErrorMessages && context.mounted) {
          _showError(context,
              '${L10n.of(context).deviceRegistrationFailed}: $errorMessage');
        }
    }

    return false;
  }

  /// Determine subscription index based on business rules
  /// - 1 subscription -> index 0
  /// - 2 subscriptions -> index 1
  /// - 3+ subscriptions -> show picker dialog
  static Future<int> _determineSubscriptionIndex(
    List<SubscriptionData> subscriptions,
    BuildContext context,
  ) async {
    final count = subscriptions.length;
    print(
        '📋 [DeviceSubscriptionHelper] Determining subscription index for $count subscriptions');

    if (count <= 1) {
      print('✅ [DeviceSubscriptionHelper] Using index 0 (single subscription)');
      return 0;
    }

    if (count == 2) {
      print('✅ [DeviceSubscriptionHelper] Using index 1 (two subscriptions)');
      return 1;
    }

    // Show subscription chooser for 3+ subscriptions
    print('🎯 [DeviceSubscriptionHelper] Showing subscription chooser dialog');
    final selectedIndex =
        await _showSubscriptionChooserDialog(subscriptions, context);
    final finalIndex = selectedIndex ?? 0;
    print(
        '✅ [DeviceSubscriptionHelper] Selected subscription index: $finalIndex');

    return finalIndex;
  }

  static Future<SubscriptionData> _getCurrentSubscriptionInfo(
    List<SubscriptionData> subscriptions,
    BuildContext context,
  ) async {
    final currentSubscriptionId =
        await DeviceService().getCurrentSubscriptionId();

    if (currentSubscriptionId != null) {
      print(
          '🔍 [DeviceSubscriptionHelper] Found stored subscription ID: $currentSubscriptionId');
      try {
        // Try to find subscription by stored ID
        final storedSubscription = subscriptions
            .firstWhere((s) => s.idSubscription == currentSubscriptionId);
        print(
            '✅ [DeviceSubscriptionHelper] Using stored subscription: ${storedSubscription.idSubscription}');
        return storedSubscription;
      } catch (e) {
        print(
            '⚠️ [DeviceSubscriptionHelper] Stored subscription not found, falling back to index logic');
      }
    } else {
      print('ℹ️ [DeviceSubscriptionHelper] No stored subscription ID found');
    }

    // Fallback to index-based selection
    final selectedIndex =
        await _determineSubscriptionIndex(subscriptions, context);
    return subscriptions[selectedIndex];
  }

  /// Show subscription chooser dialog for multiple subscriptions
  static Future<int?> _showSubscriptionChooserDialog(
    List<SubscriptionData> subscriptions,
    BuildContext context,
  ) async {
    print('💬 [DeviceSubscriptionHelper] Showing subscription chooser dialog');

    final l10n = L10n.of(context);
    return CustomDialog.show<int>(
      context: context,
      barrierDismissible: true,
      icon: Icons.workspace_premium_outlined,
      title: l10n.selectSubscription,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: subscriptions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (itemContext, index) {
            final subscription = subscriptions[index];
            final itemL10n = L10n.of(itemContext);
            final colors = itemContext.appColors;
            final accent =
                subscription.isFreeplan ? colors.cyan : colors.primary;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.of(itemContext).pop(index),
                borderRadius: BorderRadius.circular(18),
                splashColor: accent.withValues(alpha: .10),
                child: Ink(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.cardLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.separator),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        subscription.isFreeplan
                            ? Icons.shield_outlined
                            : Icons.workspace_premium_outlined,
                        color: accent,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _subscriptionPlanName(subscription, itemL10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${subscription.currentDevice}/${subscription.maxDevice} ${itemL10n.usedSuffix} • ${itemL10n.expiredAt}: ${_formatSubscriptionExpiry(subscription, itemL10n)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      secondaryText: l10n.cancel,
    );
  }

  static String _subscriptionPlanName(
    SubscriptionData subscription,
    AppLocalizations l10n,
  ) {
    if (subscription.name.isNotEmpty) return subscription.name;
    return subscription.isFreeplan ? l10n.freePlan : l10n.premiumLabel;
  }

  static String _formatSubscriptionExpiry(
    SubscriptionData subscription,
    AppLocalizations l10n,
  ) {
    if (subscription.isFreeplan) return l10n.neverExpires;
    final timestamp = int.tryParse(subscription.expiredAt);
    if (timestamp == null || timestamp <= 0) return l10n.unknown;
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  /// Show error message to user
  static void _showError(BuildContext context, String message) {
    if (!context.mounted) return;

    CustomSnackBar.error(context, message);
  }

  /// Show a focused, scannable dialog guiding the user to free a device slot
  static Future<void> _showMaxDeviceDialog(
    BuildContext context, {
    required String accessToken,
    required String subscriptionId,
  }) async {
    if (!context.mounted) return;

    final confirmed = await CustomDialog.show<bool>(
      context: context,
      barrierDismissible: true,
      useRootNavigator: true,
      icon: Icons.devices_other_rounded,
      type: CustomDialogType.warning,
      title: L10n.of(context).maxDeviceReached,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(L10n.of(context).deviceLimitDialogMessage),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _Bullet(text: L10n.of(context).deviceLimitBullet1),
          _Bullet(text: L10n.of(context).deviceLimitBullet2),
          const SizedBox(height: 10),
          Text(L10n.of(context).deviceLimitNote),
        ],
      ),
      secondaryText: L10n.of(context).deviceLimitLater,
      primaryText: L10n.of(context).deviceLimitUseThisDevice,
      primaryResult: true,
    );

    if (confirmed != true || !context.mounted) return;
    try {
      final deviceResponse = await fetchSubscriptionDevice(
        token: accessToken,
        idSubscription: subscriptionId,
      );
      SubscriptionDevice? deviceToRemove;
      for (final device in deviceResponse.devices) {
        if (device.isCurrentDevice == false) {
          deviceToRemove = device;
          break;
        }
      }
      if (deviceToRemove == null && deviceResponse.devices.isNotEmpty) {
        deviceToRemove = deviceResponse.devices.first;
      }
      if (deviceToRemove == null) throw StateError('No device available');

      await removeDevice(
        token: accessToken,
        idDevice: deviceToRemove.idSubscriptionDevice,
      );
      final addRes = await addDevice(
        token: accessToken,
        idSubscription: subscriptionId,
      );
      final addCode =
          (addRes['error'] as Map<String, dynamic>?)?['code'] as String?;
      if (addCode != 'ERROR_CODE_SUCCESS')
        throw StateError('Add device failed');

      await DeviceService().saveCurrentSubscriptionId(subscriptionId);
      final updated = await fetchSubscriptionDevice(
        token: accessToken,
        idSubscription: subscriptionId,
      );
      SubscriptionDevice? currentDevice;
      for (final device in updated.devices) {
        if (device.isCurrentDevice == true) {
          currentDevice = device;
          break;
        }
      }
      if (currentDevice != null) {
        await DeviceService()
            .saveCurrentDeviceId(currentDevice.idSubscriptionDevice);
      }
      HomeScreen.notifySubscriptionChanged();
      if (context.mounted) {
        CustomSnackBar.success(context, L10n.of(context).deviceSwitchSuccess);
      }
    } catch (_) {
      if (context.mounted) {
        CustomSnackBar.error(context, L10n.of(context).deviceSwitchFailed);
      }
    }
  }

  /// Utility method to refresh device data for current subscription
  /// Useful when device list changes and needs to be updated
  static Future<bool> refreshCurrentDeviceData({
    required String accessToken,
    bool showErrorMessages = true,
    BuildContext? context,
  }) async {
    try {
      print('🔄 [DeviceSubscriptionHelper] Refreshing current device data...');

      final deviceService = DeviceService();
      final currentSubscriptionId =
          await deviceService.getCurrentSubscriptionId();

      if (currentSubscriptionId == null) {
        print('❌ [DeviceSubscriptionHelper] No current subscription ID found');
        return false;
      }

      final deviceResponse = await fetchSubscriptionDevice(
        token: accessToken,
        idSubscription: currentSubscriptionId,
      );

      // Find current device and update saved device ID
      SubscriptionDevice? currentDevice;
      try {
        currentDevice = deviceResponse.devices.firstWhere(
          (device) => device.isCurrentDevice == true,
        );
      } catch (e) {
        // No current device found
        currentDevice = null;
      }

      if (currentDevice != null &&
          currentDevice.idSubscriptionDevice.isNotEmpty) {
        await deviceService
            .saveCurrentDeviceId(currentDevice.idSubscriptionDevice);
        print(
            '✅ [DeviceSubscriptionHelper] Device data refreshed successfully');
        return true;
      } else {
        print(
            '⚠️ [DeviceSubscriptionHelper] No current device found during refresh');
        return false;
      }
    } catch (e) {
      print('💥 [DeviceSubscriptionHelper] Refresh error: $e');
      if (showErrorMessages && context != null && context.mounted) {
        _showError(context, 'Failed to refresh device data: ${e.toString()}');
      }
      return false;
    }
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
