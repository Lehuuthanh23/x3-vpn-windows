// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/routes/app_routes.dart';

import '../../core/theme/modern_colors.dart';

class NavigationItem {
  final String route;
  final String Function(BuildContext) labelBuilder;
  final String iconAsset;

  const NavigationItem({
    required this.route,
    required this.labelBuilder,
    required this.iconAsset,
  });
}

class CustomNavigationBar extends StatefulWidget {
  final String currentRoute;
  final ValueChanged<String> onRouteChanged;

  const CustomNavigationBar({
    super.key,
    required this.currentRoute,
    required this.onRouteChanged,
  });

  @override
  State<CustomNavigationBar> createState() => _CustomNavigationBarState();
}

class _CustomNavigationBarState extends State<CustomNavigationBar>
    with TickerProviderStateMixin {
  static const _animationDuration = Duration(milliseconds: 350);
  static const _navBarHeight = 84.0;
  static const _navItemWidth = 64.0;
  static const _centerButtonSize = 68.0;

  late final List<AnimationController> _itemControllers;

  List<NavigationItem> _getNavigationItems(BuildContext context) => [
        NavigationItem(
          route: AppRoutes.ipCheckScreen,
          labelBuilder: (context) => L10n.of(context).navIpCheck,
          iconAsset: 'assets/icon/ic_ip_check.svg',
        ),
        NavigationItem(
          route: AppRoutes.speedTestScreen,
          labelBuilder: (context) => L10n.of(context).speedTest,
          iconAsset: 'assets/icon/ic_speed_test.svg',
        ),
        NavigationItem(
          route: AppRoutes.vpnScreen,
          labelBuilder: (context) => L10n.of(context).navVpn,
          iconAsset: 'assets/icon/ic_ip_check.svg',
        ),
        NavigationItem(
          route: AppRoutes.packagesScreen,
          labelBuilder: (context) => L10n.of(context).navPackages,
          iconAsset: 'assets/icon/ic_package.svg',
        ),
        NavigationItem(
          route: AppRoutes.profileScreen,
          labelBuilder: (context) => L10n.of(context).navProfile,
          iconAsset: 'assets/icon/ic_account.svg',
        ),
      ];

  @override
  void initState() {
    super.initState();
    _itemControllers = List.generate(
      5,
      (_) => AnimationController(
        vsync: this,
        duration: _animationDuration,
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildNavItem(
    NavigationItem item,
    int index, {
    required double width,
  }) {
    final isSelected = widget.currentRoute == item.route;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onRouteChanged(item.route);
          _itemControllers[index].forward(from: 0).then((_) {
            if (mounted) _itemControllers[index].reverse();
          });
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: context.appColors.primary.withOpacity(.1),
        highlightColor: context.appColors.primary.withOpacity(.05),
        child: AnimatedBuilder(
          animation: _itemControllers[index],
          builder: (context, child) {
            final scale = 1 -
                (_itemControllers[index]
                        .drive(CurveTween(curve: Curves.easeOut))
                        .value *
                    .05);
            return Transform.scale(
              scale: scale,
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _NavItemIconContainer(
                      isSelected: isSelected,
                      iconAsset: item.iconAsset,
                    ),
                    const SizedBox(height: 5),
                    _NavItemLabel(
                      isSelected: isSelected,
                      label: item.labelBuilder(context),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigationItems = _getNavigationItems(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.appColors;

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Container(
          height: _navBarHeight + bottomInset,
          decoration: BoxDecoration(
            color: colors.card.withValues(alpha: isDark ? .88 : .85),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? .28 : .06),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: isDark ? .68 : .6),
                  border: Border(
                    top: BorderSide(
                      color: colors.separator,
                      width: .5,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth =
                            ((constraints.maxWidth - _navItemWidth) / 4)
                                .clamp(44.0, _navItemWidth);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildNavItem(
                              navigationItems[0],
                              0,
                              width: itemWidth,
                            ),
                            _buildNavItem(
                              navigationItems[1],
                              1,
                              width: itemWidth,
                            ),
                            const SizedBox(width: _navItemWidth),
                            _buildNavItem(
                              navigationItems[3],
                              3,
                              width: itemWidth,
                            ),
                            _buildNavItem(
                              navigationItems[4],
                              4,
                              width: itemWidth,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sits in the scaffold floating-action slot so the part of the circle that
/// rises above the bar is still hit-tested. A child of [bottomNavigationBar]
/// only receives taps inside that bar.
class CenterNavButton extends StatefulWidget {
  const CenterNavButton({
    super.key,
    required this.isSelected,
    required this.onPressed,
  });

  final bool isSelected;
  final VoidCallback onPressed;

  static const double size = _CustomNavigationBarState._centerButtonSize + 4;

  @override
  State<CenterNavButton> createState() => _CenterNavButtonState();
}

class _CenterNavButtonState extends State<CenterNavButton>
    with TickerProviderStateMixin {
  late final AnimationController _lottieController;
  late final AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _rippleController = AnimationController(
      vsync: this,
      duration: _CustomNavigationBarState._animationDuration,
    );
  }

  @override
  void dispose() {
    _lottieController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gradientStart = ModernColors.surfaceBadgeEnd;
    const gradientEnd = Color(0xFFF08A4B);
    const effectGlowBrand = ModernColors.surfaceBadgeEnd;
    const blurMd = 16.0;
    const topBorderWidth = 4.0;
    final buttonSize = CenterNavButton.size;

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.none,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          widget.onPressed();
          _lottieController
            ..reset()
            ..forward();
          _rippleController.forward(from: 0).then((_) {
            if (mounted) _rippleController.reverse();
          });
        },
        customBorder: const CircleBorder(),
        child: AnimatedBuilder(
          animation: Listenable.merge([_rippleController, _lottieController]),
          builder: (context, child) {
            final rippleScale = 1 + (_rippleController.value * .08);
            final pulseScale =
                1 + (math.sin(_lottieController.value * 2 * math.pi) * .02);

            return Transform.scale(
              scale: rippleScale * pulseScale,
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [gradientStart, gradientEnd],
                    stops: [.1464, .8536],
                  ),
                  border: Border.all(
                    color: ModernColors.surfacePremium,
                    width: topBorderWidth,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: effectGlowBrand.withValues(
                        alpha: widget.isSelected ? .55 : .4,
                      ),
                      blurRadius: blurMd,
                      spreadRadius: 0,
                      offset: Offset.zero,
                    ),
                  ],
                ),
                child: Center(
                  child: SizedBox(
                    width: _CustomNavigationBarState._centerButtonSize * .75,
                    height: _CustomNavigationBarState._centerButtonSize * .75,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: widget.isSelected ? 1 : .9,
                      child: Lottie.asset(
                        'assets/images/lottie/nav-center.json',
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Keeps the circle where it used to sit: 44px above the screen bottom,
/// including the home-indicator inset.
class CenterNavButtonLocation extends FloatingActionButtonLocation {
  const CenterNavButtonLocation();

  static const double _liftAboveSafeBottom = 44;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final Size size = geometry.floatingActionButtonSize;
    return Offset(
      (geometry.scaffoldSize.width - size.width) / 2,
      geometry.scaffoldSize.height -
          geometry.minViewPadding.bottom -
          _liftAboveSafeBottom -
          size.height,
    );
  }
}

class _NavItemIconContainer extends StatelessWidget {
  final bool isSelected;
  final String iconAsset;

  const _NavItemIconContainer({
    required this.isSelected,
    required this.iconAsset,
  });

  static const _iconSize = 22.0;
  static const _selectedIconSize = 22.0;
  static const _iconContainerSize = 44.0;
  static const _selectedIconContainerSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final size = isSelected ? _selectedIconSize : _iconSize;
    final iconColor = isSelected ? Colors.white : colors.textSecondary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      width: isSelected ? _selectedIconContainerSize : _iconContainerSize,
      height: isSelected ? _selectedIconContainerSize : _iconContainerSize,
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : Colors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
        border: isSelected
            ? Border.all(color: colors.primary.withOpacity(.3))
            : null,
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: child,
          ),
          child: SvgPicture.asset(
            iconAsset,
            key: ValueKey<bool>(isSelected),
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}

class _NavItemLabel extends StatelessWidget {
  final bool isSelected;
  final String label;

  const _NavItemLabel({
    required this.isSelected,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
      style: TextStyle(
        fontSize: 13,
        color: isSelected ? colors.cyan : colors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        letterSpacing: .1,
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
