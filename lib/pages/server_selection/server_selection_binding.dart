import 'package:get/get.dart';
import 'package:x3vpn/pages/server_selection/server_selection_logic.dart';

class ServerSelectionBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    if (arguments is! ServerSelectionArguments) {
      throw ArgumentError(
        'ServerSelection requires ServerSelectionArguments.',
      );
    }
    Get.lazyPut<ServerSelectionLogic>(
      () => ServerSelectionLogic(
        location: arguments.location,
        currentSelectedLocation: arguments.currentSelectedLocation,
      ),
    );
  }
}
