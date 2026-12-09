import 'package:get/get.dart';
import 'package:x3vpn/pages/home/home_logic.dart';
import 'package:x3vpn/pages/vpn/vpn_binding.dart';
import 'package:x3vpn/pages/ip_check/ip_check_logic.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_logic.dart';
import 'package:x3vpn/pages/speed_test/speed_test_logic.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_logic.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/core/services/in_app_purchase.dart';
import 'package:x3vpn/data/controllers/app_white_list_controller.dart';
import 'package:x3vpn/data/controllers/ip_check_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HomeLogic>()) {
      Get.put<HomeLogic>(HomeLogic(), permanent: true);
    }
    VpnBinding().dependencies();
    Get.lazyPut<IpCheckController>(() => IpCheckController(), fenix: true);
    Get.lazyPut<IpCheckLogic>(
      () => IpCheckLogic(Get.find<IpCheckController>()),
      fenix: true,
    );
    Get.lazyPut<AppWhiteListController>(
      () => AppWhiteListController(),
      fenix: true,
    );
    Get.lazyPut<AppWhiteListLogic>(
      () => AppWhiteListLogic(Get.find<AppWhiteListController>()),
      fenix: true,
    );
    Get.lazyPut<SpeedTestLogic>(() => SpeedTestLogic(), fenix: true);
    Get.lazyPut<PurchasePackageLogic>(
      () => PurchasePackageLogic(Get.find<PurchaseProvider>()),
      fenix: true,
    );
    Get.lazyPut<ProfileLogic>(() => ProfileLogic(), fenix: true);
  }
}
