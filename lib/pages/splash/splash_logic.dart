import 'package:get/get.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/init.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/routes/app_routes.dart';

class SplashLogic extends GetxController {
  SplashLogic({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;
  bool _hasNavigated = false;

  Future<void> openNextScreen() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    final completedOnboarding = AppSP.get<bool>(AppSPKey.onboardingV2) ?? false;
    final authenticated = await startupAuthentication;
    if (isClosed) return;
    final token = await _authService.getAccessToken();
    if (isClosed) return;
    if (!completedOnboarding) {
      AppNavigator.replace(AppRoutes.onboardingScreen);
    } else if (authenticated == false || token == null || token.isEmpty) {
      AppNavigator.replace(AppRoutes.loginScreen);
    } else {
      AppNavigator.replace(AppRoutes.homeScreen);
    }
  }
}
