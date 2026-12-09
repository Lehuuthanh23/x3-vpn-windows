import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/responsive_config.dart';
import 'package:x3vpn/widgets/base_page.dart';

class HumbleMessageScreen extends StatefulWidget {
  final VoidCallback onThankYou;

  const HumbleMessageScreen({
    super.key,
    required this.onThankYou,
  });

  @override
  State<HumbleMessageScreen> createState() => _HumbleMessageScreenState();
}

class _HumbleMessageScreenState extends State<HumbleMessageScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _heartController;
  late AnimationController _sparkleController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _heartAnimation;
  late Animation<double> _sparkleAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _heartController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _sparkleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _heartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeInOut),
    );

    _sparkleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sparkleController, curve: Curves.linear),
    );

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      _scaleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _heartController.repeat(reverse: true);
      _sparkleController.repeat();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _heartController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BasePage(
      backgroundColor: context.appColors.pageBottom,
      safeAreaTop: false,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              decoration:
                  BoxDecoration(gradient: context.appColors.pageGradient),
              child: SafeArea(
                child: Stack(
                  children: [
                    // Animated sparkles background
                    _buildSparklesBackground(),

                    // Main content
                    Padding(
                      padding: context.responsiveSpacing(
                        defaultSpacing: const EdgeInsets.all(24),
                        seSpacing: const EdgeInsets.all(20),
                        plusSpacing: const EdgeInsets.all(22),
                        standardSpacing: const EdgeInsets.all(24),
                        largeSpacing: const EdgeInsets.all(26),
                        proSpacing: const EdgeInsets.all(24),
                        proMaxSpacing: const EdgeInsets.all(28),
                      ),
                      child: Column(
                        children: [
                          const Spacer(flex: 1),

                          // Heart icon with animation
                          AnimatedBuilder(
                            animation: _heartAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (_heartAnimation.value * 0.1),
                                child: Container(
                                  width: context.responsiveSize(
                                    defaultSize: 80,
                                    seSize: 70,
                                    plusSize: 75,
                                    standardSize: 78,
                                    largeSize: 82,
                                    proSize: 80,
                                    proMaxSize: 85,
                                  ),
                                  height: context.responsiveSize(
                                    defaultSize: 80,
                                    seSize: 70,
                                    plusSize: 75,
                                    standardSize: 78,
                                    largeSize: 82,
                                    proSize: 80,
                                    proMaxSize: 85,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        context.appColors.primary,
                                        context.appColors.cyan,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: context.appColors.cyan
                                            .withValues(alpha: .24),
                                        blurRadius: 28,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.favorite,
                                    color: context.appColors.textPrimary,
                                    size: 40,
                                  ),
                                ),
                              );
                            },
                          ),

                          SizedBox(
                              height: context.responsiveSize(
                            defaultSize: 32,
                            seSize: 24,
                            plusSize: 28,
                            standardSize: 30,
                            largeSize: 34,
                            proSize: 32,
                            proMaxSize: 36,
                          )),

                          // Main title
                          AnimatedBuilder(
                            animation: _scaleAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scaleAnimation.value,
                                child: Text(
                                  l10n.humbleMessageTitle,
                                  style: TextStyle(
                                    color: context.appColors.textPrimary,
                                    fontSize: context.responsiveFontSize(
                                      defaultSize: 28,
                                      seSize: 24,
                                      plusSize: 26,
                                      standardSize: 27,
                                      largeSize: 29,
                                      proSize: 28,
                                      proMaxSize: 30,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              );
                            },
                          ),

                          SizedBox(
                              height: context.responsiveSize(
                            defaultSize: 16,
                            seSize: 12,
                            plusSize: 14,
                            standardSize: 15,
                            largeSize: 17,
                            proSize: 16,
                            proMaxSize: 18,
                          )),

                          // Subtitle
                          Text(
                            l10n.humbleMessageSubtitle,
                            style: TextStyle(
                              color: context.appColors.cyan,
                              fontSize: context.responsiveFontSize(
                                defaultSize: 18,
                                seSize: 16,
                                plusSize: 17,
                                standardSize: 17.5,
                                largeSize: 18.5,
                                proSize: 18,
                                proMaxSize: 19,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(
                              height: context.responsiveSize(
                            defaultSize: 32,
                            seSize: 24,
                            plusSize: 28,
                            standardSize: 30,
                            largeSize: 34,
                            proSize: 32,
                            proMaxSize: 36,
                          )),

                          // Body text
                          Container(
                            padding: context.responsiveSpacing(
                              defaultSpacing: const EdgeInsets.all(20),
                              seSpacing: const EdgeInsets.all(16),
                              plusSpacing: const EdgeInsets.all(18),
                              standardSpacing: const EdgeInsets.all(19),
                              largeSpacing: const EdgeInsets.all(21),
                              proSpacing: const EdgeInsets.all(20),
                              proMaxSpacing: const EdgeInsets.all(22),
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  context.appColors.cardLight,
                                  context.appColors.card
                                ],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: context.appColors.cyan
                                    .withValues(alpha: .16),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.appColors.primary
                                      .withValues(alpha: .10),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Text(
                              l10n.humbleMessageBody,
                              style: TextStyle(
                                color: context.appColors.textSecondary,
                                fontSize: context.responsiveFontSize(
                                  defaultSize: 16,
                                  seSize: 14,
                                  plusSize: 15,
                                  standardSize: 15.5,
                                  largeSize: 16.5,
                                  proSize: 16,
                                  proMaxSize: 17,
                                ),
                                height: 1.5,
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          SizedBox(
                              height: context.responsiveSize(
                            defaultSize: 24,
                            seSize: 18,
                            plusSize: 20,
                            standardSize: 22,
                            largeSize: 25,
                            proSize: 24,
                            proMaxSize: 26,
                          )),

                          // Footer text
                          Text(
                            l10n.humbleMessageFooter,
                            style: TextStyle(
                              color: context.appColors.textTertiary,
                              fontSize: context.responsiveFontSize(
                                defaultSize: 14,
                                seSize: 12,
                                plusSize: 13,
                                standardSize: 13.5,
                                largeSize: 14.5,
                                proSize: 14,
                                proMaxSize: 15,
                              ),
                              fontStyle: FontStyle.italic,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const Spacer(flex: 2),

                          // Thank you button
                          Container(
                            width: double.infinity,
                            height: context.responsiveSize(
                              defaultSize: 56,
                              seSize: 48,
                              plusSize: 52,
                              standardSize: 54,
                              largeSize: 58,
                              proSize: 56,
                              proMaxSize: 60,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  context.appColors.primary,
                                  context.appColors.cyan
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: context.appColors.primary
                                      .withValues(alpha: .30),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  // Add haptic feedback
                                  HapticFeedback.lightImpact();
                                  widget.onThankYou();
                                },
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.favorite,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.thankYouButton,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: context.responsiveFontSize(
                                            defaultSize: 18,
                                            seSize: 16,
                                            plusSize: 17,
                                            standardSize: 17.5,
                                            largeSize: 18.5,
                                            proSize: 18,
                                            proMaxSize: 19,
                                          ),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                              height: context.responsiveSize(
                            defaultSize: 24,
                            seSize: 20,
                            plusSize: 22,
                            standardSize: 23,
                            largeSize: 25,
                            proSize: 24,
                            proMaxSize: 26,
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSparklesBackground() {
    return AnimatedBuilder(
      animation: _sparkleAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: SparklesPainter(_sparkleAnimation.value),
        );
      },
    );
  }
}

class SparklesPainter extends CustomPainter {
  final double animation;
  static final List<SparkleData> _sparkles = [];
  static final math.Random _random = math.Random();

  SparklesPainter(this.animation) {
    if (_sparkles.isEmpty) {
      // Generate sparkles
      for (int i = 0; i < 20; i++) {
        _sparkles.add(SparkleData(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size: _random.nextDouble() * 3 + 1,
          opacity: _random.nextDouble() * 0.5 + 0.2,
          speed: _random.nextDouble() * 0.5 + 0.3,
        ));
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final sparkle in _sparkles) {
      final x = sparkle.x * size.width;
      final y = sparkle.y * size.height;
      final animatedOpacity = sparkle.opacity *
          (0.5 + 0.5 * math.sin(animation * 2 * math.pi * sparkle.speed));

      paint.color = Colors.white.withValues(alpha: animatedOpacity);

      // Draw sparkle as a small star
      _drawStar(canvas, Offset(x, y), sparkle.size, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    const int points = 4;
    const double angle = math.pi / points;

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? size : size * 0.5;
      final x = center.dx + radius * math.cos(i * angle);
      final y = center.dy + radius * math.sin(i * angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SparklesPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class SparkleData {
  final double x;
  final double y;
  final double size;
  final double opacity;
  final double speed;

  SparkleData({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.speed,
  });
}
