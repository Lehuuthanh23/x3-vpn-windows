import 'package:get/get.dart';
import 'package:x3vpn/data/controllers/login_auth_controller.dart';
import 'package:x3vpn/pages/auth/login/login_logic.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginAuthController>(() => LoginAuthController());
    Get.lazyPut<LoginLogic>(
      () => LoginLogic(Get.find<LoginAuthController>()),
    );
  }
}
