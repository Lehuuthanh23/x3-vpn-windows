import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/data/controllers/ip_check_controller.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/core/services/vpn_service.dart';
import 'package:x3vpn/core/services/vpn_disconnect_scheduler.dart';
import 'package:x3vpn/pages/vpn/models/vpn_location.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/init.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';

enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting;

  bool get isConnected => this == VpnConnectionStatus.connected;
  bool get isDisconnected => this == VpnConnectionStatus.disconnected;
  bool get isConnecting => this == VpnConnectionStatus.connecting;
}

class VpnLogic extends GetxController with WidgetsBindingObserver {
  static const _freePlanId = '019893530db67a1d80f3d490156ae505';

  /// Current backend-provided free VPN allowance. `null` means unlimited.
  Duration? vpnSessionLimitForTesting;

  final VpnService _vpnService = VpnService();
  final IpCheckController _ipCheckController = IpCheckController();
  final RxInt revision = 0.obs;
  Timer? _uptimeTimer; // Timer for tracking connection uptime
  Timer? _disconnectTimer;
  StreamSubscription<bool>? _vpnConnectionSubscription;
  VpnConnectionStatus status = VpnConnectionStatus.disconnected;
  List<VpnLocation> locations = const [];
  VpnLocation selectedLocation = VpnLocation.initial();
  String? toastMessage;
  bool showLocationPicker = false;
  Duration uptime = Duration.zero;
  bool isChangingServer = false;
  String? publicIp;
  bool showPublicIp = false;
  bool isFreePlan = true;
  bool isGuestUser = false;
  bool isGuestBannerHidden = true;
  bool isSubscriptionLoading = true;
  bool _hasResolvedSubscription = false;
  Future<bool>? _subscriptionRefresh;
  int _subscriptionRefreshEpoch = 0;
  int _nativeConnectionEventEpoch = 0;
  int _sessionEpoch = 0;
  String? _wireGuardCountryName;
  bool _acceptNativeConnection = true;
  bool _hasFreshFreeVpnState = false;
  bool _freeVpnSessionStarted = false;
  int _freeVpnEpoch = 0;
  Future<void>? _stopFreeVpnInFlight;
  AppConfigResponse? appConfig;
  int remainingFree = 0;
  bool isFreeVpnOn = false;

