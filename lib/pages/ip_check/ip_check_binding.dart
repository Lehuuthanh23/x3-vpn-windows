import 'package:get/get.dart';
import 'package:x3vpn/pages/vpn/vpn_binding.dart';
import 'package:x3vpn/pages/ip_check/ip_check_logic.dart';
import 'package:x3vpn/data/controllers/ip_check_controller.dart';

class IpCheckBinding extends Bindings {
  @override
  void dependencies() {
    VpnBinding().dependencies();
    Get.lazyPut<IpCheckController>(() => IpCheckController());
    Get.lazyPut<IpCheckLogic>(
      () => IpCheckLogic(Get.find<IpCheckController>()),
    );
  }
}
