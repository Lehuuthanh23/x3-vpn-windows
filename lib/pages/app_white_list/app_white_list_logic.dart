import 'package:flutter/material.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/data/controllers/app_white_list_controller.dart';
import 'package:x3vpn/pages/app_white_list/models/selectable_app_info.dart';

class AppWhiteListLogic extends GetxController {
  AppWhiteListLogic(this._controller);

  final AppWhiteListController _controller;
  bool isLoading = true;
  List<SelectableAppInfo> allApps = [];
  List<SelectableAppInfo> filteredAndSortedApps = [];
  final searchController = TextEditingController();
  TunnelingMode currentMode = TunnelingMode.all;
  TunnelingMode initialMode = TunnelingMode.all;
  SortOption currentSortOption = SortOption.nameAsc;

  final AuthService _authService = AuthService();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(filterAndSortApps);
    loadData();
  }

  Future<void> loadData() async {
    try {
      final savedMode = AppSP.get<String>(AppSPKey.tunnelingMode) ?? 'all';
      currentMode =
          savedMode == 'all' ? TunnelingMode.all : TunnelingMode.specific;
      initialMode = currentMode;

      final token = await _authService.getAccessToken();
      final deviceId = await DeviceService().getCurrentDeviceId();
      final enabledIds = await _controller.fetchEnabledAppIds(
        token: token!,
        deviceId: deviceId!,
      );
      final apps = await _controller.fetchApps(token);
      if (isClosed) return;
      allApps = apps.map((app) {
        return SelectableAppInfo(
          appName: app.appName,
          idAllowApp: app.idAllowApp,
          isWhitelisted: enabledIds.contains(app.idAllowApp),
        );
      }).toList();
      filterAndSortApps();
    } catch (error) {
      debugPrint('Error loading app whitelist: $error');
    } finally {
      isLoading = false;
      update();
    }
  }

  void filterAndSortApps() {
    if (isClosed) return;
    final query = searchController.text.toLowerCase();
    var results = allApps
        .where((app) => app.appName.toLowerCase().contains(query))
        .toList();
    switch (currentSortOption) {
      case SortOption.nameAsc:
        results.sort((a, b) =>
            a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));
        break;
      case SortOption.nameDesc:
        results.sort((a, b) =>
            b.appName.toLowerCase().compareTo(a.appName.toLowerCase()));
        break;
      case SortOption.status:
        results.sort((a, b) {
          if (a.isWhitelisted == b.isWhitelisted) {
            return a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
          }
          return a.isWhitelisted ? -1 : 1;
        });
        break;
    }
    filteredAndSortedApps = results;
    update();
  }

  void setMode(TunnelingMode mode) {
    if (currentMode == mode) return;
    currentMode = mode;
    update();
  }

  void setSortOption(SortOption option) {
    currentSortOption = option;
    filterAndSortApps();
  }

  void toggleApp(SelectableAppInfo app) {
    app.isWhitelisted = !app.isWhitelisted;
    update();
  }

  Future<void> setAppEnabled(SelectableAppInfo app, bool enabled) async {
    final token = await _authService.getAccessToken();
    final deviceId = await DeviceService().getCurrentDeviceId();
    await _controller.setAppEnabled(
      token: token!,
      deviceId: deviceId!,
      appId: app.idAllowApp,
      enabled: enabled,
    );
    app.isWhitelisted = enabled;
    update();
  }

  Future<void> saveChanges(BuildContext context, dynamic localizations) async {
    final stage = await WireGuardFlutter.instance.stage();
    if (stage == VpnStage.connected) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          localizations.pleaseDisconnectToVPNFirst,
        );
      }
      return;
    }

    await AppSP.set(
      AppSPKey.tunnelingMode,
      currentMode == TunnelingMode.all ? 'all' : 'specific',
    );
    initialMode = currentMode;
    update();
    if (context.mounted) {
      CustomSnackBar.success(context, localizations.settingsSaved);
    }
  }

  void selectAll() {
    for (final app in allApps) {
      app.isWhitelisted = true;
    }
    filterAndSortApps();
  }

  void deselectAll() {
    for (final app in allApps) {
      app.isWhitelisted = false;
    }
    filterAndSortApps();
  }

  @override
  void onClose() {
    searchController.removeListener(filterAndSortApps);
    searchController.dispose();
    super.onClose();
  }
}
