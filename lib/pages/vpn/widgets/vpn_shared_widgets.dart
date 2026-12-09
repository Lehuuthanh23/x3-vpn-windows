part of '../vpn_view.dart';

const _planCardGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0xFF2C5BB8), Color(0xFF2C5BB8), Color(0xFF2C5BB8)],
  stops: [0, 0.55, 1],
);

BoxDecoration _planCardDecoration({double radius = 24}) => BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: _planCardGradient,
      border: Border.all(color: Colors.white.withValues(alpha: .2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x592C5BB8),
          offset: Offset(0, 4),
          blurRadius: 24,
        ),
      ],
    );

class _PowerConnectButtonFace extends StatelessWidget {
  const _PowerConnectButtonFace({required this.label, required this.size});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    const glowColor = Color(0xFF4A90E2);
    const labelColor = Color(0xFF2DC3CC);

    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: glowColor.withValues(alpha: .5),
              blurRadius: size * .15,
            ),
          ],
        ),
        child: CustomPaint(
          painter: const _PowerButtonBackgroundPainter(),
          foregroundPainter: const _PowerButtonRingPainter(),
          child: ClipOval(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: size * .038,
                  left: size * .164,
                  width: size * .672,
                  height: size * .292,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.elliptical(size, size * .44),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: .2),
                          Colors.white.withValues(alpha: 0),
                        ],
                        stops: const [0, .75],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: size * .848,
                  height: size * .848,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF9096B9).withValues(alpha: .19),
                      width: math.max(1, size * .0045),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: size * .27,
                      height: size * .27,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                            child: SvgPicture.asset(
                              'assets/icon/ic_power.svg',
                              width: size * .27,
                              height: size * .27,
                              colorFilter: const ColorFilter.mode(
                                Color(0x9935C4CC),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          SvgPicture.asset(
                            'assets/icon/ic_power.svg',
                            width: size * .27,
                            height: size * .27,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: size * .012),
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        color: labelColor,
                        fontSize: size * .064,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        letterSpacing: size * .01,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PowerButtonBackgroundPainter extends CustomPainter {
  const _PowerButtonBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final button = Path()..addOval(bounds);
    final center = Offset(size.width * .5, size.height * .44);
    final radius = size.width * .5;

    canvas.clipPath(button);
    canvas.drawPath(button, Paint()..color = const Color(0xFF1C1F3B));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, .8);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const [
            Color(0xFF3A3D72),
            Color(0xFF262A52),
            Color(0xFF1C1F3B),
          ],
          const [0, .55, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PowerButtonBackgroundPainter oldDelegate) => false;
}

class _PowerButtonRingPainter extends CustomPainter {
  const _PowerButtonRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Paint()
        ..color = const Color(0xFF4A90E2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_PowerButtonRingPainter oldDelegate) => false;
}

class _SubscriptionLoadingSkeleton extends StatefulWidget {
  const _SubscriptionLoadingSkeleton();

  @override
  State<_SubscriptionLoadingSkeleton> createState() =>
      _SubscriptionLoadingSkeletonState();
}

class _SubscriptionLoadingSkeletonState
    extends State<_SubscriptionLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttonSize = context.responsiveSize(
      defaultSize: 200,
      seSize: 160,
      plusSize: 170,
      standardSize: 180,
      largeSize: 190,
      proSize: 185,
      proMaxSize: 200,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: _ShimmerPlaceholder(
                animationValue: _controller.value,
                width: double.infinity,
                height: context.responsiveSize(
                  defaultSize: 120,
                  seSize: 96,
                  plusSize: 104,
                  standardSize: 110,
                  largeSize: 116,
                  proSize: 112,
                  proMaxSize: 120,
                ),
                borderRadius: 24,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: _ShimmerPlaceholder(
                animationValue: _controller.value,
                width: buttonSize,
                height: buttonSize,
                isCircle: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder({
    required this.animationValue,
    required this.width,
    required this.height,
    this.borderRadius = 0,
    this.isCircle = false,
  });

  final double animationValue;
  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final shimmerPosition = -1.5 + (animationValue * 3);
    final colors = context.appColors;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment(shimmerPosition - 1, 0),
          end: Alignment(shimmerPosition + 1, 0),
          colors: [
            colors.shimmerBase,
            colors.shimmerHighlight,
            colors.shimmerBase,
          ],
          stops: const [0.2, 0.5, 0.8],
        ),
        border: Border.all(color: colors.separator),
      ),
    );
  }
}

