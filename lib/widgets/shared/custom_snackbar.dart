import 'dart:async';

import 'package:flutter/material.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/widgets/custom_button.dart';

enum CustomSnackBarType { info, success, warning, error }

/// Unified transient feedback for the whole application.
abstract final class CustomSnackBar {
  static OverlayEntry? _currentEntry;
  static GlobalKey<_TopSnackBarState>? _currentKey;

  static void show(
    BuildContext context, {
    required String message,
    CustomSnackBarType type = CustomSnackBarType.info,
    IconData? icon,
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 4),
    EdgeInsetsGeometry margin =
        const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    double borderRadius = 16,
    Widget? richContent,
    String? actionLabel,
    VoidCallback? onAction,
    bool replaceCurrent = true,
  }) {
    if (!context.mounted) return;
    final colors = context.appColors;
    final accent = backgroundColor ?? _accent(colors, type);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Top banners are intentionally not queued. Keeping an old banner behind
    // a new one makes both unreadable, so `replaceCurrent` controls whether
    // the old banner exits gracefully or is removed immediately.
    if (_currentEntry != null) {
      if (replaceCurrent) {
        _removeCurrentImmediately();
      } else {
        _currentKey?.currentState?.dismiss();
      }
    }

    final key = GlobalKey<_TopSnackBarState>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _TopSnackBar(
        key: key,
        message: message,
        icon: icon ?? _icon(type),
        accent: accent,
        backgroundColor: colors.card,
        textColor: textColor ?? colors.textPrimary,
        duration: duration,
        margin: margin,
        borderRadius: borderRadius,
        richContent: richContent,
        actionLabel: actionLabel,
        onAction: onAction,
        onRemoved: () {
          if (entry.mounted) entry.remove();
          if (identical(_currentEntry, entry)) {
            _currentEntry = null;
            _currentKey = null;
          }
        },
      ),
    );
    _currentEntry = entry;
    _currentKey = key;
    overlay.insert(entry);
  }

  static void _removeCurrentImmediately() {
    final entry = _currentEntry;
    _currentEntry = null;
    _currentKey = null;
    if (entry?.mounted ?? false) entry!.remove();
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: CustomSnackBarType.success);

  static void warning(BuildContext context, String message) =>
      show(context, message: message, type: CustomSnackBarType.warning);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: CustomSnackBarType.error);

  static Color _accent(AppColors colors, CustomSnackBarType type) =>
      switch (type) {
        CustomSnackBarType.info => colors.primary,
        CustomSnackBarType.success => colors.success,
        CustomSnackBarType.warning => colors.warning,
        CustomSnackBarType.error => colors.error,
      };

  static IconData _icon(CustomSnackBarType type) => switch (type) {
        CustomSnackBarType.info => Icons.info_outline_rounded,
        CustomSnackBarType.success => Icons.check_circle_outline_rounded,
        CustomSnackBarType.warning => Icons.warning_amber_rounded,
        CustomSnackBarType.error => Icons.error_outline_rounded,
      };
}

@Deprecated('Use CustomSnackBar instead.')
typedef CustomSnackbar = CustomSnackBar;

class _TopSnackBar extends StatefulWidget {
  const _TopSnackBar({
    super.key,
    required this.message,
    required this.icon,
    required this.accent,
    required this.backgroundColor,
    required this.textColor,
    required this.duration,
    required this.margin,
    required this.borderRadius,
    required this.onRemoved,
    this.richContent,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final Color accent;
  final Color backgroundColor;
  final Color textColor;
  final Duration duration;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final Widget? richContent;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onRemoved;

  @override
  State<_TopSnackBar> createState() => _TopSnackBarState();
}

class _TopSnackBarState extends State<_TopSnackBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _timer;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.25),
      end: Offset.zero,
    ).animate(curvedAnimation);
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);
    _controller.forward();
    if (widget.duration > Duration.zero) {
      _timer = Timer(widget.duration, dismiss);
    }
  }

  Future<void> dismiss() async {
    if (_isClosing || !mounted) return;
    _isClosing = true;
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onRemoved();
  }

  void _handleAction() {
    widget.onAction?.call();
    dismiss();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        minimum: widget.margin.resolve(Directionality.of(context)),
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Dismissible(
              key: ValueKey(widget),
              direction: DismissDirection.up,
              dismissThresholds: const {DismissDirection.up: .28},
              movementDuration: const Duration(milliseconds: 180),
              resizeDuration: null,
              onDismissed: (_) {
                _isClosing = true;
                _timer?.cancel();
                widget.onRemoved();
              },
              child: Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.backgroundColor,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: widget.accent.withValues(alpha: .48),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .16),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: widget.accent.withValues(alpha: .13),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.accent,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: widget.richContent ??
                              Text(
                                widget.message,
                                style: TextStyle(
                                  color: widget.textColor,
                                  fontSize: 14,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                        ),
                        if (widget.actionLabel != null) ...[
                          const SizedBox(width: 8),
                          CustomButton(
                            text: widget.actionLabel!,
                            variant: CustomButtonVariant.outline,
                            fullWidth: false,
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            foregroundColor: widget.accent,
                            borderColor: widget.accent,
                            onPressed: _handleAction,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
