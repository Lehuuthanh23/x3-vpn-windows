import 'package:get/get.dart';
import 'package:x3vpn/pages/auth/onboarding/onboarding_logic.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingLogic>(
      () => OnboardingLogic(),
    );
  }
}
