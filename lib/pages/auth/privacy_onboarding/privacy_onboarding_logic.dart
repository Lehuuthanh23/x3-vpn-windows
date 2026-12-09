import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:x3vpn/routes/app_navigator.dart';

class PrivacyOnboardingLogic extends GetxController {
  void continueOnboarding(VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      AppNavigator.openHome<void>();
    }
  }
}
