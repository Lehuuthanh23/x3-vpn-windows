import 'package:get/get.dart';
import 'package:x3vpn/pages/auth/privacy_onboarding/privacy_onboarding_logic.dart';

class PrivacyOnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PrivacyOnboardingLogic>(() => PrivacyOnboardingLogic());
  }
}
