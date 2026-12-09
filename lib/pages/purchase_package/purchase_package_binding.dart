import 'package:get/get.dart';
import 'package:x3vpn/core/services/in_app_purchase.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_logic.dart';

class PurchasePackageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PurchasePackageLogic>(
      () => PurchasePackageLogic(Get.find<PurchaseProvider>()),
    );
  }
}
