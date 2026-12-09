import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:x3vpn/pages/auth/privacy_onboarding/privacy_onboarding_logic.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/widgets/base_page.dart';
import 'package:x3vpn/core/utils/responsive_config.dart';

class PrivacyOnboardingScreen extends StatefulWidget {
  final VoidCallback? onNext;
  final VoidCallback? onSkip;

  const PrivacyOnboardingScreen({
    super.key,
    this.onNext,
    this.onSkip,
  });

  @override
  State<PrivacyOnboardingScreen> createState() =>
      _PrivacyOnboardingScreenState();
}

class _PrivacyOnboardingScreenState extends State<PrivacyOnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final PrivacyOnboardingLogic _logic;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<PrivacyOnboardingLogic>();

    // Single optimized animation controller
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));

    // Start animation immediately
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      backgroundColor: context.appColors.pageBottom,
      safeAreaTop: false,
      body: Stack(
        children: [
          // Animated geometric background
          _buildAnimatedBackground(),

          // Main content - simple fade only
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    // Simple static gradient - no expensive animations
    return Container(
      decoration: BoxDecoration(gradient: context.appColors.pageGradient),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(24),
        seSpacing: const EdgeInsets.all(20),
        plusSpacing: const EdgeInsets.all(22),
        standardSpacing: const EdgeInsets.all(22),
        largeSpacing: const EdgeInsets.all(24),
        proSpacing: const EdgeInsets.all(22),
        proMaxSpacing: const EdgeInsets.all(24),
      ),
      child: Column(
        children: [
          // Top header with branding
          _buildHeader(),

          // Main content card
          Expanded(
            child: Center(
              child: _buildPrivacyCard(),
            ),
          ),

          // Bottom navigation
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.only(top: 20, bottom: 40),
        seSpacing: const EdgeInsets.only(top: 16, bottom: 32),
        plusSpacing: const EdgeInsets.only(top: 18, bottom: 36),
        standardSpacing: const EdgeInsets.only(top: 18, bottom: 36),
        largeSpacing: const EdgeInsets.only(top: 20, bottom: 38),
        proSpacing: const EdgeInsets.only(top: 18, bottom: 36),
        proMaxSpacing: const EdgeInsets.only(top: 20, bottom: 40),
      ),
      child: Row(
        children: [
          // Mac-style window controls
          Row(
            children: [
              _buildWindowControl(context.appColors.success),
              const SizedBox(width: 8),
              _buildWindowControl(context.appColors.warning),
              const SizedBox(width: 8),
              _buildWindowControl(context.appColors.error),
            ],
          ),
          const SizedBox(width: 20),

          // X3VPN branding
          Text(
            'X3VPN',
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: context.responsiveFontSize(
                defaultSize: 18,
                seSize: 16,
                plusSize: 17,
                standardSize: 17,
                largeSize: 18,
                proSize: 17,
                proMaxSize: 18,
              ),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWindowControl(Color color) {
    return Container(
      width: context.responsiveSize(
        defaultSize: 12,
        seSize: 10,
        plusSize: 11,
        standardSize: 11,
        largeSize: 12,
        proSize: 11,
        proMaxSize: 12,
      ),
      height: context.responsiveSize(
        defaultSize: 12,
        seSize: 10,
        plusSize: 11,
        standardSize: 11,
        largeSize: 12,
        proSize: 11,
        proMaxSize: 12,
      ),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxWidth: context.responsiveSize(
          defaultSize: 400,
          seSize: 340,
          plusSize: 360,
          standardSize: 370,
          largeSize: 390,
          proSize: 380,
          proMaxSize: 400,
        ),
      ),
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(32),
        seSpacing: const EdgeInsets.all(24),
        plusSpacing: const EdgeInsets.all(28),
        standardSpacing: const EdgeInsets.all(28),
        largeSpacing: const EdgeInsets.all(30),
        proSpacing: const EdgeInsets.all(28),
        proMaxSpacing: const EdgeInsets.all(32),
      ),
      decoration: BoxDecoration(
        color: context.appColors.card.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header text
          Text(
            AppLocalizations.of(context).respectYourPrivacy,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: context.responsiveFontSize(
                defaultSize: 16,
                seSize: 14,
                plusSize: 15,
                standardSize: 15,
                largeSize: 16,
                proSize: 15,
                proMaxSize: 16,
              ),
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(
              height: context.responsiveSize(
            defaultSize: 20,
            seSize: 16,
            plusSize: 18,
            standardSize: 18,
            largeSize: 20,
            proSize: 18,
            proMaxSize: 20,
          )),

          // Main title
          Text(
            AppLocalizations.of(context).itsSimple,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: context.responsiveFontSize(
                defaultSize: 24,
                seSize: 20,
                plusSize: 22,
                standardSize: 22,
                largeSize: 24,
                proSize: 22,
                proMaxSize: 24,
              ),
              fontWeight: FontWeight.w600,
            ),
          ),

          // Subtitle
          Text(
            AppLocalizations.of(context).itsYourBusiness,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: context.responsiveFontSize(
                defaultSize: 24,
                seSize: 20,
                plusSize: 22,
                standardSize: 22,
                largeSize: 24,
                proSize: 22,
                proMaxSize: 24,
              ),
              fontWeight: FontWeight.w700,
            ),
          ),

          // Decorative underline
          Container(
            margin: EdgeInsets.only(
              top: context.responsiveSize(
                defaultSize: 12,
                seSize: 8,
                plusSize: 10,
                standardSize: 10,
                largeSize: 12,
                proSize: 10,
                proMaxSize: 12,
              ),
            ),
            height: 3,
            width: context.responsiveSize(
              defaultSize: 120,
              seSize: 100,
              plusSize: 110,
              standardSize: 110,
              largeSize: 115,
              proSize: 110,
              proMaxSize: 120,
            ),
            decoration: BoxDecoration(
              color: context.appColors.cyan,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          SizedBox(
              height: context.responsiveSize(
            defaultSize: 24,
            seSize: 20,
            plusSize: 22,
            standardSize: 22,
            largeSize: 24,
            proSize: 22,
            proMaxSize: 24,
          )),

          // Description text
          Text(
            AppLocalizations.of(context).privacyDescription,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: context.responsiveFontSize(
                defaultSize: 16,
                seSize: 14,
                plusSize: 15,
                standardSize: 15,
                largeSize: 16,
                proSize: 15,
                proMaxSize: 16,
              ),
              height: 1.6,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        // Handle swipe gesture
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -500) {
            // Swipe left - go next
            HapticFeedback.lightImpact();
            _logic.continueOnboarding(widget.onNext);
          } else if (details.primaryVelocity! > 500) {
            // Swipe right - skip or go back
            HapticFeedback.lightImpact();
            _logic.continueOnboarding(widget.onSkip);
          }
        }
      },
      child: Padding(
        padding: context.responsiveSpacing(
          defaultSpacing: const EdgeInsets.only(bottom: 40),
          seSpacing: const EdgeInsets.only(bottom: 32),
          plusSpacing: const EdgeInsets.only(bottom: 36),
          standardSpacing: const EdgeInsets.only(bottom: 36),
          largeSpacing: const EdgeInsets.only(bottom: 38),
          proSpacing: const EdgeInsets.only(bottom: 36),
          proMaxSpacing: const EdgeInsets.only(bottom: 40),
        ),
        child: Row(
          children: [
            const Spacer(),

            // Simple static button - no animations to save CPU
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                _logic.continueOnboarding(widget.onNext);
              },
              child: Container(
                padding: context.responsiveSpacing(
                  defaultSpacing:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  seSpacing:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  plusSpacing:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  standardSpacing:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  largeSpacing:
                      const EdgeInsets.symmetric(horizontal: 19, vertical: 12),
                  proSpacing:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  proMaxSpacing:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                decoration: BoxDecoration(
                  color: context.appColors.primary,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context).swipeForMore,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.responsiveFontSize(
                          defaultSize: 14,
                          seSize: 12,
                          plusSize: 13,
                          standardSize: 13,
                          largeSize: 14,
                          proSize: 13,
                          proMaxSize: 14,
                        ),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: context.responsiveSize(
                        defaultSize: 24,
                        seSize: 20,
                        plusSize: 22,
                        standardSize: 22,
                        largeSize: 23,
                        proSize: 22,
                        proMaxSize: 24,
                      ),
                      height: context.responsiveSize(
                        defaultSize: 24,
                        seSize: 20,
                        plusSize: 22,
                        standardSize: 22,
                        largeSize: 23,
                        proSize: 22,
                        proMaxSize: 24,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Removed expensive GeometricBackgroundPainter to improve performance
