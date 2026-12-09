import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/theme/app_colors.dart';

/// 🎯 Reusable Loading Dialog Widget with Lottie Animation
/// Used for displaying loading states with customizable message and animation
class LoadingDialog extends StatelessWidget {
  static final Map<NavigatorState, DialogRoute<void>> _routes = {};
  final String? message;
  final String? animationAsset;
  final double? width;
  final double? height;

  const LoadingDialog({
    super.key,
    this.message,
    this.animationAsset = 'assets/animations/loading_animation.json',
    this.width = 120,
    this.height = 120,
  });

  /// 🎯 Static method to show loading dialog
  static void show(
    BuildContext context, {
    String? message,
    String? animationAsset = 'assets/animations/loading_animation.json',
    double? width = 120,
    double? height = 120,
  }) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (_routes.containsKey(navigator)) return;
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7), // Làm mờ background
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: LoadingDialog(
            message: message,
            animationAsset: animationAsset,
            width: width,
            height: height,
          ),
        );
      },
    );
    _routes[navigator] = route;
    navigator.push(route).whenComplete(() {
      if (identical(_routes[navigator], route)) _routes.remove(navigator);
    });
  }

  /// 🎯 Static method to hide loading dialog
  static void hide(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = _routes.remove(navigator);
    if (route != null && route.isActive) navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.appColors.separator),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Always try to load Lottie animation first, fallback to CircularProgressIndicator
            SizedBox(
              width: width,
              height: height,
              child: (animationAsset != null && animationAsset!.isNotEmpty)
                  ? Lottie.asset(
                      animationAsset!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to CircularProgressIndicator if Lottie fails to load
                        return const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.blue),
                        );
                      },
                    )
                  : const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              message ?? L10n.of(context).loadingDialogMessage,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎯 General Loading Dialog - For any use case
class GeneralLoadingDialog extends LoadingDialog {
  const GeneralLoadingDialog({
    super.key,
    super.message,
    super.animationAsset = 'assets/animations/loading_animation.json',
    super.width = 120,
    super.height = 120,
  });

  /// 🎯 Static method to show general loading
  static void show(
    BuildContext context, {
    String? message,
  }) {
    LoadingDialog.show(
      context,
      message: message,
      animationAsset: 'assets/animations/loading_animation.json',
    );
  }
}
