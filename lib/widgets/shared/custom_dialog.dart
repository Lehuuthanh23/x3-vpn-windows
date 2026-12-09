import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/widgets/custom_button.dart';

enum CustomDialogType { info, success, warning, error }

/// Shared entry point for every modal dialog in the app.
abstract final class CustomDialog {
  static Future<T?> _showRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    bool useRootNavigator = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: .48),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, __) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Builder(builder: builder),
      ),
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: .94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? message,
    Widget? content,
    WidgetBuilder? contentBuilder,
    IconData? icon,
    CustomDialogType type = CustomDialogType.info,
    String? primaryText,
    FutureOr<void> Function(BuildContext dialogContext)? onPrimary,
    T? primaryResult,
    String? secondaryText,
    FutureOr<void> Function(BuildContext dialogContext)? onSecondary,
    T? secondaryResult,
    bool barrierDismissible = true,
    bool useRootNavigator = true,
  }) {
    assert(message != null || content != null || contentBuilder != null);
    assert(content == null || contentBuilder == null);
    return _showRoute<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        final accent = _accent(colors, type);
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.separator),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .16),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon ?? _icon(type), color: accent, size: 23),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          title,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 19,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: contentBuilder?.call(dialogContext) ??
                        content ??
                        Text(
                          message ?? '',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 14,
                            height: 1.55,
                          ),
                        ),
                  ),
                ),
                if (primaryText != null || secondaryText != null) ...[
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      if (secondaryText != null)
                        Expanded(
                          child: CustomButton(
                            text: secondaryText,
                            variant: CustomButtonVariant.outline,
                            color: _buttonColor(type),
                            foregroundColor: accent,
                            borderColor: accent,
                            fullWidth: true,
                            onPressed: () async {
                              if (onSecondary != null) {
                                await onSecondary(dialogContext);
                              } else if (dialogContext.mounted) {
                                Navigator.of(dialogContext)
                                    .pop<T>(secondaryResult);
                              }
                            },
                          ),
                        ),
                      if (secondaryText != null && primaryText != null)
                        const SizedBox(width: 12),
                      if (primaryText != null)
                        Expanded(
                          child: CustomButton(
                            text: primaryText,
                            color: _buttonColor(type),
                            backgroundColor: accent,
                            foregroundColor: _foregroundFor(accent),
                            fullWidth: true,
                            onPressed: () async {
                              if (onPrimary != null) {
                                await onPrimary(dialogContext);
                              } else if (dialogContext.mounted) {
                                Navigator.of(dialogContext)
                                    .pop<T>(primaryResult);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Color _accent(AppColors colors, CustomDialogType type) =>
      switch (type) {
        CustomDialogType.info => colors.primary,
        CustomDialogType.success => colors.success,
        CustomDialogType.warning => colors.warning,
        CustomDialogType.error => colors.error,
      };

  static IconData _icon(CustomDialogType type) => switch (type) {
        CustomDialogType.info => Icons.info_outline_rounded,
        CustomDialogType.success => Icons.check_circle_outline_rounded,
        CustomDialogType.warning => Icons.warning_amber_rounded,
        CustomDialogType.error => Icons.error_outline_rounded,
      };

  static CustomButtonColor _buttonColor(CustomDialogType type) =>
      switch (type) {
        CustomDialogType.info => CustomButtonColor.primary,
        CustomDialogType.success => CustomButtonColor.secondary,
        CustomDialogType.warning => CustomButtonColor.warning,
        CustomDialogType.error => CustomButtonColor.danger,
      };

  static Color _foregroundFor(Color color) =>
      ThemeData.estimateBrightnessForColor(color) == Brightness.dark
          ? Colors.white
          : const Color(0xFF07152E);
}
