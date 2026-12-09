import 'package:get/get.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileLogic>(() => ProfileLogic(), fenix: true);
  }
}
