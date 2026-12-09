import 'package:flutter/material.dart';
import 'dart:io';

/// 📱 Screen size categories for iPhone devices
enum IPhoneSize {
  se, // iPhone SE, 8 (375x667)
  plus, // iPhone 8 Plus (414x736)
  standard, // iPhone X, 12 mini (375x812)
  large, // iPhone 11, XR (414x896)
  pro, // iPhone 12 Pro, 13 Pro (390x844)
  proMax, // iPhone 12/13/14 Pro Max (428-430x926-932)
}

/// 🎯 Comprehensive iOS Responsive Design System
/// Handles all iPhone screen sizes from SE to Pro Max with precise measurements
class ResponsiveConfig {
  static bool get isIOS => Platform.isIOS;

  /// Ngưỡng chiều rộng để dùng layout desktop (sidebar) thay vì bottom bar.
  static const double desktopBreakpoint = 840;

  /// `true` khi cửa sổ/màn hình đủ rộng để dùng layout desktop.
  static bool isDesktopLayout(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  /// Chiều rộng tối đa cho vùng nội dung desktop để các card/form không bị
  /// giãn ngang hết cửa sổ lớn (khuyến nghị 760px).
  static double contentMaxWidth(BuildContext context) => 760;

  /// 📐 Detect iPhone size category based on screen dimensions
  static IPhoneSize getIPhoneSize(BuildContext context) {
    if (!isIOS) return IPhoneSize.standard;

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final shortSide = width < height ? width : height;
    final longSide = width > height ? width : height;

    // iPhone SE/8 (375x667) - Compact screens
    if (shortSide <= 375 && longSide <= 667) {
      return IPhoneSize.se;
    }

    // iPhone 8 Plus (414x736) - Plus size with home button
    if (shortSide <= 414 && longSide <= 736) {
      return IPhoneSize.plus;
    }

    // iPhone X/12 mini (375x812) - Standard modern size
    if (shortSide <= 375 && longSide <= 812) {
      return IPhoneSize.standard;
    }

    // iPhone 12 Pro (390x844) - Current standard Pro size
    if (shortSide <= 393 && longSide <= 852) {
      return IPhoneSize.pro;
    }

    // iPhone 11/XR (414x896) - Large standard size
    if (shortSide <= 414 && longSide <= 896) {
      return IPhoneSize.large;
    }

    // iPhone Pro Max (428-430x926-932) - Largest screens
    return IPhoneSize.proMax;
  }

  /// 🔧 Get responsive spacing based on iPhone size category
  static EdgeInsets getResponsiveSpacing(
    BuildContext context, {
    required EdgeInsets defaultSpacing,
    EdgeInsets? seSpacing,
    EdgeInsets? plusSpacing,
    EdgeInsets? standardSpacing,
    EdgeInsets? largeSpacing,
    EdgeInsets? proSpacing,
    EdgeInsets? proMaxSpacing,
  }) {
    if (!isIOS) return defaultSpacing;

    final size = getIPhoneSize(context);

    switch (size) {
      case IPhoneSize.se:
        return seSpacing ?? _scaleSpacing(defaultSpacing, 0.75);
      case IPhoneSize.plus:
        return plusSpacing ?? _scaleSpacing(defaultSpacing, 0.85);
      case IPhoneSize.standard:
        return standardSpacing ?? _scaleSpacing(defaultSpacing, 0.9);
      case IPhoneSize.large:
        return largeSpacing ?? _scaleSpacing(defaultSpacing, 0.95);
      case IPhoneSize.pro:
        return proSpacing ?? _scaleSpacing(defaultSpacing, 0.92);
      case IPhoneSize.proMax:
        return proMaxSpacing ?? defaultSpacing;
    }
  }

  /// 📏 Get responsive size values based on screen category
  static double getResponsiveSize(
    BuildContext context, {
    required double defaultSize,
    double? seSize,
    double? plusSize,
    double? standardSize,
    double? largeSize,
    double? proSize,
    double? proMaxSize,
  }) {
    if (!isIOS) return defaultSize;

    final size = getIPhoneSize(context);

    switch (size) {
      case IPhoneSize.se:
        return seSize ?? defaultSize * 0.8;
      case IPhoneSize.plus:
        return plusSize ?? defaultSize * 0.9;
      case IPhoneSize.standard:
        return standardSize ?? defaultSize * 0.95;
      case IPhoneSize.large:
        return largeSize ?? defaultSize * 0.98;
      case IPhoneSize.pro:
        return proSize ?? defaultSize * 0.96;
      case IPhoneSize.proMax:
        return proMaxSize ?? defaultSize;
    }
  }

  /// 📱 Get border radius - refined curves for modern design
  static BorderRadius getCardBorderRadius(BuildContext context) {
    final iPhoneSize = getIPhoneSize(context);
    switch (iPhoneSize) {
      case IPhoneSize.se:
        return BorderRadius.circular(20);
      case IPhoneSize.plus:
        return BorderRadius.circular(22);
      case IPhoneSize.standard:
        return BorderRadius.circular(24);
      case IPhoneSize.large:
        return BorderRadius.circular(24);
      case IPhoneSize.pro:
        return BorderRadius.circular(24);
      case IPhoneSize.proMax:
        return BorderRadius.circular(26);
    }
  }

  /// 🔤 Get responsive font size for text elements
  static double getResponsiveFontSize(
    BuildContext context, {
    required double defaultSize,
    double? seSize,
    double? plusSize,
    double? standardSize,
    double? largeSize,
    double? proSize,
    double? proMaxSize,
  }) {
    if (!isIOS) return defaultSize;

    final size = getIPhoneSize(context);

    switch (size) {
      case IPhoneSize.se:
        return seSize ?? defaultSize * 0.85;
      case IPhoneSize.plus:
        return plusSize ?? defaultSize * 0.92;
      case IPhoneSize.standard:
        return standardSize ?? defaultSize * 0.95;
      case IPhoneSize.large:
        return largeSize ?? defaultSize * 0.98;
      case IPhoneSize.pro:
        return proSize ?? defaultSize * 0.96;
      case IPhoneSize.proMax:
        return proMaxSize ?? defaultSize;
    }
  }

  /// 🛡️ Get optimized safe area padding considering notch and home indicator
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final padding = mediaQuery.padding;
    final size = getIPhoneSize(context);

    // Calculate additional padding based on device type
    double topExtra = 0;
    double bottomExtra = 0;

    switch (size) {
      case IPhoneSize.se:
      case IPhoneSize.plus:
        // Older devices with physical home button
        bottomExtra = 8;
        break;
      case IPhoneSize.standard:
      case IPhoneSize.large:
      case IPhoneSize.pro:
      case IPhoneSize.proMax:
        // Modern devices with home indicator
        bottomExtra = 12;
        break;
    }

    return EdgeInsets.only(
      top: padding.top + topExtra,
      bottom: padding.bottom + bottomExtra,
      left: padding.left,
      right: padding.right,
    );
  }

