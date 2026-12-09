import 'package:get/get.dart';
import 'package:x3vpn/core/notifiers/locale/locale_notifier.dart';
import 'package:x3vpn/core/notifiers/theme/theme_notifiers.dart';
import 'package:x3vpn/core/services/in_app_purchase.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LocaleNotifier>(LocaleNotifier(), permanent: true);
    Get.put<ThemeNotifier>(ThemeNotifier(), permanent: true);
    Get.put<PurchaseProvider>(PurchaseProvider(), permanent: true);
  }
}
