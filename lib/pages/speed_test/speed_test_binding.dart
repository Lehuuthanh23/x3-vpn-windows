import 'package:get/get.dart';
import 'package:x3vpn/pages/speed_test/speed_test_logic.dart';

class SpeedTestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SpeedTestLogic>(() => SpeedTestLogic());
  }
}