  /// 🎯 Card margin - refined spacing for elegant design
  static EdgeInsets getCardMargin(BuildContext context,
      {double? horizontal, double? vertical}) {
    final iPhoneSize = getIPhoneSize(context);
    switch (iPhoneSize) {
      case IPhoneSize.se:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 16, vertical: vertical ?? 8);
      case IPhoneSize.plus:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 20, vertical: vertical ?? 10);
      case IPhoneSize.standard:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 24, vertical: vertical ?? 12);
      case IPhoneSize.large:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 24, vertical: vertical ?? 12);
      case IPhoneSize.pro:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 24, vertical: vertical ?? 12);
      case IPhoneSize.proMax:
        return EdgeInsets.symmetric(
            horizontal: horizontal ?? 28, vertical: vertical ?? 14);
    }
  }

  /// ⚙️ Scale spacing values proportionally
  static EdgeInsets _scaleSpacing(EdgeInsets spacing, double scale) {
    return EdgeInsets.only(
      top: spacing.top * scale,
      bottom: spacing.bottom * scale,
      left: spacing.left * scale,
      right: spacing.right * scale,
    );
  }

  /// 🔘 Get optimized connect button size for each device
  static double getConnectButtonSize(BuildContext context) {
    return getResponsiveSize(
      context,
      defaultSize: 200,
      seSize: 160,
      plusSize: 175,
      standardSize: 180,
      largeSize: 190,
      proSize: 185,
      proMaxSize: 200,
    );
  }

  /// 📋 Get adaptive header height for optimal layout
  static double getHeaderHeight(BuildContext context) {
    return getResponsiveSize(
      context,
      defaultSize: 80,
      seSize: 65,
      plusSize: 70,
      standardSize: 72,
      largeSize: 75,
      proSize: 74,
      proMaxSize: 80,
    );
  }

  /// 📝 Get debug screen information
  static String getScreenInfo(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final iPhoneSize = getIPhoneSize(context);
    final safeArea = MediaQuery.of(context).padding;
    return 'Screen: ${size.width.toInt()}x${size.height.toInt()}, Type: $iPhoneSize, SafeArea: top=${safeArea.top.toInt()}, bottom=${safeArea.bottom.toInt()}';
  }
}

/// 🚀 Extension for convenient access to responsive values
extension ResponsiveContext on BuildContext {
  /// Get current iPhone size category
  IPhoneSize get iPhoneSize => ResponsiveConfig.getIPhoneSize(this);

  /// Check if running on iOS
  bool get isIOS => ResponsiveConfig.isIOS;

  /// Get responsive spacing with device-specific optimizations
  EdgeInsets responsiveSpacing({
    required EdgeInsets defaultSpacing,
    EdgeInsets? seSpacing,
    EdgeInsets? plusSpacing,
    EdgeInsets? standardSpacing,
    EdgeInsets? largeSpacing,
    EdgeInsets? proSpacing,
    EdgeInsets? proMaxSpacing,
  }) =>
      ResponsiveConfig.getResponsiveSpacing(
        this,
        defaultSpacing: defaultSpacing,
        seSpacing: seSpacing,
        plusSpacing: plusSpacing,
        standardSpacing: standardSpacing,
        largeSpacing: largeSpacing,
        proSpacing: proSpacing,
        proMaxSpacing: proMaxSpacing,
      );

  /// Get responsive size values
  double responsiveSize({
    required double defaultSize,
    double? seSize,
    double? plusSize,
    double? standardSize,
    double? largeSize,
    double? proSize,
    double? proMaxSize,
  }) =>
      ResponsiveConfig.getResponsiveSize(
        this,
        defaultSize: defaultSize,
        seSize: seSize,
        plusSize: plusSize,
        standardSize: standardSize,
        largeSize: largeSize,
        proSize: proSize,
        proMaxSize: proMaxSize,
      );

  /// Get responsive font sizes
  double responsiveFontSize({
    required double defaultSize,
    double? seSize,
    double? plusSize,
    double? standardSize,
    double? largeSize,
    double? proSize,
    double? proMaxSize,
  }) =>
      ResponsiveConfig.getResponsiveFontSize(
        this,
        defaultSize: defaultSize,
        seSize: seSize,
        plusSize: plusSize,
        standardSize: standardSize,
        largeSize: largeSize,
        proSize: proSize,
        proMaxSize: proMaxSize,
      );
}
