import 'package:get/get.dart';
import 'package:x3vpn/pages/splash/splash_logic.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashLogic>(
      () => SplashLogic(),
    );
  }
}
