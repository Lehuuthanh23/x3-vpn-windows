import 'package:get/get.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';

class VpnBinding extends Bindings {
  @override
  void dependencies() {
    // Tunnel state must survive authentication route replacement and tab
    // switches. Register exactly one application-scoped controller.
    if (!Get.isRegistered<VpnLogic>()) {
      Get.put<VpnLogic>(VpnLogic(), permanent: true);
    }
  }
}
