import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:x3vpn/core/theme/app_colors.dart';

enum CustomButtonVariant { basic, outline }

enum CustomButtonColor { primary, danger, warning, secondary }

/// Compatibility options for existing callers. Prefer the direct properties
/// on [CustomButton] for new code.
class CustomButtonOptions {
  final double? height;
  final TextStyle? textStyle;
  final double? elevation;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomButtonOptions({
    this.height,
    this.textStyle,
    this.elevation,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
  });
}

class CustomButton extends StatelessWidget {
  final String? text;
  final Widget? child;
  final FutureOr<void> Function()? onPressed;
  final CustomButtonVariant variant;
  final CustomButtonColor color;
  final bool isLoading;
  final bool fullWidth;
  final double? width;
  final double? height;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final double? elevation;
  final CustomButtonOptions? options;

  const CustomButton({
    super.key,
    this.text,
    this.child,
    this.onPressed,
    this.variant = CustomButtonVariant.basic,
    this.color = CustomButtonColor.primary,
    this.isLoading = false,
    this.fullWidth = true,
    this.width,
    this.height,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.borderRadius,
    this.textStyle,
    this.elevation,
    this.options,
  }) : assert(text != null || child != null);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final legacy = options;
    final accent = backgroundColor ??
        legacy?.backgroundColor ??
        _semanticColor(colors, color);
    final foreground = foregroundColor ??
        legacy?.foregroundColor ??
        (variant == CustomButtonVariant.outline
            ? accent
            : _foregroundFor(accent));
    final effectiveHeight = height ?? legacy?.height ?? 50;
    final effectiveRadius = BorderRadius.circular(999);
    // borderRadius ?? legacy?.borderRadius ?? BorderRadius.circular(14);
    final effectiveTextStyle = (textStyle ??
            legacy?.textStyle ??
            GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600))
        .copyWith(color: foreground);
    final effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    final callback = isLoading || onPressed == null
        ? null
        : () async => await onPressed?.call();
    final content = _buildContent(foreground, effectiveTextStyle);

    final button = switch (variant) {
      CustomButtonVariant.basic => FilledButton(
          onPressed: callback,
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: foreground,
            disabledBackgroundColor: accent.withValues(alpha: .46),
            disabledForegroundColor: foreground.withValues(alpha: .72),
            elevation: elevation ?? legacy?.elevation ?? 0,
            padding: effectivePadding,
            shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
            textStyle: effectiveTextStyle,
          ),
          child: content,
        ),
      CustomButtonVariant.outline => OutlinedButton(
          onPressed: callback,
          style: OutlinedButton.styleFrom(
            foregroundColor: foreground,
            backgroundColor: backgroundColor ??
                legacy?.backgroundColor ??
                Colors.transparent,
            disabledForegroundColor: foreground.withValues(alpha: .48),
            side: BorderSide(
              color: (borderColor ?? accent)
                  .withValues(alpha: callback == null ? .32 : .72),
            ),
            elevation: elevation ?? legacy?.elevation ?? 0,
            padding: effectivePadding,
            shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
            textStyle: effectiveTextStyle,
          ),
          child: content,
        ),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: effectiveHeight,
        maxWidth: fullWidth ? double.infinity : width ?? double.infinity,
        minWidth: fullWidth ? double.infinity : (width ?? 0),
      ),
      child: button,
    );
  }

  Widget _buildContent(Color foreground, TextStyle effectiveTextStyle) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: foreground,
        ),
      );
    }
    if (child != null) return child!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          IconTheme(
            data: IconThemeData(color: foreground, size: 20),
            child: icon!,
          ),
          const SizedBox(width: 9),
        ],
        Flexible(
          child: Text(
            text ?? '',
            maxLines: 2,
            softWrap: true,
            textAlign: TextAlign.center,
            style: effectiveTextStyle.copyWith(height: 1.25),
          ),
        ),
      ],
    );
  }

  static Color _semanticColor(AppColors colors, CustomButtonColor color) =>
      switch (color) {
        CustomButtonColor.primary => colors.primary,
        CustomButtonColor.danger => colors.error,
        CustomButtonColor.warning => colors.warning,
        CustomButtonColor.secondary => colors.textSecondary,
      };

  static Color _foregroundFor(Color color) =>
      ThemeData.estimateBrightnessForColor(color) == Brightness.dark
          ? Colors.white
          : const Color(0xFF07152E);
}
