import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/enum/user_state.dart';
import 'package:x3vpn/core/helpers/device_subscription_helper.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/core/services/vpn_service.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/data/api/internal_api.dart' as api;
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';

class ProfileLogic extends GetxController {
  static const _freePlanId = '019893530db67a1d80f3d490156ae505';
  static const _maxRetryAttempts = 2;

  String? subscriptionError;
  String? deviceError;
  SubscriptionData? displayedSubscription;
  List<SubscriptionDevice> deviceData = [];
  List<SubscriptionData> allSubscriptions = [];
  UserState userState = UserState.guest;
  bool isUserStateResolved = false;
  String? userEmail;
  bool isLoading = false;

  Future<void>? _accountLoad;

  bool get isGuestUser => userState.isGuest;

  int _subscriptionRetryCount = 0;
  int _deviceRetryCount = 0;

  @override
  void onReady() {
    super.onReady();
    reloadAccount();
  }

  /// Loads account data. Keep this distinct from GetxController.refresh(),
  /// which GetX uses internally to notify GetBuilder listeners.
  Future<void> reloadAccount() {
    final activeLoad = _accountLoad;
    if (activeLoad != null) return activeLoad;

    final load = _refreshAccount();
    _accountLoad = load;
    return load.whenComplete(() {
      if (identical(_accountLoad, load)) _accountLoad = null;
    });
  }

  Future<void> _refreshAccount() async {
    isLoading = true;
    if (!isClosed) update();

    try {
      await _refreshUserState();
      if (isClosed) return;

      if (isGuestUser) {
        _clearAccountState();
        return;
      }

      subscriptionError = null;
      deviceError = null;
      _subscriptionRetryCount = 0;
      _deviceRetryCount = 0;
      await _loadAccountData();
    } finally {
      isLoading = false;
      if (!isClosed) update();
    }
  }

  Future<void> _refreshUserState() async {
    try {
      userState = await AuthService().getUserState();
      userEmail = isGuestUser ? null : await AuthService().getUserEmail();
    } catch (error) {
      debugPrint('Error checking user state: $error');
      userState = UserState.guest;
      userEmail = null;
    } finally {
      isUserStateResolved = true;
      update();
    }
  }

  void _clearAccountState() {
    subscriptionError = null;
    deviceError = null;
    displayedSubscription = null;
    deviceData = [];
    allSubscriptions = [];
  }

  Future<void> _loadAccountData() async {
    try {
      final token = await AuthService().getAccessToken();
      if (token == null) {
        subscriptionError = 'Authentication required';
        update();
        return;
      }

      await _loadSubscriptionData(token);
      if (displayedSubscription != null && deviceError == null) {
        await _loadDeviceData(token, displayedSubscription!.idSubscription);
      }
    } catch (error) {
      subscriptionError = 'General error: $error';
      update();
    }
  }

  Future<void> retrySubscriptionData() async {
    subscriptionError = null;
    _subscriptionRetryCount = 0;
    update();
    final token = await AuthService().getAccessToken();
    if (token == null) {
      subscriptionError = 'Authentication required';
      update();
      return;
    }
    await _loadSubscriptionData(token);
  }

  Future<void> retryDeviceData() async {
    final subscription = displayedSubscription;
    if (subscription == null) {
      deviceError = 'Subscription data required first';
      update();
      return;
    }
    deviceError = null;
    _deviceRetryCount = 0;
    update();
    final token = await AuthService().getAccessToken();
    if (token == null) {
      deviceError = 'Authentication required';
      update();
      return;
    }
    await _loadDeviceData(token, subscription.idSubscription);
  }

  Future<void> _loadSubscriptionData(String token) async {
    try {
      final response = await api.fetchSubscription(token: token);
      if (response.errorCode == 'ERROR_CODE_UNAUTHORIZED') {
        if (_subscriptionRetryCount++ < _maxRetryAttempts &&
            await refreshAuthentication()) {
          final newToken = await AuthService().getAccessToken();
          if (newToken != null) await _loadSubscriptionData(newToken);
        } else {
          subscriptionError = 'Authentication failed. Please login again.';
          update();
        }
        return;
      }
      if (response.errorCode != 'ERROR_CODE_SUCCESS') {
        subscriptionError =
            'Failed to load subscription data: ${response.errorCode}';
        update();
        return;
      }

      final subscriptions = response.subscription.isEmpty
          ? [_createDefaultFreeSubscription()]
          : response.subscription;
      allSubscriptions = subscriptions;
      displayedSubscription = await _selectDisplaySubscription(subscriptions);
      if (!isClosed) update();
    } catch (error) {
      subscriptionError = 'Error loading subscription: $error';
      update();
    }
  }

