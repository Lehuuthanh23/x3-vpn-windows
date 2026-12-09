import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/theme/app_colors.dart';

class AnimatedGradientBackground extends StatelessWidget {
  final Widget? child;
  const AnimatedGradientBackground({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: isDark
              ? Lottie.asset(
                  'assets/animations/x3background.json',
                  fit: BoxFit.cover,
                  repeat: true,
                  animate: true,
                )
              : DecoratedBox(
                  decoration:
                      BoxDecoration(gradient: context.appColors.pageGradient),
                ),
        ),
        // Child widget on top of the animation
        if (child != null) child!,
      ],
    );
  }
}

/// Static version for maximum performance when animation is not needed
class StaticGradientBackground extends StatelessWidget {
  final Widget? child;
  const StaticGradientBackground({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: context.appColors.pageGradient,
      ),
      child: child,
    );
  }
}
