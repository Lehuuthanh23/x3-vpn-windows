import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/enum/enum.dart';
import '../../../app/services/shared_preferences_service.dart';
import '../../storage/app_shared_preferences.dart';

class ThemeNotifier extends GetxController {
  ThemeNotifier() {
    final savedTheme = _prefsService.getString(AppSPKey.themeMode);
    _themeMode = (savedTheme != null
            ? AppThemeMode.fromJson(savedTheme)
            : AppThemeMode.system)
        .obs;
  }

  final SharedPreferencesService _prefsService = SharedPreferencesService();

  late final Rx<AppThemeMode> _themeMode;

  AppThemeMode get themeMode => _themeMode.value;

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode.value = mode;
    Get.changeThemeMode(switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    });
    await _prefsService.setString(AppSPKey.themeMode, mode.toJson());
  }
}
