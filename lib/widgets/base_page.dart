import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/widgets/touch_close_keyboard.dart';

import '../routes/app_navigator.dart';

class BasePage extends StatelessWidget {
  const BasePage({
    super.key,
    required this.body,
    this.showLeading = false,
    this.onLeadingTap,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions = const [],
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.showBottomNavigationBar = false,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.systemUiOverlayStyle,
    this.safeAreaBottom = false,
    this.bodyPadding,
    this.bottomNavBodyInset,
    this.showTime = false,
    this.centerTitle = false,
    this.titleColor,
    this.leadingIconColor,
    this.resizeToAvoidBottomInset = true,
    this.safeAreaTop = true,
    this.padding,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
  }) : assert(title == null || titleWidget == null);

  final Widget body;
  final bool showLeading;
  final VoidCallback? onLeadingTap;
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool showBottomNavigationBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final SystemUiOverlayStyle? systemUiOverlayStyle;
  final bool safeAreaBottom;
  final EdgeInsetsGeometry? bodyPadding;
  final double? bottomNavBodyInset;
  final bool showTime;
  final bool centerTitle;
  final Color? titleColor;
  final Color? leadingIconColor;
  final bool resizeToAvoidBottomInset;
  final bool safeAreaTop;
  final EdgeInsetsGeometry? padding;
  final bool extendBody;
  final bool extendBodyBehindAppBar;

  bool get _hasAppBar =>
      showLeading ||
      leading != null ||
      title != null ||
      titleWidget != null ||
      actions.isNotEmpty ||
      showTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final overlay = systemUiOverlayStyle ??
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: theme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: theme.brightness == Brightness.dark
              ? Brightness.dark
              : Brightness.light,
          systemNavigationBarColor: colors.pageBottom,
          systemNavigationBarIconBrightness: theme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
        );

    Widget pageBody = DecoratedBox(
      decoration: BoxDecoration(gradient: colors.pageGradient),
      child: SafeArea(
        top: safeAreaTop && !_hasAppBar,
        bottom: safeAreaBottom,
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: Padding(
            padding: bodyPadding ?? EdgeInsets.zero,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomNavBodyInset ?? 0),
              child: body,
            ),
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: TouchCloseSoftKeyboard(
        child: Scaffold(
          backgroundColor: backgroundColor ?? colors.pageBottom,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          extendBody: extendBody,
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          appBar: _hasAppBar ? _buildAppBar(context, overlay) : null,
          body: pageBody,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          bottomNavigationBar:
              showBottomNavigationBar ? bottomNavigationBar : null,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    SystemUiOverlayStyle overlay,
  ) {
    final colors = context.appColors;
    final effectiveLeading = leading ??
        (showLeading
            ? GestureDetector(
                onTap: onLeadingTap ?? AppNavigator.back,
                child: Container(
                  margin: const EdgeInsets.only(left: 16),
                  padding: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .2),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: .2), width: 1),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                ),
              )
            : showTime
                ? _TimeLabel(color: titleColor ?? colors.textPrimary)
                : null);

    return AppBar(
      backgroundColor: colors.pageTop,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: overlay,
      leading: effectiveLeading,
      leadingWidth: showTime && leading == null && !showLeading ? 76 : null,
      title: titleWidget ??
          (title == null
              ? null
              : Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor ?? colors.textPrimary,
                    fontSize: showLeading ? 15 : 24,
                    fontWeight: showLeading ? FontWeight.w600 : FontWeight.w700,
                    letterSpacing: -.4,
                  ),
                )),
      actions: actions,
    );
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          TimeOfDay.now().format(context),
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
