import 'package:get/get.dart';
import 'package:x3vpn/pages/home/home_binding.dart';
import 'package:x3vpn/pages/home/home_view.dart';
import 'package:x3vpn/pages/auth/login/login_view.dart';
import 'package:x3vpn/pages/auth/login/login_binding.dart';
import 'package:x3vpn/pages/auth/onboarding/onboarding_view.dart';
import 'package:x3vpn/pages/auth/privacy_onboarding/privacy_onboarding_view.dart';
import 'package:x3vpn/pages/auth/privacy_onboarding/privacy_onboarding_binding.dart';
import 'package:x3vpn/pages/splash/splash_view.dart';
import 'package:x3vpn/pages/splash/splash_binding.dart';
import 'package:x3vpn/pages/auth/onboarding/onboarding_binding.dart';
import 'package:x3vpn/pages/ip_check/ip_check_view.dart';
import 'package:x3vpn/pages/ip_check/ip_check_binding.dart';
import 'package:x3vpn/pages/profile/account_info_view.dart';
import 'package:x3vpn/pages/profile/profile_binding.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_view.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_binding.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_view.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_binding.dart';
import 'package:x3vpn/pages/speed_test/speed_test_view.dart';
import 'package:x3vpn/pages/speed_test/speed_test_binding.dart';
import 'package:x3vpn/pages/server_selection/server_selection_view.dart';
import 'package:x3vpn/pages/server_selection/server_selection_binding.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/routes/app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.splashScreen,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: AppRoutes.homeScreen,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.onboardingScreen,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.privacyOnboardingScreen,
      page: () => PrivacyOnboardingScreen(
        onNext: () => AppNavigator.openHome<void>(),
        onSkip: () => AppNavigator.openHome<void>(),
      ),
      binding: PrivacyOnboardingBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 600),
    ),
    GetPage(
      name: AppRoutes.ipCheckScreen,
      page: () => const QuickTestScreen(),
      binding: IpCheckBinding(),
    ),
    GetPage(
      name: AppRoutes.profileScreen,
      page: () => const AccountInfoScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.packagesScreen,
      page: () {
        final args = Get.arguments;
        final showLeading = args is Map && args['showLeading'] == true;
        return PackageScreen(showLeading: showLeading);
      },
      binding: PurchasePackageBinding(),
    ),
    GetPage(
      name: AppRoutes.appAllow,
      page: () => const AppAllow(),
      binding: AppWhiteListBinding(),
    ),
    GetPage(
      name: AppRoutes.speedTestScreen,
      page: () => const SpeedTestScreen(),
      binding: SpeedTestBinding(),
    ),
    GetPage(
      name: AppRoutes.serverSelection,
      page: () => const ServerSelectionScreen(),
      binding: ServerSelectionBinding(),
    ),
    GetPage(
      name: AppRoutes.fallBack,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
  ];
}
