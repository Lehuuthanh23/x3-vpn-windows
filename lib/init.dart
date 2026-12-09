import 'dart:async';

import 'package:flutter/material.dart';
import 'package:x3vpn/app/services/service_locator.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/data/models/api_models.dart';

import 'core/services/desktop_window_service.dart';
import 'core/services/device_service.dart';
import 'core/storage/app_shared_preferences.dart';

/// Starts during bootstrap, but is deliberately not awaited before [runApp].
/// The splash waits before navigation while Flutter can render its first frame.
Future<bool>? startupAuthentication;
Future<AppConfigResponse?>? startupAppConfig;

Future init() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop: size/cửa sổ + tray. Không chặn khung hình đầu tiên.
  if (AppPlatform.isDesktop) {
    unawaited(DesktopWindowService.instance.init());
  }

  await AppSP.init();
  ServiceLocator serviceLocator = ServiceLocator();
  await serviceLocator.initialize();
  await DeviceService().getDeviceFingerprint();

  // Network availability must not gate the first frame.
  startupAuthentication = checkAndRefreshTokenOnStartup();
  startupAppConfig = fetchAppConfig().then<AppConfigResponse?>(
    (config) => config,
    onError: (Object error, StackTrace stackTrace) {
      debugPrint('Failed to fetch app config during startup: $error');
      return null;
    },
  );
}
