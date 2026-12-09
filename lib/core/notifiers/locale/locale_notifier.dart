import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';

class LocaleNotifier extends GetxController {
  late final Rx<Locale> localeRx;

  static const supportedLocales = [
    Locale('en'),
    Locale('vi'),
    Locale('ar'),
    Locale('zh'),
    Locale('th'),
  ];

  LocaleNotifier() {
    localeRx = initialLocale().obs;
  }

  Locale get locale => localeRx.value;

  static Locale initialLocale() {
    final savedLangCode = AppSP.get<String>(AppSPKey.languageCode);
    if (savedLangCode != null && savedLangCode.isNotEmpty) {
      return Locale(savedLangCode);
    }

    final systemLangCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (supportedLocales.any((l) => l.languageCode == systemLangCode)) {
      return Locale(systemLangCode);
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale newLocale) async {
    // 1. Kiểm tra xem ngôn ngữ có được hỗ trợ không
    final isSupported =
        supportedLocales.any((l) => l.languageCode == newLocale.languageCode);
    if (!isSupported) return;

    // 2. Tránh cập nhật không cần thiết nếu ngôn ngữ đã giống nhau
    if (localeRx.value.languageCode == newLocale.languageCode) return;

    // 3. Cập nhật trạng thái, lưu và thông báo cho UI
    localeRx.value = newLocale;
    await AppSP.set(AppSPKey.languageCode, newLocale.languageCode);
    Get.updateLocale(newLocale);
  }
}