  void _notify() {
    revision.value++;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _vpnConnectionSubscription = _vpnService.connectionChanges.listen(
      _handleNativeConnectionChange,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('VPN stage stream error: $error');
      },
    );
    loadLocations();
    unawaited(_restoreConnectionState());
    loadGuestBannerState();
    unawaited(_loadAppConfig());
  }

  Future<void> _loadAppConfig() async {
    try {
      appConfig = await startupAppConfig ?? await fetchAppConfig();
      final config = appConfig;
      if (config == null || config.freeSecondsPerDay < 0) return;
      await _showFreeVpnIntroIfNeeded(config.freeSecondsPerDay);
    } catch (error) {
      debugPrint('Failed to load free VPN config: $error');
    }
  }

  Future<void> _showFreeVpnIntroIfNeeded(int freeSecondsPerDay) async {
    final hasShown = AppSP.get<bool>(AppSPKey.hasShownFreeVpnIntro) ?? false;
    if (hasShown || isClosed) return;

    await WidgetsBinding.instance.endOfFrame;
    if (isClosed) return;
    final context = Get.context ?? Get.key.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await CustomDialog.show<void>(
      context: context,
      barrierDismissible: false,
      icon: Icons.timer_outlined,
      title: l10n.freeVpnIntroTitle,
      message: l10n.freeVpnIntroMessage(
        _formatFreeAllowance(context, freeSecondsPerDay),
      ),
      primaryText: l10n.gotIt,
    );
    await AppSP.set(AppSPKey.hasShownFreeVpnIntro, true);
  }

  String _formatFreeAllowance(BuildContext context, int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final languageCode = Localizations.localeOf(context).languageCode;
    final parts = <String>[];
    if (hours > 0) {
      parts.add(switch (languageCode) {
        'vi' => '$hours giờ',
        'zh' => '$hours 小时',
        'th' => '$hours ชั่วโมง',
        'ar' => '$hours ساعة',
        _ => '$hours ${hours == 1 ? 'hour' : 'hours'}',
      });
    }
    if (minutes > 0 || parts.isEmpty) {
      parts.add(switch (languageCode) {
        'vi' => '$minutes phút',
        'zh' => '$minutes 分钟',
        'th' => '$minutes นาที',
        'ar' => '$minutes دقيقة',
        _ => '$minutes ${minutes == 1 ? 'minute' : 'minutes'}',
      });
    }
    return parts.join(' ');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(syncNativeConnectionState());
    }
  }

  /// Reconciles the UI with NetworkExtension after returning from Settings or
  /// Control Center, where the user can stop the tunnel outside this app.
  Future<void> syncNativeConnectionState() async {
    try {
      await _vpnService.refreshConnectionStage();
      await _handleNativeConnectionChange(await _vpnService.isConnected());
    } catch (error) {
      debugPrint('Failed to synchronize native VPN state: $error');
    }
  }

  Future<void> _handleNativeConnectionChange(bool isConnected) async {
    final eventEpoch = ++_nativeConnectionEventEpoch;
    if (isConnected) {
      if (!_acceptNativeConnection) return;
      if (status.isDisconnected) {
        await _setConnectionStatus(VpnConnectionStatus.connected);
      }
      return;
    }

    // Ignore intermediate events belonging to an app-initiated operation.
    if (!status.isConnected) return;

    // NetworkExtension may deliver a queued disconnected event immediately
    // after a successful connection. Verify the current native stage before
    // allowing that stale event to overwrite the connected UI.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (eventEpoch != _nativeConnectionEventEpoch ||
        !status.isConnected ||
        await _vpnService.isConnected()) {
      return;
    }

    await _clearConnectionState();
    await _cancelScheduledDisconnect();
    _stopUptimeTimer();
    await _stopFreeVpnTracking();
    status = VpnConnectionStatus.disconnected;
    uptime = Duration.zero;
    publicIp = null;
    showPublicIp = false;
    _notify();
  }

  Future<void> changeLocation(VpnLocation location) async {
    selectedLocation = location;
    _notify();
    await _saveSelectedLocation(location);
  }

  Future<void> _syncLocationFromWireGuardConfig(
    WireGuardConfigResponse config,
  ) async {
    final countryName = config.countryName.trim();
    if (countryName.isEmpty) return;
    _wireGuardCountryName = countryName;

    final normalizedName = countryName.toLowerCase();
    VpnLocation? matchedLocation;
    for (final location in locations) {
      if (!location.isFastestServer &&
          location.name.trim().toLowerCase() == normalizedName) {
        matchedLocation = location;
        break;
      }
    }

    if (matchedLocation == null) {
      debugPrint(
        'Could not map WireGuard country "$countryName" to an available location.',
      );
      return;
    }

    if (selectedLocation != matchedLocation) {
      await changeLocation(matchedLocation);
    }
  }

  void clearToastMessage() {
    toastMessage = null;
    _notify();
  }

  void _setToast(String Function(AppLocalizations l10n) message) {
    final context = Get.context ?? Get.key.currentContext;
    if (context == null) return;
    toastMessage = message(AppLocalizations.of(context));
  }

  void _showFreeQuotaExceededDialog() {
    final context = Get.context ?? Get.key.currentContext;
    if (context == null) return;
    final l10n = AppLocalizations.of(context);
    CustomDialog.show<void>(
      context: context,
      title: l10n.freeVpnQuotaExceededTitle,
      message: l10n.freeVpnQuotaExceededMessage,
      icon: Icons.timer_off_outlined,
      type: CustomDialogType.warning,
      primaryText: l10n.gotIt,
    );
  }

  Future<VpnLocation> changeServerLocation(VpnLocation location) async {
    if (status != VpnConnectionStatus.disconnected) {
      throw StateError('Disconnect the VPN before changing server.');
    }
    final token = await AuthService().getAccessToken();
    final subscriptionId = await DeviceService().getCurrentSubscriptionId();
    if (token == null || subscriptionId == null) {
      throw StateError(
        'Sign in and select a subscription before changing server.',
      );
    }
    final response = await changeServer(
      token: token,
      idCountry: location.serverId,
      idSubscription: subscriptionId,
    );
    if (!response.success) {
      throw StateError(response.message ?? 'Could not change VPN server.');
    }
    await changeLocation(location);
    return location;
  }

  Future<VpnLocation> changeRandomServer() async {
    final token = await AuthService().getAccessToken();
    final subscriptionId = await DeviceService().getCurrentSubscriptionId();
    if (token == null || subscriptionId == null) {
      throw StateError('Authentication or subscription is unavailable.');
    }
    final countriesResponse = await fetchAvailableCountry(
      token: token,
      idSubscription: subscriptionId,
    );
    if (countriesResponse.countries.isEmpty) {
      throw StateError('No VPN country is available.');
    }
    final response = await changeServer(
      token: token,
      idCountry: countriesResponse.countries.first.idCountry,
      idSubscription: subscriptionId,
    );
    if (!response.success || response.data is! Map<String, dynamic>) {
      throw StateError(response.message ?? 'Could not change VPN server.');
    }
    final data = response.data!;
    final countryId = data['idCountry'].toString();
    final countryName = data['countryName']?.toString() ?? 'Unknown';
    final country = countriesResponse.countries.firstWhere(
      (item) => item.idCountry == countryId,
      orElse: () => Country(
        idCountry: countryId,
        name: countryName,
        flag: '🌐',
        iso2: '',
        totalServer: 1,
      ),
    );
    final location = VpnLocation.fromCountry(country);
    await changeLocation(location);
    return location;
  }

  Future<bool> refreshSubscription(BuildContext context) async {
    final pendingRefresh = _subscriptionRefresh;
    if (pendingRefresh != null) return pendingRefresh;

    final refreshEpoch = ++_subscriptionRefreshEpoch;
    isSubscriptionLoading = true;
    _notify();
    update();
    final refresh = _refreshSubscription(context, refreshEpoch);
    _subscriptionRefresh = refresh;
    try {
      return await refresh;
    } finally {
      if (refreshEpoch == _subscriptionRefreshEpoch &&
          identical(_subscriptionRefresh, refresh)) {
        _subscriptionRefresh = null;
        _hasResolvedSubscription = true;
        isSubscriptionLoading = false;
        _notify();
        update();
      }
    }
  }

  /// Loads subscription state on the first VPN view only.
  ///
  /// [VpnLogic] outlives Home tabs, while [VpnScreen] is recreated whenever
  /// the user returns from another tab. Reusing the resolved state prevents a
  /// tab switch from replacing the VPN UI with the full-page shimmer again.
  Future<bool> ensureSubscriptionLoaded(BuildContext context) {
    if (_hasResolvedSubscription) return Future.value(isFreePlan);
    return refreshSubscription(context);
  }

  Future<bool> _refreshSubscription(
    BuildContext context,
    int refreshEpoch,
  ) async {
    try {
      final token = await AuthService().getAccessToken();
      if (!_isCurrentSubscriptionRefresh(refreshEpoch)) return isFreePlan;
      if (token == null) return _refreshPlanType(refreshEpoch);

      final response = await fetchSubscription(token: token);
      if (!_isCurrentSubscriptionRefresh(refreshEpoch)) return isFreePlan;

      // A guest request may finish after login has replaced its token. Never
      // allow that stale response to overwrite the authenticated plan state.
      final latestToken = await AuthService().getAccessToken();
      if (!_isCurrentSubscriptionRefresh(refreshEpoch) ||
          latestToken != token) {
        return isFreePlan;
      }

      final subscriptions = response.subscription;
      if (subscriptions.isEmpty) return _refreshPlanType(refreshEpoch);

      final storedId = await DeviceService().getCurrentSubscriptionId();
      SubscriptionData? storedSubscription;
      SubscriptionData? activePremium;
      for (final subscription in subscriptions) {
        if (subscription.idSubscription == storedId) {
          storedSubscription = subscription;
        }
        if (activePremium == null && subscription.isActivePremium) {
          activePremium = subscription;
        }
      }

      // Keep the plan the user already selected, including a free plan while
      // the account still owns an active premium plan. Only choose a fallback
      // when nothing valid is stored.
      final SubscriptionData selected;
      if (storedSubscription != null) {
        selected = storedSubscription;
      } else {
        selected = activePremium ??
            subscriptions.firstWhere(
              (subscription) => subscription.isFreeplan,
              orElse: () => subscriptions.first,
            );
      }
      if (!_isCurrentSubscriptionRefresh(refreshEpoch)) return isFreePlan;
      await DeviceService().saveCurrentSubscriptionId(selected.idSubscription);
      await DeviceService().saveCurrentIdPlan(selected.idPlan);
      if (!_isCurrentSubscriptionRefresh(refreshEpoch)) return isFreePlan;
      isFreePlan = selected.isFreeplan;
      _notify();
      update();
      return isFreePlan;
    } catch (error) {
      debugPrint('Error refreshing subscription state: $error');
      return _refreshPlanType(refreshEpoch);
    }
  }

  bool _isCurrentSubscriptionRefresh(int refreshEpoch) =>
      refreshEpoch == _subscriptionRefreshEpoch;

  /// Applies a plan the user just chose, even when the VPN screen is not open.
  Future<void> applySelectedSubscription(SubscriptionData subscription) async {
    _subscriptionRefreshEpoch++;
    _subscriptionRefresh = null;
    _hasResolvedSubscription = true;
    isSubscriptionLoading = false;
    isFreePlan = subscription.isFreeplan;
    _notify();
    update();
    await loadLocations();
  }

  Future<bool> _refreshPlanType(int refreshEpoch) async {
    final planId = await DeviceService().getCurrentIdPlan();
    if (!_isCurrentSubscriptionRefresh(refreshEpoch)) return isFreePlan;
    // When no plan has been cached yet, default to the restricted/free UI.
    // Premium must only be shown when it is confirmed by the API or local data.
    isFreePlan = planId == null || planId == _freePlanId;
    _notify();
    update();
    return isFreePlan;
  }

  Future<bool> validateVpnConnection() async {
    try {
      final response = await ApiService.instance.get(
        'https://myip.x3vpn.com/',
        name: 'ValidateVpnIp',
        timeout: const Duration(seconds: 5),
        freshConnection: true,
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadGuestBannerState() async {
    try {
      final userState = await AuthService().getUserState();
      isGuestUser = userState.name == 'guest';
      final snoozedUntil =
          AppSP.get<int>(AppSPKey.guestBannerSnoozedUntil) ?? 0;
      isGuestBannerHidden =
          !isGuestUser || DateTime.now().millisecondsSinceEpoch < snoozedUntil;
      update();
    } catch (error) {
      debugPrint('Error loading guest banner state: $error');
    }
  }

  Future<void> snoozeGuestBanner() async {
    final snoozedUntil =
        DateTime.now().add(const Duration(hours: 48)).millisecondsSinceEpoch;
    await AppSP.set(AppSPKey.guestBannerSnoozedUntil, snoozedUntil);
    isGuestBannerHidden = true;
    update();
  }

  /// Immediately reflects a logged-out session in the retained Home screen.
  void resetToGuestState() {
    _sessionEpoch++;
    _invalidateSubscriptionRefresh();
    _stopUptimeTimer();
    status = VpnConnectionStatus.disconnected;
    uptime = Duration.zero;
    publicIp = null;
    showPublicIp = false;
    isChangingServer = false;
    showLocationPicker = false;
    toastMessage = null;
    locations = const [];
    _wireGuardCountryName = null;
    isFreePlan = true;
    isGuestUser = true;
    isGuestBannerHidden = false;
    _notify();
    update();
  }

  /// Ends the free session while the current route still works, then stops
  /// the tunnel. Login must call this before swapping tokens.
  Future<bool> disconnectBeforeLogin() async {
    final nativeConnected = await _vpnService.isConnected();
    final tunnelActive = nativeConnected || !status.isDisconnected;
    if (!tunnelActive && !_freeVpnSessionStarted) return true;

    _acceptNativeConnection = false;
    if (_freeVpnSessionStarted || (isFreePlan && tunnelActive)) {
      await _stopFreeVpnTracking();
      if (_freeVpnSessionStarted) return false;
    }

    if (tunnelActive) {
      if (status.isConnected || status.isConnecting) {
        status = VpnConnectionStatus.disconnecting;
        _notify();
      }
      try {
        final stopped = await _vpnService.disconnect();
        if (!stopped && await _vpnService.isConnected()) return false;
      } catch (error) {
        debugPrint('Failed to disconnect VPN before login: $error');
        return false;
      }
    }

    await _clearConnectionState();
    await _cancelScheduledDisconnect();
    _stopUptimeTimer();
    status = VpnConnectionStatus.disconnected;
    uptime = Duration.zero;
    publicIp = null;
    showPublicIp = false;
    _notify();
    update();
    return true;
  }

  Future<bool> hasActiveTunnel() async {
    if (!status.isDisconnected || _freeVpnSessionStarted) return true;
    return _vpnService.isConnected();
  }

  /// Drops the tunnel and persisted session from the previous account, then
  /// loads locations for the account that just signed in.
  Future<void> prepareForAuthenticatedSession() async {
    final sessionEpoch = ++_sessionEpoch;
    _invalidateSubscriptionRefresh();
    _acceptNativeConnection = false;
    _stopUptimeTimer();

    final disconnected = await disconnectBeforeLogin();
    if (!disconnected) {
      debugPrint('Failed to disconnect VPN before login');
    }
    if (sessionEpoch != _sessionEpoch) return;

    await _clearConnectionState();
    await _cancelScheduledDisconnect();
    await _clearSavedLocation();

    status = VpnConnectionStatus.disconnected;
    uptime = Duration.zero;
    publicIp = null;
    showPublicIp = false;
    isChangingServer = false;
    showLocationPicker = false;
    toastMessage = null;
    locations = const [];
    selectedLocation = VpnLocation.initial();
    _wireGuardCountryName = null;
    isGuestUser = false;
    isGuestBannerHidden = true;
    _notify();
    update();

    unawaited(_refreshAuthenticatedHomeState(sessionEpoch));
  }

  Future<void> _refreshAuthenticatedHomeState(int sessionEpoch) async {
    try {
      await _refreshPlanType(_subscriptionRefreshEpoch);
      if (sessionEpoch != _sessionEpoch) return;
      await loadLocations(expectedSessionEpoch: sessionEpoch);
    } catch (error) {
      debugPrint('Failed to refresh Home after authentication: $error');
    }
  }

  void _invalidateSubscriptionRefresh() {
    _subscriptionRefreshEpoch++;
    _subscriptionRefresh = null;
    _hasResolvedSubscription = false;
    isSubscriptionLoading = false;
  }

  // Constants for SharedPreferences keys
  // Load saved location from SharedPreferences
  Future<VpnLocation?> _loadSavedLocation() async {
    try {
      final savedName = AppSP.get<String>(AppSPKey.selectedLocationName);
      final savedFlag = AppSP.get<String>(AppSPKey.selectedLocationFlag);
      final savedServerId =
          AppSP.get<String>(AppSPKey.selectedLocationServerId);

      if (savedName != null && savedFlag != null && savedServerId != null) {
        return VpnLocation.fromCountry(
          Country(
            idCountry: savedServerId,
            name: savedName,
            flag: savedFlag,
            iso2: '', // Not saved in preferences, will be empty
          ),
        );
      }
    } catch (e) {
      // If loading fails, return null
      print('Failed to load saved location: $e');
    }
    return null;
  }

  // Save selected location to SharedPreferences
  Future<void> _clearSavedLocation() async {
    try {
      await AppSP.remove(AppSPKey.selectedLocationName);
      await AppSP.remove(AppSPKey.selectedLocationFlag);
      await AppSP.remove(AppSPKey.selectedLocationServerId);
    } catch (error) {
      debugPrint('Failed to clear saved location: $error');
    }
  }

  Future<void> _saveSelectedLocation(VpnLocation location) async {
    try {
      await AppSP.set(AppSPKey.selectedLocationName, location.name);
      await AppSP.set(AppSPKey.selectedLocationFlag, location.flag);
      await AppSP.set(AppSPKey.selectedLocationServerId, location.serverId);
    } catch (e) {
      print('Failed to save selected location: $e');
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    final vpnConnectionSubscription = _vpnConnectionSubscription;
    if (vpnConnectionSubscription != null) {
      unawaited(vpnConnectionSubscription.cancel());
    }
    _stopUptimeTimer();
    _disconnectTimer?.cancel();
    super.onClose();
  }

  Future<void> _saveConnectionStartTime() async {
    try {
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      await AppSP.set(AppSPKey.connectionStartTime, currentTime);
      await AppSP.set(AppSPKey.isConnectedState, true);
      print('🎯 [HomeLogic] Saved connection start time: $currentTime');
    } catch (e) {
      print('❌ [HomeLogic] Failed to save connection start time: $e');
    }
  }

  /// Clear saved connection state when VPN disconnects
  Future<void> _clearConnectionState() async {
    try {
      await AppSP.remove(AppSPKey.connectionStartTime);
      await AppSP.remove(AppSPKey.isConnectedState);
      print('🎯 [HomeLogic] Cleared connection state');
    } catch (e) {
      print('❌ [HomeLogic] Failed to clear connection state: $e');
    }
  }

  /// Restore the connection state once on startup.
  ///
  /// The native WireGuard stage is the source of truth. Persisted values are
  /// only used to restore the uptime after the native tunnel is confirmed.
  Future<void> _restoreConnectionState() async {
    try {
      final isActuallyConnected = await _vpnService.isConnected();
      if (!isActuallyConnected) {
        await _clearConnectionState();
        await _cancelScheduledDisconnect();
        _stopUptimeTimer();
        status = VpnConnectionStatus.disconnected;
        uptime = Duration.zero;
        _notify();
        return;
      }

      if (isFreePlan) {
        try {
          await _refreshFreeVpnStateForConnectedTunnel();
        } catch (error) {
          // Keep the confirmed native tunnel and its persisted deadline when Me
          // is temporarily unavailable during startup.
          debugPrint('Failed to refresh restored free VPN state: $error');
          isFreeVpnOn = true;
        }
        if (!isFreeVpnOn) {
          await _vpnService.disconnect();
          await _clearConnectionState();
          await _cancelScheduledDisconnect();
          status = VpnConnectionStatus.disconnected;
          uptime = Duration.zero;
          _notify();
          return;
        }
      }

      final startTimeMs = AppSP.get<int>(AppSPKey.connectionStartTime);
      if (startTimeMs != null) {
        final startTime = DateTime.fromMillisecondsSinceEpoch(startTimeMs);
        final restored =
            !isFreePlan || await _restoreDisconnectSchedule(startTime);
        if (!restored) return;
        final currentTime = DateTime.now();
        final savedUptime = currentTime.difference(startTime);

        // Validate uptime is reasonable (not negative, not older than 7 days)
        if (savedUptime.inSeconds >= 0 && savedUptime.inDays < 7) {
          print(
              '🎯 [HomeLogic] Restored connection state - Uptime: $savedUptime');
          await AppSP.set(AppSPKey.isConnectedState, true);
          uptime = savedUptime;
          _startUptimeTimerFromSavedTime(startTime);
          status = VpnConnectionStatus.connected;
          await _refreshConnectedPublicIp();
          _notify();
          return;
        }
      }

      // The native tunnel is connected but no valid uptime was persisted.
      await _saveConnectionStartTime();
      if (isFreePlan) {
        await _applyRemainingFreeLimit(remainingFree);
      }
      _startUptimeTimer();
      status = VpnConnectionStatus.connected;
      uptime = Duration.zero;
      await _refreshConnectedPublicIp();
      _notify();
    } catch (e) {
      await _clearConnectionState();
      _stopUptimeTimer();
      status = VpnConnectionStatus.disconnected;
      uptime = Duration.zero;
      _notify();
      print('❌ [HomeLogic] Error restoring connection state: $e');
    }
  }

  /// Reloads the public/virtual IP after the app is restarted while the native
  /// tunnel is still connected. The request is forced onto a fresh transport
  /// so it follows the current VPN route instead of a pre-VPN socket.
  Future<void> _refreshConnectedPublicIp() async {
    try {
      final ip = await _ipCheckController.fetchPublicIp();
      if (ip.isNotEmpty) {
        publicIp = ip;
        showPublicIp = true;
      }
    } catch (error) {
      debugPrint('Failed to refresh connected VPN IP: $error');
    }
  }

  // Start the uptime timer from saved connection time
  void _startUptimeTimerFromSavedTime(DateTime connectionStartTime) {
    _stopUptimeTimer(); // Cancel any existing timer

    _uptimeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentTime = DateTime.now();
      final uptime = currentTime.difference(connectionStartTime);

      // Validate uptime is reasonable
      if (uptime.inSeconds >= 0 && uptime.inDays < 365) {
        this.uptime = uptime;
        _notify();
      } else {
        // Stop timer if uptime becomes invalid
        _stopUptimeTimer();
      }
    });
  }

  // Start the uptime timer (for new connections)
  void _startUptimeTimer() {
    _stopUptimeTimer(); // Cancel any existing timer

    final connectionStartTime = DateTime.now();
    _startUptimeTimerFromSavedTime(connectionStartTime);
  }

  // Stop the uptime timer
  void _stopUptimeTimer() {
    _uptimeTimer?.cancel();
    _uptimeTimer = null;
  }

  Future<bool> _restoreDisconnectSchedule(DateTime connectionStartTime) async {
    final savedDeadlineMs = AppSP.get<int>(AppSPKey.vpnDisconnectDeadline);
    if (savedDeadlineMs == -1 || remainingFree == -1) {
      await _setUnlimitedSession();
      return true;
    }
    final deadline = remainingFree > 0
        ? DateTime.now().add(Duration(seconds: remainingFree))
        : _hasFreshFreeVpnState
            ? DateTime.now()
            : savedDeadlineMs == null
                ? connectionStartTime
                : DateTime.fromMillisecondsSinceEpoch(savedDeadlineMs);

    if (!deadline.isAfter(DateTime.now())) {
      await _disconnectExpiredSession();
      return false;
    }

    await _scheduleDisconnect(deadline);
    return true;
  }

  Future<void> _scheduleDisconnect(DateTime deadline) async {
    _disconnectTimer?.cancel();
    await AppSP.set(
      AppSPKey.vpnDisconnectDeadline,
      deadline.millisecondsSinceEpoch,
    );

    try {
      await VpnDisconnectScheduler.schedule(deadline);
    } catch (error) {
      debugPrint('Failed to schedule native VPN disconnect: $error');
    }

    final delay = deadline.difference(DateTime.now());
    if (delay <= Duration.zero) {
      unawaited(_disconnectExpiredSession());
      return;
    }
    _disconnectTimer = Timer(delay, () {
      unawaited(_disconnectExpiredSession());
    });
  }

  Future<void> _setUnlimitedSession() async {
    _disconnectTimer?.cancel();
    _disconnectTimer = null;
    try {
      await VpnDisconnectScheduler.cancel();
    } catch (error) {
      debugPrint('Failed to cancel native VPN disconnect: $error');
    }
    await AppSP.set(AppSPKey.vpnDisconnectDeadline, -1);
  }

  Future<void> _applyRemainingFreeLimit(int seconds) async {
    if (!isFreePlan) return;
    remainingFree = seconds;
    isFreeVpnOn = true;
    _hasFreshFreeVpnState = true;
    vpnSessionLimitForTesting =
        seconds == -1 ? null : Duration(seconds: seconds.clamp(0, 1 << 31));
    if (seconds == -1) {
      await _setUnlimitedSession();
      return;
    }
    if (seconds <= 0) {
      await AppSP.set(
        AppSPKey.vpnDisconnectDeadline,
        DateTime.now().millisecondsSinceEpoch,
      );
      return;
    }
    print(
        '🎯 [HomeLogic] Scheduling disconnect for ${DateTime.now().add(vpnSessionLimitForTesting!)}');
    await _scheduleDisconnect(
      DateTime.now().add(vpnSessionLimitForTesting!),
    );
  }

  Future<void> _refreshFreeVpnStateForConnectedTunnel() async {
    final token = await AuthService().getAccessToken();
    if (token == null) return;
    final me = await fetchMe(token: token);
    remainingFree = me.remainingFree;
    isFreeVpnOn = me.isFreeVpnOn;
    _hasFreshFreeVpnState = true;
    vpnSessionLimitForTesting = me.remainingFree == -1
        ? null
        : Duration(seconds: me.remainingFree.clamp(0, 1 << 31));
  }

  Future<FreeVpnState> _startFreeVpnTracking(String token) async {
    if (!isFreePlan) {
      throw StateError('Free VPN tracking is unavailable for premium plans.');
    }
    final epoch = ++_freeVpnEpoch;
    final state = await startFreeVpn(token: token);
    if (epoch != _freeVpnEpoch || isClosed) return state;
    _freeVpnSessionStarted = true;
    await _applyRemainingFreeLimit(state.remainingFree);
    isFreeVpnOn = state.isFreeVpnOn;
    return state;
  }

  Future<void> _stopFreeVpnTracking() {
    final pending = _stopFreeVpnInFlight;
    if (pending != null) return pending;
    final run = _stopFreeVpnTrackingOnce();
    _stopFreeVpnInFlight = run;
    return run.whenComplete(() {
      if (identical(_stopFreeVpnInFlight, run)) {
        _stopFreeVpnInFlight = null;
      }
    });
  }

  Future<void> _stopFreeVpnTrackingOnce() async {
    if (!isFreePlan && !_freeVpnSessionStarted) return;
    final epoch = _freeVpnEpoch;
    while (!isClosed && epoch == _freeVpnEpoch) {
      final token = await AuthService().getAccessToken();
      if (isClosed || epoch != _freeVpnEpoch) return;
      if (token == null) {
        await Future<void>.delayed(const Duration(seconds: 2));
        final retryToken = await AuthService().getAccessToken();
        if (retryToken == null || isClosed || epoch != _freeVpnEpoch) return;
        continue;
      }
      try {
        final state = await stopFreeVpn(
          token: token,
          timeout: const Duration(seconds: 8),
          freshConnection: true,
        );
        if (isClosed || epoch != _freeVpnEpoch) return;
        _freeVpnSessionStarted = false;
        remainingFree = state.remainingFree;
        isFreeVpnOn = state.isFreeVpnOn;
        _hasFreshFreeVpnState = true;
        vpnSessionLimitForTesting = state.remainingFree == -1
            ? null
            : Duration(
                seconds: state.remainingFree.clamp(0, 1 << 31),
              );
        return;
      } catch (error) {
        debugPrint('Failed to stop free VPN tracking, retrying: $error');
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  Future<void> _cancelScheduledDisconnect() async {
    _disconnectTimer?.cancel();
    _disconnectTimer = null;
    await AppSP.remove(AppSPKey.vpnDisconnectDeadline);
    try {
      await VpnDisconnectScheduler.cancel();
    } catch (error) {
      debugPrint('Failed to cancel native VPN disconnect: $error');
    }
  }

  Future<void> _disconnectExpiredSession() async {
    try {
      var stopped = true;
      if (await _vpnService.isConnected()) {
        if (status.isConnected || status.isConnecting) {
          status = VpnConnectionStatus.disconnecting;
          _notify();
        }
        stopped = await _vpnService.disconnect();
      }
      if (!stopped) {
        throw StateError('The expired VPN tunnel could not be stopped.');
      }
      if (_freeVpnSessionStarted) {
        await _stopFreeVpnTracking();
      }
      await _clearConnectionState();
      await _cancelScheduledDisconnect();
      _stopUptimeTimer();
      status = VpnConnectionStatus.disconnected;
      uptime = Duration.zero;
      publicIp = null;
      showPublicIp = false;
      _notify();
    } catch (error) {
      debugPrint('Failed to disconnect expired VPN session: $error');
    }
  }

  // Fetch VPN locations from API - NO MORE REDUNDANT PARSING!
  Future<List<VpnLocation>> _fetchVpnLocations() async {
    try {
      final token = await AuthService().getAccessToken();
      if (token == null) {
        throw Exception('No authentication token available');
      }
      final subscriptionId = await DeviceService().getCurrentSubscriptionId();

      final countryResponse = await fetchAvailableCountry(
        token: token,
        idSubscription: subscriptionId,
      );

      if (countryResponse.countries.isEmpty) {
        return [];
      }

      // ✅ CLEAN: Direct conversion from Country to VpnLocation
      final locations = countryResponse.countries
          .map((country) => VpnLocation.fromCountry(country))
          .toList();

      // If the backend exposes only one country, select it directly. Showing a
      // synthetic "Fastest Server" entry would point to the same destination
      // and leaves a fresh installation with an ambiguous default selection.
      if (locations.length == 1) return locations;

      // Add Fastest Server at the beginning
      if (locations.isNotEmpty) {
        final fastestLocation =
            VpnLocation.fastest(countryResponse.countries.first);
        return [fastestLocation, ...locations];
      }

      return [];
    } catch (e) {
      print('Error fetching VPN locations: $e');
      return [];
    }
  }

  // ✅ CLEAN: Fallback locations using proper Country objects
  // List<VpnLocation> _getFallbackLocations() {
  //   final fallbackCountries = [
  //     const Country(
  //         idCountry: '1', name: 'United States', flag: '🇺🇸', iso2: 'US'),
  //     const Country(
  //         idCountry: '2', name: 'Singapore', flag: '🇸🇬', iso2: 'SG'),
  //     const Country(idCountry: '3', name: 'Japan', flag: '🇯🇵', iso2: 'JP'),
  //     const Country(idCountry: '4', name: 'Germany', flag: '🇩🇪', iso2: 'DE'),
  //     const Country(
  //         idCountry: '5', name: 'United Kingdom', flag: '🇬🇧', iso2: 'GB'),
  //     const Country(idCountry: '6', name: 'Vietnam', flag: '🇻🇳', iso2: 'VN'),
  //   ];

  //   final locations = fallbackCountries
  //       .map((country) => VpnLocation.fromCountry(country))
  //       .toList();

  //   return [VpnLocation.fastest(fallbackCountries.first), ...locations];
  // }

  Future<void> loadLocations({int? expectedSessionEpoch}) async {
    final fetchedLocations = await _fetchVpnLocations();
    if (expectedSessionEpoch != null && expectedSessionEpoch != _sessionEpoch) {
      return;
    }
    if (fetchedLocations.isEmpty) {
      locations = const [];
      _notify();
      return;
    }

    // Try to load saved location preference first
    final savedLocation = await _loadSavedLocation();
    VpnLocation newSelectedLocation;

    if (savedLocation != null) {
      try {
        // Try to find saved location in new locations list
        newSelectedLocation = fetchedLocations.firstWhere(
          (loc) =>
              loc.name == savedLocation.name &&
              loc.serverId == savedLocation.serverId,
        );
      } catch (e) {
        // If saved location not found in new list, try to find current selected location
        try {
          newSelectedLocation = fetchedLocations.firstWhere(
            (loc) => loc.name == selectedLocation.name,
          );
        } catch (e) {
          // If neither found, use first location (Fastest Server)
          newSelectedLocation = fetchedLocations.first;
        }
      }
    } else {
      // No saved location, preserve current selectedLocation if it exists in new locations
      try {
        newSelectedLocation = fetchedLocations.firstWhere(
          (loc) => loc.name == selectedLocation.name,
        );
      } catch (e) {
        // If current location not found, use first location (Fastest Server)
        newSelectedLocation = fetchedLocations.first;
      }
    }

    final wireGuardCountryName = _wireGuardCountryName?.toLowerCase();
    if (wireGuardCountryName != null) {
      for (final location in fetchedLocations) {
        if (!location.isFastestServer &&
            location.name.trim().toLowerCase() == wireGuardCountryName) {
          newSelectedLocation = location;
          break;
        }
      }
    }

    if (expectedSessionEpoch != null && expectedSessionEpoch != _sessionEpoch) {
      return;
    }
    locations = fetchedLocations;
    selectedLocation = newSelectedLocation;
    if (fetchedLocations.length == 1) {
      await _saveSelectedLocation(newSelectedLocation);
    }
    _notify();
  }

  Future<void> connect() async {
    if (!status.isDisconnected) return;

    status = VpnConnectionStatus.connecting;
    _notify();
    var connectionPhase = 'credentials';
    var nativeTunnelStarted = false;
    final connectionWatch = Stopwatch()..start();
    try {
      final token = await AuthService().getAccessToken();
      final idDevice = await DeviceService().getCurrentDeviceId();
      if (token == null || idDevice == null) {
        throw StateError('Authentication or VPN device is unavailable.');
      }

      // Windows (Phương án A): tạo/gỡ Windows Service `x3` bắt buộc cần quyền
      // Administrator. Kiểm tra sớm để báo rõ ràng thay vì timeout 15 giây.
      if (AppPlatform.isWindows && !await _vpnService.isAdministrator()) {
        status = VpnConnectionStatus.disconnected;
        _setToast((l10n) => l10n.vpnNeedsAdmin);
        _notify();
        return;
      }

      final tunnelingMode = AppSP.get<String>(AppSPKey.tunnelingMode) ?? 'all';

      // `wireguard-windows` không hỗ trợ lọc theo tên ứng dụng
      // (ExcludedApplications), nên trên Windows luôn yêu cầu config tunnel tất cả.
      final enableAllowApp = !AppPlatform.isWindows && tunnelingMode == 'specific';
      connectionPhase = 'fetch config';
      debugPrint('[VPN] Connect: fetching config over a fresh connection');
      var wgConfig = await fetchWgConfig(
        token: token,
        idDevice: idDevice,
        enableAllowApp: enableAllowApp,
      );

      if (!wgConfig.success || wgConfig.data == null) {
        await _handleAutoServerChange();
        if (status.isDisconnected) {
          throw StateError(wgConfig.message ?? 'Unable to select VPN server.');
        }
        wgConfig = await fetchWgConfig(
          token: token,
          idDevice: idDevice,
          enableAllowApp: enableAllowApp,
        );
      }

      final config = wgConfig.data;
      if (!wgConfig.success || config == null || config.rawConfig.isEmpty) {
        throw StateError(
            wgConfig.message ?? 'VPN configuration is unavailable.');
      }

      await _syncLocationFromWireGuardConfig(config);
      publicIp = config.publicIp;
      showPublicIp = true;
      _notify();

      connectionPhase = 'start native tunnel';
      debugPrint(
          '[VPN] Config ready after ${connectionWatch.elapsedMilliseconds}ms; starting native tunnel');
      final started = await _vpnService.connect(config.rawConfig);
      if (!started) throw StateError('The VPN tunnel could not be started.');
      nativeTunnelStarted = true;
      _acceptNativeConnection = true;
      await _setConnectionStatus(VpnConnectionStatus.connected);
      connectionPhase = 'start free VPN session';
      if (isFreePlan) {
        final freeVpnState = await _startFreeVpnTracking(token);
        if (!freeVpnState.isFreeVpnOn ||
            (freeVpnState.remainingFree != -1 &&
                freeVpnState.remainingFree <= 0)) {
          throw StateError('The free VPN session could not be started.');
        }
      }
      connectionPhase = 'validate connection';
      bool checkConnect = await validateVpnConnection();
      if (!status.isConnected) {
        if (_freeVpnSessionStarted) await _stopFreeVpnTracking();
        return;
      }
      if (!checkConnect) {
        await disconnect();
        nativeTunnelStarted = false;
        throw StateError('VPN connection validation failed.');
      }
    } catch (e) {
      if (nativeTunnelStarted) {
        try {
          if (status.isConnected || status.isConnecting) {
            status = VpnConnectionStatus.disconnecting;
            _notify();
          }
          await _vpnService.disconnect();
          if (_freeVpnSessionStarted) {
            await _stopFreeVpnTracking();
          }
          await _clearConnectionState();
          await _cancelScheduledDisconnect();
          _stopUptimeTimer();
        } catch (cleanupError) {
          debugPrint(
              'Failed to clean up rejected VPN connection: $cleanupError');
        }
      }
      status = VpnConnectionStatus.disconnected;
      showPublicIp = false;
      if (e is FreeVpnQuotaExceededException) {
        remainingFree = 0;
        isFreeVpnOn = false;
        _hasFreshFreeVpnState = true;
        _showFreeQuotaExceededDialog();
      } else {
        _setToast((l10n) => l10n.vpnConnectFailed);
      }
      _notify();
      debugPrint(
          '[VPN] Connect failed during $connectionPhase after ${connectionWatch.elapsedMilliseconds}ms: $e');
    }
  }

  Future<void> disconnect() async {
    if (status.isDisconnected) return;
    final previousStatus = status;
    if (status != VpnConnectionStatus.disconnecting) {
      status = VpnConnectionStatus.disconnecting;
      _notify();
    }

    try {
      final stopped = await _vpnService.disconnect();
      if (!stopped) throw StateError('The VPN tunnel could not be stopped.');
      if (_freeVpnSessionStarted) {
        await _stopFreeVpnTracking();
      }

      // 🎯 HOÀN TẤT RESET UPTIME KHI DISCONNECT
      await _clearConnectionState(); // Clear saved connection state
      await _cancelScheduledDisconnect();
      _stopUptimeTimer(); // Stop the timer when disconnected

      status = VpnConnectionStatus.disconnected;
      uptime = Duration.zero;
      showPublicIp = false;
      _notify();

      print('🎯 [HomeLogic] VPN disconnected - Uptime reset to 00:00:00');
    } catch (e) {
      status = previousStatus == VpnConnectionStatus.disconnecting
          ? VpnConnectionStatus.connected
          : previousStatus;
      _setToast((l10n) => l10n.vpnDisconnectFailed);
      _notify();
    }
  }

  Future<void> requestLocationChange() async {
    // Prevent multiple taps during loading
    if (isChangingServer) return;

    // Do not let VIP users replace the server while the tunnel is active or
    // still transitioning between connection states.
    if (!status.isDisconnected) {
      _setToast((l10n) => l10n.pleaseDisconnectToVPNFirst);
      _notify();
      return;
    }

    // Open immediately with cached locations. The picker observes HomeLogic
    // and updates itself when the background refresh completes.
    isChangingServer = true;
    publicIp = null;
    showLocationPicker = true;
    _notify();

    try {
      // Refresh server locations without delaying the bottom sheet.
      locations = await _fetchVpnLocations();
      isChangingServer = false;
      _notify();
    } catch (e) {
      // Handle error and reset loading state
      isChangingServer = false;
      _setToast((l10n) => l10n.vpnServersLoadFailed);
      _notify();
    }
  }

  void consumeLocationPickerRequest() {
    if (!showLocationPicker) return;
    showLocationPicker = false;
    _notify();
  }

  /// Handle automatic server change when subscription device not exist error occurs
  Future<void> _handleAutoServerChange() async {
    try {
      // Get auth token and subscription ID
      final token = await AuthService().getAccessToken();

      final currentSubscriptionId =
          await DeviceService().getCurrentSubscriptionId();

      if (token == null || currentSubscriptionId == null) {
        status = VpnConnectionStatus.disconnected;
        _setToast((l10n) => l10n.vpnMissingData);
        _notify();
        return;
      }

      // Get locations and try to change to a different server (not the current one)
      final locations = await fetchAvailableCountry(
        token: token,
        idSubscription: currentSubscriptionId,
      );

      if (locations.countries.isEmpty) {
        status = VpnConnectionStatus.disconnected;
        _setToast((l10n) => l10n.noServersFound);
        _notify();
        return;
      }

      // ✅ CLEAN: Create target location directly from Country
      final firstCountry = locations.countries[0];

      // Attempt to change server
      final changeServerResponse = await changeServer(
        token: token,
        idSubscription: currentSubscriptionId,
        idCountry: firstCountry.idCountry,
      );

      if (changeServerResponse.success) {
        // IMPORTANT: Use server response data, not client selection
        final serverData = changeServerResponse.data as Map<String, dynamic>;
        final serverCountryId = serverData['idCountry'];
        final serverCountryName = serverData['countryName'];

        print(
            '🎯 [HomeLogic] Server confirmed location: $serverCountryName (ID: $serverCountryId)');

        // Find the correct country with flag from available list
        final correctCountry = locations.countries.firstWhere(
          (country) => country.idCountry == serverCountryId,
          orElse: () => Country(
            idCountry: serverCountryId.toString(),
            name: serverCountryName ?? 'Unknown',
            flag: '🌐', // Fallback flag if not found
            iso2: '',
            totalServer: 1,
          ),
        );

        final targetLocation = VpnLocation.fromCountry(correctCountry);

        // Update UI with new server location
        selectedLocation = targetLocation;
        _notify();

        // Save new location to preferences
        await _saveSelectedLocation(targetLocation);

        print('✅ [HomeLogic] Auto server changed to: ${targetLocation.name}');
      } else {
        status = VpnConnectionStatus.disconnected;
        _setToast((l10n) => l10n.serverChangeErrorMessage);
        _notify();
      }
    } catch (e) {
      status = VpnConnectionStatus.disconnected;
      _setToast((l10n) => l10n.serverChangeErrorMessage);
      _notify();
    }
  }

  Future<void> _setConnectionStatus(VpnConnectionStatus newStatus) async {
    // Handle uptime timer based on connection status
    if (newStatus.isConnected && !status.isConnected) {
      // Connection just started - check for saved uptime first
      final startTimeMs = AppSP.get<int>(AppSPKey.connectionStartTime);

      if (startTimeMs != null) {
        final startTime = DateTime.fromMillisecondsSinceEpoch(startTimeMs);
        final currentTime = DateTime.now();
        final uptime = currentTime.difference(startTime);

        // If saved uptime is valid, continue from there
        if (uptime.inSeconds >= 0 && uptime.inDays < 7) {
          print(
              '🎯 [HomeLogic] Continuing from saved uptime: ${uptime.toString()}');
          _startUptimeTimerFromSavedTime(startTime);
          status = newStatus;
          this.uptime = uptime;
          _notify();
          return;
        }
      }

      // No valid saved uptime - save new connection start time
      await _saveConnectionStartTime();
      _startUptimeTimer();
      status = newStatus;
      uptime = Duration.zero;
      _notify();
    } else if (!newStatus.isConnected && status.isConnected) {
      // Connection just ended - stop timer and clear saved state
      await _clearConnectionState();
      _stopUptimeTimer();
      status = newStatus;
      _notify();
    } else {
      // Other status changes
      status = newStatus;
      _notify();
    }
  }
}
