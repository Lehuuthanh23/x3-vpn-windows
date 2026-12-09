import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/app/app_binding.dart';
import 'package:x3vpn/app/const/app_constant.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/notifiers/locale/locale_notifier.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/routes/app_pages.dart';
import 'package:x3vpn/routes/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = LocaleNotifier.initialLocale();
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'GoogleSansFlex',
      scaffoldBackgroundColor: AppColors.dark.pageBottom,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.dark.primary,
        brightness: Brightness.dark,
        primary: AppColors.dark.primary,
        onPrimary: AppColors.dark.textPrimary,
        secondary: AppColors.dark.cyan,
        onSecondary: AppColors.dark.pageBottom,
        surface: AppColors.dark.card,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.dark.pageTop,
        foregroundColor: AppColors.dark.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardColor: AppColors.dark.card,
      extensions: const [AppColors.dark],
      useMaterial3: true,
    );

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstant.appName,
      initialRoute: AppRoutes.splashScreen,
      getPages: AppPages.routes,
      initialBinding: AppBinding(),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      locale: locale,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark,
    );
  }
}
