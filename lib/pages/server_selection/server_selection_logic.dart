import 'package:flutter/material.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';
import 'package:x3vpn/core/services/ping_service.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';
import 'package:x3vpn/pages/vpn/models/vpn_location.dart';
import 'package:x3vpn/routes/app_navigator.dart';

class ServerSelectionArguments {
  const ServerSelectionArguments({
    required this.location,
    required this.currentSelectedLocation,
  });

  final VpnLocation location;
  final VpnLocation currentSelectedLocation;
}

class ServerSelectionLogic extends GetxController {
  ServerSelectionLogic({
    required this.location,
    required this.currentSelectedLocation,
  });

  final VpnLocation location;
  final VpnLocation currentSelectedLocation;

  bool isConnecting = false;
  bool isLoading = true;
  List<NodeVPN> servers = [];
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    loadServers();
  }

  Future<void> loadServers() async {
    isLoading = true;
    errorMessage = null;
    update();
    try {
      final token = await AuthService().getAccessToken();
      if (token == null) throw Exception('No authentication token available');
      final subscriptionId = await DeviceService().getCurrentSubscriptionId();

      debugPrint(
          '🔍 [ServerSelection] Fetching servers for country: ${location.name} (ID: ${location.serverId})');
      final response = await fetchAvailableServerOfCountry(
        token: token,
        idCountry: int.parse(location.serverId),
        idSubscription: subscriptionId,
      );
      debugPrint(
          '🔍 [ServerSelection] Received ${response.servers.length} servers');

      if (response.servers.isEmpty) {
        servers = [];
        return;
      }

      final lowLoadServers = response.servers
          .where((server) => server.load == null || server.load! < 70)
          .toList();
      debugPrint(
          '🔍 [ServerFilter] Total servers: ${response.servers.length}, Low load servers: ${lowLoadServers.length}');

      final pingResults = await PingService.pingMultipleHosts(
        lowLoadServers.map((server) => server.ipPublic).toList(),
      );
      servers = lowLoadServers.map((server) {
        return server.copyWith(ping: pingResults[server.ipPublic]);
      }).toList()
        ..sort((a, b) {
          final loadComparison = (a.load ?? 0).compareTo(b.load ?? 0);
          if (loadComparison != 0) return loadComparison;
          return (a.ping ?? 9999).compareTo(b.ping ?? 9999);
        });
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> selectServer(BuildContext context, NodeVPN server) async {
    final l10n = AppLocalizations.of(context);
    if (isConnecting) return;
    if (Get.find<VpnLogic>().status != VpnConnectionStatus.disconnected) {
      CustomSnackBar.warning(
        context,
        AppLocalizations.of(context).pleaseDisconnectToVPNFirst,
      );
      return;
    }
    isConnecting = true;
    update();

    try {
      final authToken = await AuthService().getAccessToken();
      final subscriptionId = await DeviceService().getCurrentSubscriptionId();
      if (!context.mounted) return;
      if (authToken == null || subscriptionId == null) {
        CustomSnackBar.warning(context, l10n.pleaseLoginFirstToChangeServer);
        return;
      }

      final result = await changeServer(
        token: authToken,
        idCountry: location.serverId,
        idSubscription: subscriptionId,
      );
      if (!context.mounted) return;

      if (result.success == true) {
        await Get.find<VpnLogic>().changeLocation(location);
        if (!context.mounted) return;
        AppNavigator.back<VpnLocation>(result: location);
      } else {
        debugPrint(
          '[ServerSelection] ChangeServer rejected: ${result.message}',
        );
        await _showServerUnavailableDialog(context, l10n);
      }
    } catch (error) {
      if (!context.mounted) return;
      debugPrint('[ServerSelection] ChangeServer failed: $error');
      await _showServerUnavailableDialog(context, l10n);
    } finally {
      isConnecting = false;
      if (!isClosed) update();
    }
  }

  Future<void> _showServerUnavailableDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    if (!context.mounted) return;
    await CustomDialog.show<void>(
      context: context,
      icon: Icons.cloud_off_rounded,
      type: CustomDialogType.error,
      title: l10n.serverChangeErrorTitle,
      message: l10n.serverChangeErrorMessage,
      primaryText: l10n.closeButton,
    );
  }
}
