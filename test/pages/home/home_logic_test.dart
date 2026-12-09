import 'package:flutter_test/flutter_test.dart';
import 'package:x3vpn/pages/home/home_logic.dart';
import 'package:x3vpn/routes/app_routes.dart';

void main() {
  test('HomeLogic owns and normalizes the active Home section', () {
    final logic = HomeLogic();

    expect(logic.currentRoute.value, AppRoutes.vpnScreen);

    logic.changeSection(AppRoutes.profileScreen);
    expect(logic.currentRoute.value, AppRoutes.profileScreen);

    logic.changeSection(AppRoutes.profileScreen);
    expect(logic.currentRoute.value, AppRoutes.profileScreen);

    logic.changeSection(AppRoutes.homeScreen);
    expect(logic.currentRoute.value, AppRoutes.vpnScreen);

    logic.onClose();
  });
}
