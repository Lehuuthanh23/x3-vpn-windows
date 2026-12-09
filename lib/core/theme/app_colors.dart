import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.pageTop,
    required this.pageMiddle,
    required this.pageBottom,
    required this.card,
    required this.cardLight,
    required this.primary,
    required this.primaryDark,
    required this.cyan,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.success,
    required this.warning,
    required this.error,
    required this.separator,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final Color pageTop;
  final Color pageMiddle;
  final Color pageBottom;
  final Color card;
  final Color cardLight;
  final Color primary;
  final Color primaryDark;
  final Color cyan;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color success;
  final Color warning;
  final Color error;
  final Color separator;
  final Color shimmerBase;
  final Color shimmerHighlight;

  static const dark = AppColors(
    pageTop: Color(0xFF0D1D42),
    pageMiddle: Color(0xFF071A3D),
    pageBottom: Color(0xFF030A1B),
    card: Color(0xFF142441),
    cardLight: Color(0xFF1B315A),
    primary: Color(0xFF2C5BB8),
    primaryDark: Color(0xFF2C5BB8),
    cyan: Color(0xFF35C4CC),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF9CB0D4),
    textTertiary: Color(0x80FFFFFF),
    success: Color(0xFF50F5A0),
    warning: Color(0xFFFFB547),
    error: Color(0xFFFF788F),
    separator: Color(0x1FFFFFFF),
    shimmerBase: Color(0xFF142441),
    shimmerHighlight: Color(0xFF294775),
  );

  static const light = AppColors(
    pageTop: Color(0xFFF7FAFF),
    pageMiddle: Color(0xFFEEF4FF),
    pageBottom: Color(0xFFE5EEFC),
    card: Colors.white,
    cardLight: Color(0xFFF2F6FF),
    primary: Color(0xFF0B63E5),
    primaryDark: Color(0xFF0649B3),
    cyan: Color(0xFF008EA8),
    textPrimary: Color(0xFF11203B),
    textSecondary: Color(0xFF526581),
    textTertiary: Color(0x99526581),
    success: Color(0xFF087F4F),
    warning: Color(0xFF9A5C00),
    error: Color(0xFFC52D49),
    separator: Color(0x1F24466F),
    shimmerBase: Color(0xFFDDE6F4),
    shimmerHighlight: Color(0xFFF8FAFF),
  );

  LinearGradient get pageGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [pageTop, pageMiddle, pageBottom],
        stops: const [0, .48, 1],
      );

  @override
  AppColors copyWith({
    Color? pageTop,
    Color? pageMiddle,
    Color? pageBottom,
    Color? card,
    Color? cardLight,
    Color? primary,
    Color? primaryDark,
    Color? cyan,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? success,
    Color? warning,
    Color? error,
    Color? separator,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) =>
      AppColors(
        pageTop: pageTop ?? this.pageTop,
        pageMiddle: pageMiddle ?? this.pageMiddle,
        pageBottom: pageBottom ?? this.pageBottom,
        card: card ?? this.card,
        cardLight: cardLight ?? this.cardLight,
        primary: primary ?? this.primary,
        primaryDark: primaryDark ?? this.primaryDark,
        cyan: cyan ?? this.cyan,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textTertiary: textTertiary ?? this.textTertiary,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        error: error ?? this.error,
        separator: separator ?? this.separator,
        shimmerBase: shimmerBase ?? this.shimmerBase,
        shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      );

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      pageTop: Color.lerp(pageTop, other.pageTop, t)!,
      pageMiddle: Color.lerp(pageMiddle, other.pageMiddle, t)!,
      pageBottom: Color.lerp(pageBottom, other.pageBottom, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardLight: Color.lerp(cardLight, other.cardLight, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      separator: Color.lerp(separator, other.separator, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}

extension AppThemeColors on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppColors.dark
          : AppColors.light);
}