  Future<void> _loadDeviceData(String token, String subscriptionId) async {
    try {
      final response = await api.fetchSubscriptionDevice(
        token: token,
        idSubscription: subscriptionId,
      );
      if (response.errorCode == 'ERROR_CODE_UNAUTHORIZED') {
        if (_deviceRetryCount++ < _maxRetryAttempts &&
            await refreshAuthentication()) {
          final newToken = await AuthService().getAccessToken();
          if (newToken != null) {
            await _loadDeviceData(newToken, subscriptionId);
          }
        } else {
          deviceError =
              'Authentication failed for devices. Please login again.';
          update();
        }
        return;
      }
      if (response.errorCode != 'ERROR_CODE_SUCCESS') {
        deviceError = 'Failed to load device data: ${response.errorCode}';
        update();
        return;
      }
      deviceData = response.devices;
      if (!isClosed) update();
    } catch (error) {
      deviceError = 'Error loading devices: $error';
      update();
    }
  }

  Future<bool> refreshAuthentication() async {
    try {
      await api.refreshAuthToken();
      return true;
    } catch (_) {
      await api.fallbackToGuestSession();
      // The failed authenticated request must not be retried using a guest
      // token because its subscription/device IDs belong to the old session.
      return false;
    }
  }

  SubscriptionData _createDefaultFreeSubscription() => SubscriptionData(
        idSubscription: '0198972ebeb27a07b8562933bd7596ce',
        idPlan: _freePlanId,
        name: '',
        currentDevice: deviceData.length,
        totalDevice: deviceData.length,
        maxDevice: 1,
        expiredAt: '0',
        isOwner: true,
        maxMember: 0,
      );

  Future<SubscriptionMemberResponse> fetchSubscriptionMembers(
    String subscriptionId,
  ) async {
    final token = await AuthService().getAccessToken();
    if (token == null) throw StateError('Authentication required');
    return api.fetchSubscriptionMember(
      token: token,
      idSubscription: subscriptionId,
    );
  }

  Future<AddSubscriptionMemberResponse> addSubscriptionMember({
    required String subscriptionId,
    required String email,
  }) async {
    final token = await AuthService().getAccessToken();
    if (token == null) throw StateError('Authentication required');
    return api.addSubscriptionMember(
      token: token,
      idSubscription: subscriptionId,
      email: email.trim(),
    );
  }

  Future<ApiErrorResponse> removeSubscriptionMember({
    required String subscriptionId,
    required String userId,
  }) async {
    final token = await AuthService().getAccessToken();
    if (token == null) throw StateError('Authentication required');
    return api.removeSubscriptionMember(
      token: token,
      idSubscription: subscriptionId,
      idUser: userId,
    );
  }

  Future<ApiErrorResponse> leaveSharedSubscription(
    BuildContext context,
    String subscriptionId,
  ) async {
    final token = await AuthService().getAccessToken();
    if (token == null) throw StateError('Authentication required');
    final response = await api.removeSubscriptionMember(
      token: token,
      idSubscription: subscriptionId,
    );
    if (!response.isSuccess) return response;

    final wasSelected = displayedSubscription?.idSubscription == subscriptionId;
    if (wasSelected) {
      await DeviceService().clearCurrentDeviceId();
      await DeviceService().clearCurrentSubscriptionId();
      await DeviceService().clearCurrentIdPlan();
    }
    await _loadSubscriptionData(token);
    if (wasSelected && displayedSubscription != null && context.mounted) {
      await changeSubscription(context, displayedSubscription!.idSubscription);
    }
    return response;
  }

  Future<SubscriptionData> _selectDisplaySubscription(
    List<SubscriptionData> subscriptions,
  ) async {
    final currentId = await DeviceService().getCurrentSubscriptionId();
    if (currentId != null) {
      for (final subscription in subscriptions) {
        if (subscription.idSubscription == currentId) return subscription;
      }
    }
    return subscriptions.firstWhere(
      (subscription) => !subscription.isFreeplan,
      orElse: () => subscriptions.first,
    );
  }

