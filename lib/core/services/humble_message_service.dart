import 'package:flutter/material.dart';
import 'package:x3vpn/pages/humble_message/humble_message_view.dart';

class HumbleMessageService {
  static final HumbleMessageService _instance =
      HumbleMessageService._internal();
  factory HumbleMessageService() => _instance;
  HumbleMessageService._internal();

  static Future<bool> maybeShowHumbleMessage(
    BuildContext context, {
    required VoidCallback onContinue,
  }) async {
    // 50% probability to show the screen
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (screenContext) => PopScope(
          canPop: false,
          child: HumbleMessageScreen(
            onThankYou: () {
              Navigator.of(screenContext).pop();
              onContinue();
            },
          ),
        ),
      ),
    );
    return true;
  }

  /// Force show the humble message screen (for testing or specific scenarios)
  static Future<void> showHumbleMessage(
    BuildContext context, {
    required VoidCallback onContinue,
  }) async {
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (screenContext) => PopScope(
          canPop: false,
          child: HumbleMessageScreen(
            onThankYou: () {
              Navigator.of(screenContext).pop();
              onContinue();
            },
          ),
        ),
      ),
    );
  }
}
