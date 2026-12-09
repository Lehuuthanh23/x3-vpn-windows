import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:x3vpn/app.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/init.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System UI (status bar / navigation bar) chỉ tồn tại trên mobile;
  // trên Windows gọi này là no-op nên bỏ qua để không phụ thuộc channel.
  if (AppPlatform.isMobile) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  await init();
  runApp(const MyApp());
}
