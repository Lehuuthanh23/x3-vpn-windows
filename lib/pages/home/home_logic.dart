import 'package:get/get.dart';
import 'package:x3vpn/routes/app_routes.dart';

/// Owns only the tab selected by the Home shell.
///
/// VPN and account-dependent state live in `VpnLogic`, so changing tabs or
/// rebuilding Home cannot interrupt an active VPN operation.
class HomeLogic extends GetxController {
  final RxString currentRoute = AppRoutes.vpnScreen.obs;

  void changeSection(String route) {
    final normalizedRoute =
        route == AppRoutes.homeScreen ? AppRoutes.vpnScreen : route;
    if (currentRoute.value == normalizedRoute) return;
    currentRoute.value = normalizedRoute;
  }
}
