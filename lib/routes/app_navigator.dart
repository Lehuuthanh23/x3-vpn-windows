import 'package:get/get.dart';
import 'package:x3vpn/pages/vpn/models/vpn_location.dart';
import 'package:x3vpn/pages/server_selection/server_selection_logic.dart';
import 'package:x3vpn/routes/app_routes.dart';

class AppNavigator {
  AppNavigator._();

  static Future<T?>? to<T>(String route, {Object? arguments}) =>
      _typedResult<T>(Get.toNamed<dynamic>(route, arguments: arguments));

  static Future<T?>? replace<T>(String route, {Object? arguments}) =>
      _typedResult<T>(Get.offNamed<dynamic>(route, arguments: arguments));

  static Future<T?>? resetTo<T>(String route, {Object? arguments}) =>
      _typedResult<T>(Get.offAllNamed<dynamic>(route, arguments: arguments));

  static void back<T>({T? result}) => Get.back<dynamic>(result: result);

  static Future<T?>? _typedResult<T>(Future<dynamic>? navigation) =>
      navigation?.then((result) {
        if (result == null) return null;
        if (result is T) return result;
        throw StateError(
          'Unexpected navigation result: expected $T, '
          'received ${result.runtimeType}.',
        );
      });

  static Future<T?>? openHome<T>() => resetTo<T>(AppRoutes.homeScreen);

  static Future<T?>? openPackages<T>({bool showLeading = false}) => to<T>(
        AppRoutes.packagesScreen,
        arguments: {'showLeading': showLeading},
      );

  static Future<VpnLocation?>? openServerSelection({
    required VpnLocation location,
    required VpnLocation currentSelectedLocation,
  }) =>
      to<VpnLocation>(
        AppRoutes.serverSelection,
        arguments: ServerSelectionArguments(
          location: location,
          currentSelectedLocation: currentSelectedLocation,
        ),
      );
}
