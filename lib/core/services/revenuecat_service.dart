/// RevenueCat (Purchases) initialisation helper
///
/// Call `RevenueCatService.instance.configure()` **once** early in your app
/// (e.g. before `runApp()` in `main.dart`).  After configuration you can use
/// the Purchases SDK through its `Purchases.shared` singleton anywhere else in
/// the codebase.
///
/// Keeping initialisation in a separate file keeps `main.dart` clean and
/// follows the single-responsibility principle.
///
/// NOTE: Replace the placeholder API keys below with your real public keys from
/// RevenueCat.  NEVER commit secrets to source control – use build-time
/// variables or a secure key-manager for production.

// import 'dart:io' slshow Platform;

// import 'package:flutter/foundation.dart';
// import 'package:purchases_flutter/purchases_flutter.dart';

// class RevenueCatService {
//   RevenueCatService._internal();

//   /// Singleton instance
//   static final RevenueCatService instance = RevenueCatService._internal();

//   /// Your public SDK keys (replace with real values or inject via env)
//   static const String _androidApiKey = '<ANDROID_PUBLIC_KEY>'; // Google Play
//   static const String _iosApiKey = 'appl_YEGHZkNAhFmNJLBEupmVCPzVmTI'; // App Store

//   bool _isConfigured = false;

//   /// Configures the Purchases SDK for the current platform.
//   /// Safe to call multiple times; only configures once.
//   Future<void> configure() async {
//     if (_isConfigured) return;

//     // Verbose logging in debug, quieter in release
//     await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.info);

//     late final PurchasesConfiguration configuration;

//     if (Platform.isAndroid) {
//       configuration = PurchasesConfiguration(_androidApiKey);
//     } else if (Platform.isIOS) {
//       configuration = PurchasesConfiguration(_iosApiKey);
//     } else {
//       throw UnsupportedError('RevenueCat unsupported on this platform');
//     }

//     await Purchases.configure(configuration);
//     _isConfigured = true;
//     print("RevenueCatService configured");
//   }
// }

// // await RevenueCatService.instance.configure();