  Future<bool> changeSubscription(
    BuildContext context,
    String subscriptionId,
  ) async {
    final token = await AuthService().getAccessToken();
    if (token == null) return false;

    final success =
        await DeviceSubscriptionHelper.setupUserSubscriptionAndDevice(
      accessToken: token,
      context: context,
      showErrorMessages: false,
      forceSubscriptionId: subscriptionId,
    );
    if (!success) return false;

    final refreshedToken = await AuthService().getAccessToken();
    if (refreshedToken == null) return false;
    await _loadSubscriptionData(refreshedToken);
    displayedSubscription = allSubscriptions.firstWhere(
      (subscription) => subscription.idSubscription == subscriptionId,
      orElse: () => displayedSubscription ?? allSubscriptions.first,
    );
    await _loadDeviceData(refreshedToken, subscriptionId);
    update();
    if (Get.isRegistered<VpnLogic>()) {
      await Get.find<VpnLogic>()
          .applySelectedSubscription(displayedSubscription!);
    }
    return true;
  }

  Future<bool> registerDevice(String subscriptionId) async {
    final token = await AuthService().getAccessToken();
    if (token == null) return false;
    final response = await api.addDevice(
      token: token,
      idSubscription: subscriptionId,
    );
    if (response['error']?['code'] != 'ERROR_CODE_SUCCESS') return false;

    await DeviceService().saveCurrentSubscriptionId(subscriptionId);
    await _loadDeviceData(token, subscriptionId);
    final currentDevice = deviceData.firstWhereOrNull(
          (device) => device.isCurrentDevice == true,
        ) ??
        (deviceData.isEmpty ? null : deviceData.last);
    if (currentDevice != null) {
      await DeviceService()
          .saveCurrentDeviceId(currentDevice.idSubscriptionDevice);
    }
    return true;
  }

  Future<void> removeDevice(SubscriptionDevice device) async {
    final token = await AuthService().getAccessToken();
    if (token == null) throw StateError('Authentication required');
    await api.removeDevice(
      token: token,
      idDevice: device.idSubscriptionDevice,
    );
    final subscriptionId = displayedSubscription?.idSubscription;
    if (subscriptionId != null) await _loadDeviceData(token, subscriptionId);
  }

  Future<bool> submitSupportTicket(
    BuildContext context, {
    required String code,
    required AppLocalizations localizations,
  }) async {
    final token = await AuthService().getAccessToken();
    if (token == null) return false;
    final response = await api.supportTicket(
      token: token,
      code: code,
      l10n: localizations,
    );
    if (!response.success || !context.mounted) return false;
    await DeviceSubscriptionHelper.setupUserSubscriptionAndDevice(
      accessToken: token,
      context: context,
      showErrorMessages: false,
    );
    await switchToPremiumSubscription(context, token);
    return true;
  }

  Future<void> switchToPremiumSubscription(
    BuildContext context,
    String accessToken,
  ) async {
    final response = await api.fetchSubscription(token: accessToken);
    if (response.subscription.isEmpty || !context.mounted) return;
    await DeviceSubscriptionHelper.setupUserSubscriptionAndDevice(
      accessToken: accessToken,
      context: context,
      forceSubscriptionId: response.subscription.last.idSubscription,
      showErrorMessages: false,
    );
    await reloadAccount();
  }

  Future<void> activatePremiumForCurrentUser(BuildContext context) async {
    final token = await AuthService().getAccessToken();
    if (token != null && context.mounted) {
      await switchToPremiumSubscription(context, token);
    }
  }

  Future<void> deleteAccount() async {
    await api.deleteAccount();
    await _clearSession();
  }

  Future<void> logout() => _clearSession();

  Future<void> _clearSession() async {
    final pendingLoad = _accountLoad;
    await AuthService().clearTokens();
    await AppSP.set(AppSPKey.isLoggedIn, false);
    await DeviceService().clearCurrentDeviceId();
    await DeviceService().clearCurrentSubscriptionId();
    await DeviceService().clearCurrentIdPlan();
    await VpnService().disconnect();

    // Let an already-started account request settle before clearing its result,
    // so it cannot restore stale premium data after logout.
    if (pendingLoad != null) {
      try {
        await pendingLoad;
      } catch (_) {
        // Session cleanup must still complete when the old request fails.
      }
    }

    final guestLoginSucceeded = await api.loginAsGuestAndSetup();
    if (!guestLoginSucceeded) {
      debugPrint('Guest login after logout failed; continuing as local guest.');
    }

    userState = UserState.guest;
    isUserStateResolved = true;
    userEmail = null;
    isLoading = false;
    _clearAccountState();
    if (!isClosed) update();

    if (Get.isRegistered<VpnLogic>()) {
      final vpnLogic = Get.find<VpnLogic>();
      vpnLogic.resetToGuestState();
      await vpnLogic.loadLocations();
    }
  }
}
