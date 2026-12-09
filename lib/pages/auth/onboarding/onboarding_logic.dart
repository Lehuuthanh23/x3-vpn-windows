import 'package:get/get.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/routes/app_routes.dart';

class OnboardingLogic extends GetxController {
  OnboardingLogic();
  final currentPage = 0.obs;
  final isLastPage = false.obs;

  void onPageChanged(int page, int pageCount) {
    currentPage.value = page;
    isLastPage.value = page == pageCount - 1;
  }

  Future<void> completeOnboarding() async {
    await AppSP.set(AppSPKey.onboardingV2, true);
    AppNavigator.resetTo(AppRoutes.homeScreen);
  }
}
