import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/pages/splash/splash_logic.dart';
import 'dart:math' as math;
import 'package:x3vpn/widgets/base_page.dart';

import '../../core/utils/responsive_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late AnimationController _glowController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _blurAnimation;
  late Animation<double> _particleAnimation;
  late Animation<double> _glowAnimation;

  late final SplashLogic _logic;

  @override
  void initState() {
    super.initState();

    _logic = Get.find<SplashLogic>();

    // Main animation controller - optimized for smooth sequence
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Particle effect controller - synchronized with main animation
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 1300),
      vsync: this,
    );

    // Glow effect controller - synchronized with main animation
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _setupAnimations();
    _startAnimation();
  }

  void _setupAnimations() {
    // 1. Anticipation phase (0-0.1): Quick scale down
    // 2. Main action (0.1-0.6): Ultra rapid scale up with ease out
    // 3. Overshoot & settle (0.6-1.0): Strong overshoot then settle

    _scaleAnimation = TweenSequence<double>([
      // Anticipation: slight scale down (0-10%)
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.95)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
      // Main action: explosive scale up (10-60%)
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.95, end: 2.2)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 50,
      ),
      // Overshoot and settle: bounce back to final size (60-100%)
      TweenSequenceItem(
        tween: Tween<double>(begin: 2.2, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 40,
      ),
    ]).animate(_mainController);

    // Opacity animation: fade in, hold, then smooth transition to final visibility
    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.0)
            .chain(CurveTween(curve: Curves.linear)),
        weight: 15,
      ),
    ]).animate(_mainController);

    // Motion blur animation: peaks during explosive growth
    _blurAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.0),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 15.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 15.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_mainController);

    // Particle explosion animation - synchronized with scale burst
    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particleController,
      curve: Curves.easeOutQuart,
    ));

    // Glow effect animation - explosive burst
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 2.5)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 2.5, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 50,
      ),
    ]).animate(_glowController);
  }

  Future<void> _startAnimation() async {
    // Slight initial delay to let preferences load
    await Future.delayed(const Duration(milliseconds: 100));

    // Start all animations
    _mainController.forward();

    // Start particle effect with the main animation
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _particleController.forward();
    });

    // Start glow effect slightly after for layered effect
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _glowController.forward();
    });

    // Navigate when animation is 100% complete
    _mainController.addListener(() {
      if (_mainController.value >= 1.0 && mounted) {
        _mainController.removeListener(() {});
        _navigateToNextScreen();
      }
    });
  }

  void _navigateToNextScreen() {
    _logic.openNextScreen();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = colors.cyan;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colors.pageBottom,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: BasePage(
        backgroundColor: colors.pageBottom,
        safeAreaTop: false,
        body: AnimatedBuilder(
          animation: Listenable.merge([
            _mainController,
            _particleController,
            _glowController,
          ]),
          builder: (context, child) {
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: colors.pageGradient),
                  ),
                ),
                if (_glowAnimation.value > 0)
                  Center(
                    child: Container(
                      width: 300 * _glowAnimation.value,
                      height: 300 * _glowAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(
                              alpha:
                                  (isDark ? .28 : .18) * _glowAnimation.value,
                            ),
                            colors.primary.withValues(
                              alpha:
                                  (isDark ? .10 : .07) * _glowAnimation.value,
                            ),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_particleAnimation.value > 0)
                  ...List.generate(
                    60,
                    (index) => _buildParticle(index, accent),
                  ),
                Center(
                  child: Lottie.asset(
                    'assets/images/lottie/logox3-app.json',
                    height: context.responsiveSize(
                      defaultSize: 58,
                      seSize: 48,
                      plusSize: 52,
                      standardSize: 54,
                      largeSize: 56,
                      proSize: 55,
                      proMaxSize: 58,
                    ),
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildParticle(int index, Color accent) {
    final random = math.Random(index);
    final angle = random.nextDouble() * 2 * math.pi;
    final distance = 100 + (random.nextDouble() * 200);
    final size = 2 + (random.nextDouble() * 4);

    final x = math.cos(angle) * distance * _particleAnimation.value;
    final y = math.sin(angle) * distance * _particleAnimation.value;

    return Positioned(
      left: MediaQuery.of(context).size.width / 2 + x - size / 2,
      top: MediaQuery.of(context).size.height / 2 + y - size / 2,
      child: Opacity(
        opacity: (1 - _particleAnimation.value).clamp(0.0, 1.0),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: .45),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
