import 'package:flutter/material.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';

/// Backward-compatible facade. New code should call [CustomDialog.show]
/// directly so every modal uses the same structure and visual language.
@Deprecated('Use CustomDialog.show instead.')
abstract final class CustomConfirmDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? content,
    Widget? contentWidget,
    String? cancelText,
    String? confirmText,
    VoidCallback? onCancel,
    Future<void> Function()? onConfirm,
    Color confirmColor = Colors.redAccent,
    bool barrierDismissible = true,
  }) {
    return CustomDialog.show<T>(
      context: context,
      title: title,
      message: content,
      content: contentWidget,
      type:
          confirmText == null ? CustomDialogType.info : CustomDialogType.error,
      secondaryText: cancelText,
      onSecondary: onCancel == null ? null : (_) => onCancel(),
      primaryText: confirmText,
      onPrimary: onConfirm == null ? null : (_) => onConfirm(),
      barrierDismissible: barrierDismissible,
    );
  }
}
