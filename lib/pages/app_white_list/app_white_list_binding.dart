import 'package:get/get.dart';
import 'package:x3vpn/data/controllers/app_white_list_controller.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_logic.dart';

class AppWhiteListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppWhiteListController>(() => AppWhiteListController());
    Get.lazyPut<AppWhiteListLogic>(
      () => AppWhiteListLogic(Get.find<AppWhiteListController>()),
    );
  }
}