// Widget helper để tạo hiệu ứng staggered animation
class AnimatedSlideFadeIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slideOffset;

  const AnimatedSlideFadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.slideOffset = 30.0,
  });

  @override
  State<AnimatedSlideFadeIn> createState() => _AnimatedSlideFadeInState();
}

class _AnimatedSlideFadeInState extends State<AnimatedSlideFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // OPTIMIZED: Use simpler curves to reduce CPU load
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear), // SIMPLER
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, widget.slideOffset / 100),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear), // SIMPLER
    );

    // OPTIMIZED: Longer delay to stagger animations better
    Future.delayed(widget.delay + Duration(milliseconds: 100), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    // 🎯 Responsive header with precise iPhone optimizations
    return Padding(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        seSpacing: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        plusSpacing: const EdgeInsets.fromLTRB(18, 6, 18, 6),
        standardSpacing: const EdgeInsets.fromLTRB(20, 7, 20, 7),
        largeSpacing: const EdgeInsets.fromLTRB(20, 7, 20, 7),
        proSpacing: const EdgeInsets.fromLTRB(20, 7, 20, 7),
        proMaxSpacing: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/images/lottie/logox3-app.json',
                  height: context.responsiveSize(
                    defaultSize: 48,
                    seSize: 38,
                    plusSize: 42,
                    standardSize: 44,
                    largeSize: 46,
                    proSize: 45,
                    proMaxSize: 48,
                  ),
                  fit: BoxFit.contain,
                  repeat: true,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _StatusIndicator(),
        ],
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator();

  @override
  Widget build(BuildContext context) {
    return _VpnLogicBuilder(
      builder: (context, state) {
        final isConnected = state.status.isConnected;
        final l10n = AppLocalizations.of(context);
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.responsiveSize(
              defaultSize: 16,
              seSize: 12,
              plusSize: 14,
              standardSize: 15,
              largeSize: 16,
              proSize: 15,
              proMaxSize: 16,
            ),
            vertical: context.responsiveSize(
              defaultSize: 8,
              seSize: 6,
              plusSize: 7,
              standardSize: 7,
              largeSize: 8,
              proSize: 7,
              proMaxSize: 8,
            ),
          ),
          decoration: BoxDecoration(
            color: isConnected ? Color(0xFFD4EFE6) : Color(0xFFFFD7CC),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isConnected ? Color(0xFF009363) : Color(0xFFB62A04),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isConnected ? l10n.protected : l10n.unProtected,
                style: TextStyle(
                  color: isConnected ? Color(0xFF009363) : Color(0xFFB62A04),
                  fontWeight: FontWeight.w600,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 12,
                    seSize: 10,
                    plusSize: 11,
                    standardSize: 11,
                    largeSize: 12,
                    proSize: 11,
                    proMaxSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LocationSelectorCard extends StatefulWidget {
  final Future<void> Function() onChangeServer;

  const _LocationSelectorCard({required this.onChangeServer});

  @override
  State<_LocationSelectorCard> createState() => _LocationSelectorCardState();
}

class _LocationSelectorCardState extends State<_LocationSelectorCard>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _glowController;

  // Uptime tracking is managed by HomeLogic.
  bool _wasConnected = false;

  // Debounce mechanism for CHANGE button
  DateTime? _lastTapTime;

  @override
  void initState() {
    super.initState();
    // OPTIMIZED: Much slower animations, less CPU usage
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60), // MUCH SLOWER: 20s -> 60s
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // SLOWER: 1.5s -> 3s
    )..repeat(reverse: true);

    // Initialize connection status check after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = Get.find<VpnLogic>();
      _handleConnectionStatusChange(state.status.isConnected);
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  // Connection status tracking only - timer logic is managed by HomeLogic.
  void _handleConnectionStatusChange(bool isConnected) {
    if (isConnected != _wasConnected) {
      _wasConnected = isConnected;
    }
  }

  @override
  void didUpdateWidget(covariant _LocationSelectorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check connection status when widget updates
    final isConnected = Get.find<VpnLogic>().status.isConnected;
    if (isConnected != _wasConnected) {
      _handleConnectionStatusChange(isConnected);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🎯 Responsive location card with iPhone-optimized spacing
    return _VpnLogicBuilder(
      builder: (context, state) {
        final isConnected = state.status.isConnected;

        return Container(
          width: double.infinity,
          margin: ResponsiveConfig.getCardMargin(context),
          child: _buildNeomorphicCard(context, state, isConnected),
        );
      },
    );
  }

  // 🏆 Build luxury premium flag container with diamond effects
  Widget _buildLuxuryCircuitFlagContainer(String flag, bool isConnected,
      Color highlightColor, BuildContext context) {
    final containerSize = context.responsiveSize(
      defaultSize: 52,
      seSize: 40,
      plusSize: 44,
      standardSize: 46,
      largeSize: 50,
      proSize: 48,
      proMaxSize: 52,
    );

    return SizedBox(
      width: containerSize,
      height: containerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Premium rotating golden circuit background
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * math.pi,
                child: CustomPaint(
                  size: Size(containerSize, containerSize),
                  painter: PremiumCircuitPainter(
                    color: highlightColor,
                    isConnected: isConnected,
                  ),
                ),
              );
            },
          ),

          // Luxury glowing flag with premium border
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return Container(
                width: containerSize * 0.75,
                height: containerSize * 0.75,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.card,
                  border: Border.all(
                    color: highlightColor.withValues(alpha: .65),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: highlightColor
                          .withOpacity(0.3 + 0.4 * _glowController.value),
                      blurRadius: 12 + 8 * _glowController.value,
                      spreadRadius: 2 + _glowController.value,
                    ),
                  ],
                ),
                child: Center(
                  child: Builder(
                    builder: (context) {
                      final fs = context.responsiveFontSize(
                        defaultSize: 28,
                        seSize: 22,
                        plusSize: 24,
                        standardSize: 25,
                        largeSize: 27,
                        proSize: 26,
                        proMaxSize: 28,
                      );
                      return Transform.translate(
                        offset: Offset(0, 0),
                        child: Text(
                          flag,
                          textAlign: TextAlign.center,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                          style: TextStyle(
                            fontSize: fs,
                            height: 1.0,
                            leadingDistribution: TextLeadingDistribution.even,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 🏆 Build premium luxury status indicator with golden effects
  Widget _buildPremiumStatusIndicator(
      bool isConnected, Color highlightColor, BuildContext context) {
    final statusColor = isConnected ? highlightColor : ModernColors.warning;

    return _VpnLogicBuilder(
      builder: (context, state) {
        return Row(
          children: [
            // Premium diamond status indicator
            AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  width: 10,
                  height: 10,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow
                      Container(
                        width: 12 + 4 * _glowController.value,
                        height: 12 + 4 * _glowController.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor
                              .withOpacity(0.2 + 0.3 * _glowController.value),
                        ),
                      ),
                      // Inner diamond
                      Icon(
                        Icons.diamond,
                        size: 10,
                        color: statusColor,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 8),

            // Premium status text - SaaS standard typography
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [statusColor, statusColor.withOpacity(0.7)],
              ).createShader(bounds),
              child: Text(
                isConnected
                    ? AppLocalizations.of(context).vipActive
                    : AppLocalizations.of(context).vipStandby,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 11,
                    seSize: 9,
                    plusSize: 10,
                    standardSize: 10,
                    largeSize: 11,
                    proSize: 10,
                    proMaxSize: 11,
                  ),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 🏆 Build premium luxury change button with diamond styling
  /// Builds the premium luxury server change button with VIP styling and animations.
  Widget _buildPremiumLuxuryButton(
      BuildContext context, bool isConnected, Color highlightColor) {
    return _VpnLogicBuilder(
      builder: (context, state) {
        final bool isLoading = state.isChangingServer;

        // Use the same compact change-IP control as the non-premium flow so
        // both plans have identical affordance and interaction feedback.
        return CustomButton(
          text: AppLocalizations.of(context).changeServerShort,
          fullWidth: true,
          height: context.responsiveSize(
            defaultSize: 36,
            seSize: 30,
            plusSize: 32,
            standardSize: 34,
            largeSize: 35,
            proSize: 34,
            proMaxSize: 36,
          ),
          isLoading: isLoading,
          variant: CustomButtonVariant.outline,
          backgroundColor: context.appColors.primary,
          foregroundColor: Colors.white,
          borderColor: context.appColors.cyan,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: TextStyle(
            fontSize: context.responsiveFontSize(
              defaultSize: 13,
              seSize: 11,
              plusSize: 11.5,
              standardSize: 12,
              largeSize: 12.5,
              proSize: 12,
              proMaxSize: 13,
            ),
            fontWeight: FontWeight.w600,
            letterSpacing: .2,
          ),
          onPressed: isLoading
              ? null
              : () async {
                  final now = DateTime.now();
                  if (_lastTapTime != null &&
                      now.difference(_lastTapTime!).inMilliseconds < 1000) {
                    return;
                  }
                  _lastTapTime = now;
                  await widget.onChangeServer();
                },
        );

        return MouseRegion(
          cursor: isLoading
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          child: GestureDetector(
            onTap: isLoading
                ? null
                : () async {
                    // Debounce: ignore taps within 1s window
                    final now = DateTime.now();
                    if (_lastTapTime != null &&
                        now.difference(_lastTapTime!).inMilliseconds < 1000)
                      return;
                    _lastTapTime = now;

                    await widget.onChangeServer();
                  },
            child: Semantics(
              button: true,
              enabled: !isLoading,
              label: AppLocalizations.of(context).changeVpnServerLabel,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: context.responsiveSpacing(
                  defaultSpacing:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  seSpacing:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  plusSpacing:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  standardSpacing:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  largeSpacing:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  proSpacing:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  proMaxSpacing:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                decoration: BoxDecoration(
                  gradient: isLoading
                      ? LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.2),
                            Colors.black.withOpacity(0.1)
                          ],
                        )
                      : LinearGradient(
                          colors: [
                            highlightColor.withOpacity(0.15),
                            highlightColor.withOpacity(0.05)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isLoading
                        ? highlightColor.withOpacity(0.3)
                        : highlightColor.withOpacity(0.7),
                    width: 1.5,
                  ),
                  boxShadow: [
                    if (!isLoading)
                      BoxShadow(
                        color: highlightColor.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: isLoading
                      ? SizedBox(
                          key: const ValueKey('loading'),
                          height: context.responsiveSize(
                            defaultSize: 24,
                            seSize: 18,
                            plusSize: 20,
                            standardSize: 22,
                            largeSize: 23,
                            proSize: 22,
                            proMaxSize: 24,
                          ),
                          width: context.responsiveSize(
                            defaultSize: 24,
                            seSize: 18,
                            plusSize: 20,
                            standardSize: 22,
                            largeSize: 23,
                            proSize: 22,
                            proMaxSize: 24,
                          ),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(highlightColor),
                          ),
                        )
                      : Row(
                          key: const ValueKey('change_button'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.diamond,
                              color: highlightColor,
                              size: context.responsiveSize(
                                defaultSize: 14,
                                seSize: 11,
                                plusSize: 12,
                                standardSize: 13,
                                largeSize: 14,
                                proSize: 13,
                                proMaxSize: 14,
                              ),
                            ),
                            SizedBox(
                                width: context.responsiveSize(
                              defaultSize: 4,
                              seSize: 3,
                              plusSize: 3,
                              standardSize: 4,
                              largeSize: 4,
                              proSize: 4,
                              proMaxSize: 4,
                            )),
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: [
                                  highlightColor,
                                  highlightColor.withOpacity(0.8)
                                ],
                              ).createShader(bounds),
                              child: Text(
                                AppLocalizations.of(context)
                                    .changeServerShort
                                    .toUpperCase(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: context.responsiveFontSize(
                                    defaultSize: 11,
                                    seSize: 9,
                                    plusSize: 10,
                                    standardSize: 10,
                                    largeSize: 11,
                                    proSize: 10,
                                    proMaxSize: 11,
                                  ),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Build metric item with tech style
  Widget _buildMetricItem(
      String label, String value, bool isConnected, Color highlightColor) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.appColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isConnected ? highlightColor : context.appColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'Courier',
          ),
        ),
      ],
    );
  }

  // Format uptime duration to display string (HH:MM:SS)
  String _formatUptime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  Widget _buildNeomorphicCard(
      BuildContext context, VpnLogic state, bool isConnected) {
    // 🏆 PREMIUM LUXURY COLOR SCHEME
    final highlightColor =
        isConnected ? context.appColors.success : context.appColors.primary;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Premium luxury background gradient
        Container(
          padding: context.responsiveSpacing(
            defaultSpacing: const EdgeInsets.all(24),
            seSpacing: const EdgeInsets.all(16),
            plusSpacing: const EdgeInsets.all(18),
            standardSpacing: const EdgeInsets.all(20),
            largeSpacing: const EdgeInsets.all(22),
            proSpacing: const EdgeInsets.all(20),
            proMaxSpacing: const EdgeInsets.all(24),
          ),
          decoration: _planCardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🏆 PREMIUM BADGE
              Row(
                children: [
                  // Premium badge - SaaS standard design
                  Container(
                    padding: context.responsiveSpacing(
                      defaultSpacing: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      seSpacing: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      plusSpacing: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      standardSpacing: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      largeSpacing: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      proSpacing: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      proMaxSpacing: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          ModernColors.surfaceBadgeStart,
                          ModernColors.surfaceBadgeEnd
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.diamond,
                          color: ModernColors.textOnBadge,
                          size: context.responsiveSize(
                            defaultSize: 12,
                            seSize: 10,
                            plusSize: 11,
                            standardSize: 12,
                            largeSize: 12,
                            proSize: 12,
                            proMaxSize: 13,
                          ),
                        ),
                        SizedBox(
                            width: context.responsiveSize(
                          defaultSize: 4,
                          seSize: 3,
                          plusSize: 3,
                          standardSize: 4,
                          largeSize: 4,
                          proSize: 4,
                          proMaxSize: 4,
                        )),
                        Text(
                          AppLocalizations.of(context).premiumLabel,
                          style: TextStyle(
                            color: ModernColors.textOnBadge,
                            fontSize: context.responsiveFontSize(
                              defaultSize: 10,
                              seSize: 8,
                              plusSize: 9,
                              standardSize: 10,
                              largeSize: 10,
                              proSize: 10,
                              proMaxSize: 11,
                            ),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // // PUBLIC IP DISPLAY
                  // _VpnLogicBuilder(
                  //   builder: (context, state) {
                  //     if (state.showPublicIp &&
                  //         state.publicIp != null &&
                  //         state.publicIp!.isNotEmpty) {
                  //       return Container(
                  //         margin: EdgeInsets.only(
                  //             left: context.responsiveSize(
                  //           defaultSize: 8,
                  //           seSize: 6,
                  //           plusSize: 7,
                  //           standardSize: 7,
                  //           largeSize: 8,
                  //           proSize: 7,
                  //           proMaxSize: 8,
                  //         )),
                  //         padding: context.responsiveSpacing(
                  //           defaultSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 8, vertical: 4),
                  //           seSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 6, vertical: 3),
                  //           plusSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 7, vertical: 3.5),
                  //           standardSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 7, vertical: 3.5),
                  //           largeSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 8, vertical: 4),
                  //           proSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 7, vertical: 3.5),
                  //           proMaxSpacing: const EdgeInsets.symmetric(
                  //               horizontal: 8, vertical: 4),
                  //         ),
                  //         decoration: BoxDecoration(
                  //           color: context.appColors.cardLight
                  //               .withValues(alpha: .78),
                  //           borderRadius: BorderRadius.circular(999),
                  //           border: Border.all(
                  //             color:
                  //                 context.appColors.cyan.withValues(alpha: .32),
                  //             width: 1,
                  //           ),
                  //         ),
                  //         child: Row(
                  //           mainAxisSize: MainAxisSize.min,
                  //           children: [
                  //             Icon(
                  //               Icons.public,
                  //               color: context.appColors.cyan,
                  //               size: context.responsiveSize(
                  //                 defaultSize: 11,
                  //                 seSize: 9,
                  //                 plusSize: 10,
                  //                 standardSize: 10,
                  //                 largeSize: 11,
                  //                 proSize: 10,
                  //                 proMaxSize: 11,
                  //               ),
                  //             ),
                  //             SizedBox(
                  //                 width: context.responsiveSize(
                  //               defaultSize: 4,
                  //               seSize: 3,
                  //               plusSize: 3,
                  //               standardSize: 4,
                  //               largeSize: 4,
                  //               proSize: 3,
                  //               proMaxSize: 4,
                  //             )),
                  //             Text(
                  //               state.publicIp!,
                  //               style: TextStyle(
                  //                 color: context.appColors.textSecondary,
                  //                 fontSize: context.responsiveFontSize(
                  //                   defaultSize: 9,
                  //                   seSize: 7,
                  //                   plusSize: 8,
                  //                   standardSize: 8.5,
                  //                   largeSize: 9,
                  //                   proSize: 8.5,
                  //                   proMaxSize: 9,
                  //                 ),
                  //                 fontWeight: FontWeight.w600,
                  //                 letterSpacing: 0.3,
                  //               ),
                  //               maxLines: 1,
                  //               overflow: TextOverflow.ellipsis,
                  //             ),
                  //           ],
                  //         ),
                  //       );
                  //     }
                  //     return const SizedBox.shrink();
                  //   },
                  // ),

                  // const Spacer(),

                  // _VpnLogicBuilder(
                  //   builder: (context, state) {
                  //     return _buildMetricItem(
                  //         AppLocalizations.of(context).uptimeLabel,
                  //         state.status.isConnected
                  //             ? _formatUptime(state.uptime)
                  //             : "00:00:00",
                  //         isConnected,
                  //         highlightColor);
                  //   },
                  // ),
                ],
              ),

              SizedBox(
                  height: context.responsiveSize(
                defaultSize: 20,
                seSize: 12,
                plusSize: 14,
                standardSize: 16,
                largeSize: 18,
                proSize: 16,
                proMaxSize: 20,
              )),

              // Premium server info section - Professional 2-tier layout
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Flag + Status + Change Button
                  Row(
                    children: [
                      // Flag container
                      _buildLuxuryCircuitFlagContainer(
                          state.selectedLocation.flag,
                          isConnected,
                          highlightColor,
                          context),
                      // SizedBox(
                      //     width: context.responsiveSize(
                      //   defaultSize: 12,
                      //   seSize: 8,
                      //   plusSize: 9,
                      //   standardSize: 10,
                      //   largeSize: 11,
                      //   proSize: 10,
                      //   proMaxSize: 12,
                      // )),

                      // Status indicator
                      _buildPremiumStatusIndicator(
                          isConnected, highlightColor, context),

                      // const Spacer(),
                      SizedBox(
                          width: context.responsiveSize(
                        defaultSize: 15,
                        seSize: 11,
                        plusSize: 12,
                        standardSize: 13,
                        largeSize: 14,
                        proSize: 13,
                        proMaxSize: 15,
                      )),
                      // Change button
                      Flexible(
                        child: _buildPremiumLuxuryButton(
                            context, isConnected, highlightColor),
                      ),
                    ],
                  ),

                  // SizedBox(
                  //     height: context.responsiveSize(
                  //   defaultSize: 12,
                  //   seSize: 8,
                  //   plusSize: 9,
                  //   standardSize: 10,
                  //   largeSize: 11,
                  //   proSize: 10,
                  //   proMaxSize: 12,
                  // )),
                ],
              ),

              // // Connection metrics with improved spacing
              // Padding(
              //   padding: EdgeInsets.only(
              //       top: context.responsiveSize(
              //     defaultSize: 16,
              //     seSize: 10,
              //     plusSize: 12,
              //     standardSize: 14,
              //     largeSize: 15,
              //     proSize: 14,
              //     proMaxSize: 16,
              //   )),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       _buildMetricItem(" ", " ", isConnected, highlightColor),
              //       _buildMetricItem(" ", " ", isConnected, highlightColor),
              //       // Read uptime directly from HomeLogic.
              //       _HomeLogicBuilder(
              //         builder: (context, state) {
              //           return _buildMetricItem(
              //               "UPTIME",
              //               state.status.isConnected
              //                   ? _formatUptime(state.uptime)
              //                   : "00:00:00",
              //               isConnected,
              //               highlightColor);
              //         },
              //       ),
              //     ],
              //   ),
              // ),

              // Copy WireGuard Config Button for Premium
            ],
          ),
        ),
      ],
    );
  }
}

// Free Plan Card Widget - Performance Optimized
