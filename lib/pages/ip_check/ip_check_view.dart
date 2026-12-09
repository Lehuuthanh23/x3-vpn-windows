import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/responsive_config.dart';
import 'package:x3vpn/pages/ip_check/ip_check_logic.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

/// iOS-specific spacing constants following Apple's Human Interface Guidelines
class iOSSpacing {
  static const double xs = 4.0; // Extra small
  static const double sm = 8.0; // Small
  static const double md = 16.0; // Medium (iOS standard)
  static const double lg = 20.0; // Large
  static const double xl = 24.0; // Extra large
  static const double xxl = 32.0; // Double extra large

  // iOS-specific spacing
  static const double cardPadding = 16.0;
  static const double sectionSpacing = 24.0;
  static const double elementSpacing = 12.0;
}

class QuickTestScreen extends StatefulWidget {
  const QuickTestScreen({super.key});

  @override
  State<QuickTestScreen> createState() => _QuickTestScreenState();
}

class _QuickTestScreenState extends State<QuickTestScreen> {
  late final IpCheckLogic _logic;

  String? get _ip => _logic.ip;
  bool get _isLoading => _logic.isLoading;
  String? get _error => _logic.error;
  int get _currentCheckStep => _logic.currentCheckStep;
  List<String> get _checkSteps => _logic.checkSteps;

  VpnConnectionStatus? _previousConnectionStatus;
  Worker? _homeWorker;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<IpCheckLogic>();

    // Initialize localized strings after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        _logic.setCheckSteps(l10n);
        // Start the checking process after localization is ready
        _triggerIpFetch();
      }
    });

    // Get initial state
    final vpnLogic = Get.find<VpnLogic>();
    _previousConnectionStatus = vpnLogic.status;

    // Listen for VPN state changes.
    _homeWorker = ever<int>(vpnLogic.revision, (_) {
      if (!mounted || _logic.isLoading) return;

      // Only trigger IP fetch when connection status changes
      if (vpnLogic.status != _previousConnectionStatus) {
        _previousConnectionStatus = vpnLogic.status;
        _triggerIpFetch();
      }
    });
  }

  @override
  void dispose() {
    _homeWorker?.dispose();
    super.dispose();
  }

  Future<void> _triggerIpFetch() => _logic.refreshIp(
        cannotConnectMessage: AppLocalizations.of(context).cannotConnectService,
      );

  @override
  Widget build(BuildContext context) {
    // 🎯 Advanced responsive configuration for all iPhone sizes
    final screenInfo = ResponsiveConfig.getScreenInfo(context);
    debugPrint('📱 [QuickTestScreen] $screenInfo');

    final vpnLogic = Get.find<VpnLogic>();
    return GetBuilder<IpCheckLogic>(
      autoRemove: false, // The route binding owns the controller, not this tab.
      builder: (_) => Obx(
        () {
          vpnLogic.revision.value;
          return BasePage(
            backgroundColor: context.appColors.pageBottom,
            title: AppLocalizations.of(context).connectionAnalysis,
            centerTitle: true,
            actions: [
              if (!_isLoading)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    onPressed: _triggerIpFetch,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ),
            ],
            body: DecoratedBox(
              decoration: BoxDecoration(
                gradient: context.appColors.pageGradient,
              ),
              child: SafeArea(
                top: false,
                child: _isLoading
                    ? _buildResponsiveLoadingView(context)
                    : _error != null
                        ? _buildResponsiveErrorView(context)
                        : _buildResponsiveResultsView(context, vpnLogic),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Modern SaaS Interface - Polished & Professional (với Responsive Fix)
  Widget _buildResponsiveLoadingView(BuildContext context) {
    final totalSteps = _checkSteps.length;
    final currentProgress = totalSteps == 0
        ? 0.0
        : (_currentCheckStep / totalSteps).clamp(0.0, 1.0);
    final progressPercentage = (currentProgress * 100).round();

    return SafeArea(
      child: SingleChildScrollView(
        padding: context.responsiveSpacing(
          defaultSpacing:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          seSpacing: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          plusSpacing: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          standardSpacing:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          largeSpacing:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          proSpacing: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          proMaxSpacing:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildScanningHero(context, progressPercentage),
            const SizedBox(height: 14),
            // Interactive progress visualization
            _buildInteractiveProgress(
                context, currentProgress, progressPercentage),
            SizedBox(
                height: context.responsiveSize(
              defaultSize: 16,
              seSize: 12,
              plusSize: 14,
              standardSize: 14,
              largeSize: 18,
              proSize: 18,
              proMaxSize: 20,
            )),
            // Enhanced timeline with status cards
            _buildEnhancedTimeline(context),
            // Bottom padding for safe scrolling
            SizedBox(
                height: context.responsiveSize(
              defaultSize: 12,
              seSize: 8,
              plusSize: 10,
              standardSize: 10,
              largeSize: 14,
              proSize: 14,
              proMaxSize: 16,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildScanningHero(BuildContext context, int percentage) {
    final l10n = AppLocalizations.of(context);
    final stepIndex = _currentCheckStep
        .clamp(0, (_checkSteps.length - 1).clamp(0, _checkSteps.length))
        .toInt();
    final activeStep =
        _checkSteps.isEmpty ? l10n.analyzingConnection : _checkSteps[stepIndex];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.appColors.cardLight, context.appColors.card],
        ),
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: context.appColors.cyan.withValues(alpha: .20)),
        boxShadow: [
          BoxShadow(
            color: context.appColors.primary.withValues(alpha: .12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    backgroundColor: context.appColors.separator,
                    valueColor: AlwaysStoppedAnimation(context.appColors.cyan),
                  ),
                ),
                Text(
                  '$percentage%',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.analyzingConnection,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: Text(
                    activeStep,
                    key: ValueKey(activeStep),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.appColors.cyan,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.radar_rounded, color: context.appColors.cyan, size: 26),
        ],
      ),
    );
  }

  /// Premium Interactive Progress - Chỉn chu & Đẹp mắt
  Widget _buildInteractiveProgress(
      BuildContext context, double progress, int percentage) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(18),
        seSpacing: const EdgeInsets.all(12),
        plusSpacing: const EdgeInsets.all(14),
        standardSpacing: const EdgeInsets.all(16),
        largeSpacing: const EdgeInsets.all(18),
        proSpacing: const EdgeInsets.all(18),
        proMaxSpacing: const EdgeInsets.all(20),
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColors.card.withOpacity(0.95),
            context.appColors.cardLight.withOpacity(0.85),
            context.appColors.card.withOpacity(0.90),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.appColors.primary.withOpacity(0.06),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: context.appColors.primary.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Premium progress header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.analysisProgress,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: context.responsiveFontSize(
                          defaultSize: 18,
                          seSize: 16,
                          plusSize: 17,
                          standardSize: 17,
                          largeSize: 18,
                          proSize: 18,
                          proMaxSize: 18,
                        ),
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(
                        height: context.responsiveSize(
                      defaultSize: 4,
                      seSize: 2,
                      plusSize: 3,
                      standardSize: 3,
                      largeSize: 4,
                      proSize: 4,
                      proMaxSize: 4,
                    )),
                    Text(
                      '${_currentCheckStep} / ${_checkSteps.length} • $percentage%',
                      style: TextStyle(
                        color: context.appColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: context.responsiveFontSize(
                          defaultSize: 14,
                          seSize: 12,
                          plusSize: 13,
                          standardSize: 13,
                          largeSize: 14,
                          proSize: 14,
                          proMaxSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Circular progress indicator
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: context.responsiveSize(
                      defaultSize: 56,
                      seSize: 48,
                      plusSize: 52,
                      standardSize: 54,
                      largeSize: 56,
                      proSize: 56,
                      proMaxSize: 58,
                    ),
                    height: context.responsiveSize(
                      defaultSize: 56,
                      seSize: 48,
                      plusSize: 52,
                      standardSize: 54,
                      largeSize: 56,
                      proSize: 56,
                      proMaxSize: 58,
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 1200),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 4,
                          backgroundColor:
                              context.appColors.cardLight.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation(
                            LinearGradient(
                              colors: [
                                context.appColors.primary,
                                context.appColors.cyan
                              ],
                            ).colors.first,
                          ),
                        );
                      },
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      color: context.appColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: context.responsiveFontSize(
                        defaultSize: 16,
                        seSize: 14,
                        plusSize: 15,
                        standardSize: 15,
                        largeSize: 16,
                        proSize: 16,
                        proMaxSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 24,
            seSize: 16,
            plusSize: 18,
            standardSize: 20,
            largeSize: 22,
            proSize: 24,
            proMaxSize: 24,
          )),
          // Enhanced linear progress with markers
          _buildPremiumLinearProgress(context, progress),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 16,
            seSize: 12,
            plusSize: 14,
            standardSize: 14,
            largeSize: 16,
            proSize: 16,
            proMaxSize: 16,
          )),
          // Step indicators row
          _buildStepIndicators(context),
        ],
      ),
    );
  }

  /// Premium linear progress bar with sophisticated styling
  Widget _buildPremiumLinearProgress(BuildContext context, double progress) {
    return Container(
      height: context.responsiveSize(
        defaultSize: 12,
        seSize: 10,
        plusSize: 11,
        standardSize: 11,
        largeSize: 12,
        proSize: 12,
        proMaxSize: 12,
      ),
      decoration: BoxDecoration(
        color: context.appColors.cardLight.withOpacity(0.4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: context.appColors.separator.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            // Background shimmer effect
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    context.appColors.cardLight.withOpacity(0.2),
                    context.appColors.cardLight.withOpacity(0.1),
                    context.appColors.cardLight.withOpacity(0.2),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
            // Animated progress fill
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          context.appColors.primary,
                          context.appColors.cyan,
                          context.appColors.primary.withOpacity(0.8),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: context.appColors.primary.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Subtle highlight overlay
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.transparent,
                    Colors.black.withOpacity(0.05),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Step indicators with responsive design
  Widget _buildStepIndicators(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final stepWidth = availableWidth / _checkSteps.length;

        return Row(
          children: List.generate(_checkSteps.length, (index) {
            final isCompleted = index < _currentCheckStep;
            final isCurrent = index == _currentCheckStep;

            return Container(
              width: stepWidth,
              child: Column(
                children: [
                  // Step marker
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: context.responsiveSize(
                      defaultSize: 16,
                      seSize: 12,
                      plusSize: 14,
                      standardSize: 14,
                      largeSize: 16,
                      proSize: 16,
                      proMaxSize: 16,
                    ),
                    height: context.responsiveSize(
                      defaultSize: 16,
                      seSize: 12,
                      plusSize: 14,
                      standardSize: 14,
                      largeSize: 16,
                      proSize: 16,
                      proMaxSize: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? context.appColors.success
                          : isCurrent
                              ? context.appColors.primary
                              : context.appColors.textTertiary.withOpacity(0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 1.5,
                      ),
                      boxShadow: [
                        if (isCurrent)
                          BoxShadow(
                            color: context.appColors.primary.withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                      ],
                    ),
                    child: Center(
                      child: isCompleted
                          ? Icon(
                              Icons.check,
                              color: Colors.white,
                              size: context.responsiveSize(
                                defaultSize: 10,
                                seSize: 8,
                                plusSize: 9,
                                standardSize: 9,
                                largeSize: 10,
                                proSize: 10,
                                proMaxSize: 10,
                              ),
                            )
                          : isCurrent
                              ? SizedBox(
                                  width: context.responsiveSize(
                                    defaultSize: 8,
                                    seSize: 6,
                                    plusSize: 7,
                                    standardSize: 7,
                                    largeSize: 8,
                                    proSize: 8,
                                    proMaxSize: 8,
                                  ),
                                  height: context.responsiveSize(
                                    defaultSize: 8,
                                    seSize: 6,
                                    plusSize: 7,
                                    standardSize: 7,
                                    largeSize: 8,
                                    proSize: 8,
                                    proMaxSize: 8,
                                  ),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : null,
                    ),
                  ),
                  SizedBox(
                      height: context.responsiveSize(
                    defaultSize: 8,
                    seSize: 6,
                    plusSize: 7,
                    standardSize: 7,
                    largeSize: 8,
                    proSize: 8,
                    proMaxSize: 8,
                  )),
                  // Step number
                  Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isCompleted
                          ? context.appColors.success
                          : isCurrent
                              ? context.appColors.primary
                              : context.appColors.textTertiary,
                      fontSize: context.responsiveFontSize(
                        defaultSize: 12,
                        seSize: 10,
                        plusSize: 11,
                        standardSize: 11,
                        largeSize: 12,
                        proSize: 12,
                        proMaxSize: 12,
                      ),
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  /// Enhanced timeline with status cards
  Widget _buildEnhancedTimeline(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.card.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.appColors.separator.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: List.generate(_checkSteps.length, (index) {
          final status = index < _currentCheckStep
              ? StepStatus.done
              : index == _currentCheckStep
                  ? StepStatus.inProgress
                  : StepStatus.pending;
          final text = _checkSteps.isNotEmpty && index < _checkSteps.length
              ? _checkSteps[index]
              : '';
          final isLast = index == _checkSteps.length - 1;

          return _buildEnhancedTimelineItem(
              context, text, status, index, isLast, l10n);
        }),
      ),
    );
  }

  /// Enhanced timeline item with status card
  Widget _buildEnhancedTimelineItem(BuildContext context, String text,
      StepStatus status, int index, bool isLast, AppLocalizations l10n) {
    final Color statusColor;
    final Widget statusIcon;
    final String statusText;

    switch (status) {
      case StepStatus.done:
        statusColor = context.appColors.success;
        statusIcon =
            Icon(Icons.check_circle_rounded, color: statusColor, size: 20);
        statusText = l10n.completed;
        break;
      case StepStatus.inProgress:
        statusColor = context.appColors.primary;
        statusIcon = SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation(statusColor),
          ),
        );
        statusText = l10n.analyzingConnection;
        break;
      case StepStatus.pending:
        statusColor = context.appColors.textTertiary;
        statusIcon = Icon(Icons.radio_button_unchecked_rounded,
            color: statusColor.withOpacity(0.6), size: 20);
        statusText = l10n.initializingSec;
        break;
    }

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: status == StepStatus.inProgress
              ? context.appColors.primary.withOpacity(0.05)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: status == StepStatus.inProgress
              ? Border.all(
                  color: context.appColors.primary.withOpacity(0.15),
                  width: 1,
                )
              : null,
        ),
        padding: context.responsiveSpacing(
          defaultSpacing: const EdgeInsets.all(16),
          seSpacing: const EdgeInsets.all(12),
          plusSpacing: const EdgeInsets.all(14),
          standardSpacing: const EdgeInsets.all(14),
          largeSpacing: const EdgeInsets.all(16),
          proSpacing: const EdgeInsets.all(16),
          proMaxSpacing: const EdgeInsets.all(18),
        ),
        child: Row(
          children: [
            // Step number badge
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: status == StepStatus.done
                    ? statusColor
                    : status == StepStatus.inProgress
                        ? statusColor.withOpacity(0.15)
                        : context.appColors.cardLight.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: status == StepStatus.inProgress
                    ? Border.all(color: statusColor.withOpacity(0.3), width: 2)
                    : null,
              ),
              child: Center(
                child: status == StepStatus.done
                    ? Icon(Icons.check, color: Colors.white, size: 16)
                    : status == StepStatus.inProgress
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(statusColor),
                            ),
                          )
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: context.appColors.textTertiary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
              ),
            ),
            const SizedBox(width: 16),
            // Step content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: status == StepStatus.done
                          ? context.appColors.textPrimary
                          : status == StepStatus.inProgress
                              ? statusColor
                              : context.appColors.textSecondary,
                      fontSize: 15,
                      fontWeight: status == StepStatus.inProgress
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                  if (status != StepStatus.pending)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor.withOpacity(0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Status indicator
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: statusIcon,
            ),
          ],
        ),
      ),
    );
  }

  /// Responsive iOS-style error view optimized for all iPhone sizes
  Widget _buildResponsiveErrorView(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: context.responsiveSpacing(
        defaultSpacing:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        seSpacing: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        plusSpacing: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        standardSpacing:
            const EdgeInsets.symmetric(horizontal: 19, vertical: 20),
        largeSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        proSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 21),
        proMaxSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Responsive error icon
          Container(
            width: context.responsiveSize(
              defaultSize: 70,
              seSize: 56,
              plusSize: 60,
              standardSize: 64,
              largeSize: 68,
              proSize: 66,
              proMaxSize: 70,
            ),
            height: context.responsiveSize(
              defaultSize: 70,
              seSize: 56,
              plusSize: 60,
              standardSize: 64,
              largeSize: 68,
              proSize: 66,
              proMaxSize: 70,
            ),
            decoration: BoxDecoration(
              color: context.appColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(
                context.responsiveSize(
                  defaultSize: 35,
                  seSize: 28,
                  plusSize: 30,
                  standardSize: 32,
                  largeSize: 34,
                  proSize: 33,
                  proMaxSize: 35,
                ),
              ),
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              color: context.appColors.error,
              size: context.responsiveSize(
                defaultSize: 32,
                seSize: 26,
                plusSize: 28,
                standardSize: 30,
                largeSize: 31,
                proSize: 30,
                proMaxSize: 32,
              ),
            ),
          ),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 20,
            seSize: 16,
            plusSize: 17,
            standardSize: 18,
            largeSize: 19,
            proSize: 18,
            proMaxSize: 20,
          )),
          // Responsive error title
          Text(
            l10n.errorOccurred,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: context.responsiveFontSize(
                defaultSize: 22,
                seSize: 18,
                plusSize: 19,
                standardSize: 20,
                largeSize: 21,
                proSize: 21,
                proMaxSize: 22,
              ),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 12,
            seSize: 10,
            plusSize: 11,
            standardSize: 11,
            largeSize: 12,
            proSize: 11,
            proMaxSize: 12,
          )),
          // Responsive error message
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: context.responsiveFontSize(
                defaultSize: 15,
                seSize: 13,
                plusSize: 14,
                standardSize: 14,
                largeSize: 15,
                proSize: 14,
                proMaxSize: 15,
              ),
              height: 1.4,
            ),
          ),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 24,
            seSize: 18,
            plusSize: 20,
            standardSize: 22,
            largeSize: 23,
            proSize: 22,
            proMaxSize: 24,
          )),
          // iOS-style retry button
          CustomButton(
            text: l10n.tryAgain,
            fullWidth: true,
            height: 50,
            onPressed: _triggerIpFetch,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            backgroundColor: context.appColors.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
    );
  }

  /// Comprehensive responsive results view optimized for all iPhone sizes
  Widget _buildResponsiveResultsView(BuildContext context, VpnLogic state) {
    final l10n = AppLocalizations.of(context);
    final bool isConnected = state.status == VpnConnectionStatus.connected;

    return SingleChildScrollView(
      padding: context.responsiveSpacing(
        defaultSpacing:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        seSpacing: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        plusSpacing: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        standardSpacing:
            const EdgeInsets.symmetric(horizontal: 19, vertical: 15),
        largeSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        proSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        proMaxSpacing: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Responsive digital shield
          _buildResponsiveDigitalShield(context, isConnected),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 20,
            seSize: 16,
            plusSize: 17,
            standardSize: 18,
            largeSize: 19,
            proSize: 18,
            proMaxSize: 20,
          )),

          // Responsive IP information panel
          if (_ip != null) ...[
            _buildResponsiveIpPanel(context, _ip!),
            SizedBox(
                height: context.responsiveSize(
              defaultSize: 20,
              seSize: 16,
              plusSize: 17,
              standardSize: 18,
              largeSize: 19,
              proSize: 18,
              proMaxSize: 20,
            )),
          ],

          // Responsive content section
          _buildResponsiveContentSection(context, isConnected, l10n),
        ],
      ),
    );
  }

  /// Responsive digital shield optimized for all iPhone sizes
  Widget _buildResponsiveDigitalShield(BuildContext context, bool isProtected) {
    final l10n = AppLocalizations.of(context);
    final statusColor =
        isProtected ? context.appColors.success : context.appColors.warning;
    final statusText = isProtected
        ? AppLocalizations.of(context).youAreProtected
        : AppLocalizations.of(context).youAreNotProtected;
    final statusIcon =
        isProtected ? Icons.shield_rounded : Icons.warning_rounded;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(20),
        seSpacing: const EdgeInsets.all(16),
        plusSpacing: const EdgeInsets.all(18),
        standardSpacing: const EdgeInsets.all(19),
        largeSpacing: const EdgeInsets.all(20),
        proSpacing: const EdgeInsets.all(20),
        proMaxSpacing: const EdgeInsets.all(22),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: statusColor.withValues(alpha: .28)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey(isProtected),
                tween: Tween(begin: .86, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: Container(
                  width: context.responsiveSize(
                    defaultSize: 104,
                    seSize: 84,
                    plusSize: 92,
                    standardSize: 98,
                    largeSize: 104,
                    proSize: 104,
                    proMaxSize: 112,
                  ),
                  height: context.responsiveSize(
                    defaultSize: 104,
                    seSize: 84,
                    plusSize: 92,
                    standardSize: 98,
                    largeSize: 104,
                    proSize: 104,
                    proMaxSize: 112,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor.withValues(alpha: .10),
                    border: Border.all(
                      color: statusColor.withValues(alpha: .55),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: .22),
                        blurRadius: 20,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        statusIcon,
                        key: ValueKey(statusIcon),
                        size: context.responsiveSize(
                          defaultSize: 54,
                          seSize: 42,
                          plusSize: 47,
                          standardSize: 50,
                          largeSize: 54,
                          proSize: 52,
                          proMaxSize: 58,
                        ),
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w800,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 21,
                    seSize: 17,
                    plusSize: 18,
                    standardSize: 19,
                    largeSize: 20,
                    proSize: 20,
                    proMaxSize: 21,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: .24)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isProtected
                          ? Icons.verified_rounded
                          : Icons.info_outline_rounded,
                      color: statusColor,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isProtected
                          ? l10n.youAreProtected
                          : l10n.connectionNotSecure,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Responsive IP information panel optimized for all iPhone sizes
  Widget _buildResponsiveIpPanel(BuildContext context, String ip) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(20),
        seSpacing: const EdgeInsets.all(16),
        plusSpacing: const EdgeInsets.all(18),
        standardSpacing: const EdgeInsets.all(19),
        largeSpacing: const EdgeInsets.all(20),
        proSpacing: const EdgeInsets.all(19),
        proMaxSpacing: const EdgeInsets.all(20),
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.appColors.cardLight, context.appColors.card],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.separator),
        boxShadow: [
          BoxShadow(
            color: context.appColors.primary.withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResponsiveIpRow(context, l10n.yourIpAddress, ip),
        ],
      ),
    );
  }

  /// Responsive IP row component optimized for all iPhone sizes
  Widget _buildResponsiveIpRow(
      BuildContext context, String label, String value) {
    return Row(
      children: [
        // Icon
        Container(
          width: context.responsiveSize(
            defaultSize: 32,
            seSize: 28,
            plusSize: 30,
            standardSize: 31,
            largeSize: 32,
            proSize: 31,
            proMaxSize: 32,
          ),
          height: context.responsiveSize(
            defaultSize: 32,
            seSize: 28,
            plusSize: 30,
            standardSize: 31,
            largeSize: 32,
            proSize: 31,
            proMaxSize: 32,
          ),
          decoration: BoxDecoration(
            color: context.appColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.language_rounded,
            color: context.appColors.primary,
            size: context.responsiveSize(
              defaultSize: 18,
              seSize: 16,
              plusSize: 17,
              standardSize: 17,
              largeSize: 18,
              proSize: 17,
              proMaxSize: 18,
            ),
          ),
        ),
        SizedBox(
            width: context.responsiveSize(
          defaultSize: 12,
          seSize: 10,
          plusSize: 11,
          standardSize: 11,
          largeSize: 12,
          proSize: 11,
          proMaxSize: 12,
        )),
        // IP info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: context.appColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 13,
                    seSize: 11,
                    plusSize: 12,
                    standardSize: 12,
                    largeSize: 13,
                    proSize: 12,
                    proMaxSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 16,
                    seSize: 14,
                    plusSize: 15,
                    standardSize: 15,
                    largeSize: 16,
                    proSize: 15,
                    proMaxSize: 16,
                  ),
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Responsive content section optimized for all iPhone sizes
  Widget _buildResponsiveContentSection(
      BuildContext context, bool isConnected, AppLocalizations l10n) {
    final items = _getDynamicInfoItems(isConnected, l10n);

    return Container(
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.all(20),
        seSpacing: const EdgeInsets.all(16),
        plusSpacing: const EdgeInsets.all(18),
        standardSpacing: const EdgeInsets.all(19),
        largeSpacing: const EdgeInsets.all(20),
        proSpacing: const EdgeInsets.all(19),
        proMaxSpacing: const EdgeInsets.all(20),
      ),
      decoration: BoxDecoration(
        color: context.appColors.card.withValues(alpha: .88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.separator),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Icon(
                isConnected ? Icons.security_rounded : Icons.warning_rounded,
                color: isConnected
                    ? context.appColors.success
                    : context.appColors.warning,
                size: context.responsiveSize(
                  defaultSize: 20,
                  seSize: 18,
                  plusSize: 19,
                  standardSize: 19,
                  largeSize: 20,
                  proSize: 19,
                  proMaxSize: 20,
                ),
              ),
              SizedBox(
                  width: context.responsiveSize(
                defaultSize: 8,
                seSize: 6,
                plusSize: 7,
                standardSize: 7,
                largeSize: 8,
                proSize: 7,
                proMaxSize: 8,
              )),
              Expanded(
                child: Text(
                  isConnected ? l10n.vpnBenefits : l10n.securityRecommendations,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: context.responsiveFontSize(
                      defaultSize: 17,
                      seSize: 15,
                      plusSize: 16,
                      standardSize: 16,
                      largeSize: 17,
                      proSize: 16,
                      proMaxSize: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
              height: context.responsiveSize(
            defaultSize: 16,
            seSize: 12,
            plusSize: 14,
            standardSize: 15,
            largeSize: 16,
            proSize: 15,
            proMaxSize: 16,
          )),
          // Info items
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Column(
              children: [
                _buildResponsiveInfoCard(context, item, isConnected),
                if (index < items.length - 1)
                  Container(
                    margin: EdgeInsets.symmetric(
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
                    height: 1,
                    color: context.appColors.separator,
                  ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Responsive info card component
  Widget _buildResponsiveInfoCard(
      BuildContext context, _InfoItemData data, bool isProtected) {
    final statusColor =
        isProtected ? context.appColors.success : context.appColors.warning;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          width: context.responsiveSize(
            defaultSize: 32,
            seSize: 28,
            plusSize: 30,
            standardSize: 31,
            largeSize: 32,
            proSize: 31,
            proMaxSize: 32,
          ),
          height: context.responsiveSize(
            defaultSize: 32,
            seSize: 28,
            plusSize: 30,
            standardSize: 31,
            largeSize: 32,
            proSize: 31,
            proMaxSize: 32,
          ),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            data.icon,
            color: statusColor,
            size: context.responsiveSize(
              defaultSize: 18,
              seSize: 16,
              plusSize: 17,
              standardSize: 17,
              largeSize: 18,
              proSize: 17,
              proMaxSize: 18,
            ),
          ),
        ),
        SizedBox(
            width: context.responsiveSize(
          defaultSize: 12,
          seSize: 10,
          plusSize: 11,
          standardSize: 11,
          largeSize: 12,
          proSize: 11,
          proMaxSize: 12,
        )),
        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 15,
                    seSize: 13,
                    plusSize: 14,
                    standardSize: 14,
                    largeSize: 15,
                    proSize: 14,
                    proMaxSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.description,
                style: TextStyle(
                  color: context.appColors.textSecondary,
                  fontWeight: FontWeight.w400,
                  fontSize: context.responsiveFontSize(
                    defaultSize: 13,
                    seSize: 11,
                    plusSize: 12,
                    standardSize: 12,
                    largeSize: 13,
                    proSize: 12,
                    proMaxSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Get dynamic info items based on protection status
  List<_InfoItemData> _getDynamicInfoItems(
      bool isProtected, AppLocalizations l10n) {
    if (isProtected) {
      // VPN strengths and benefits
      return [
        _InfoItemData(
          icon: Icons.lock_rounded,
          title: l10n.howWeProtectYou,
          description: l10n.howWeProtectYouDesc,
        ),
        _InfoItemData(
          icon: Icons.wifi_protected_setup_rounded,
          title: l10n.safeOnPublicWifi,
          description: l10n.safeOnPublicWifiDesc,
        ),
      ];
    } else {
      // Security warnings and recommendations
      return [
        _InfoItemData(
          icon: Icons.warning_rounded,
          title: l10n.youAreNotProtected,
          description: l10n.dataCanBeRead,
        ),
        _InfoItemData(
          icon: Icons.wifi_off_rounded,
          title: l10n.publicWifiRisks,
          description: l10n.hackersCanStealInfo,
        ),
      ];
    }
  }
}

// --- WIDGETS CON ---

class DigitalShield extends StatefulWidget {
  final bool isConnected;
  const DigitalShield({super.key, required this.isConnected});

  @override
  State<DigitalShield> createState() => _DigitalShieldState();
}

class _DigitalShieldState extends State<DigitalShield>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = widget.isConnected
        ? context.appColors.success
        : context.appColors.warning;
    final icon =
        widget.isConnected ? Icons.gpp_good_rounded : Icons.gpp_bad_rounded;
    final textColor = widget.isConnected
        ? context.appColors.success
        : context.appColors.warning;
    final text =
        widget.isConnected ? l10n.youAreProtected : l10n.connectionNotSecure;

    return Column(
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.fastOutSlowIn,
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withOpacity(0.2), Colors.transparent],
                stops: const [0.6, 1.0],
              ),
            ),
            child: Center(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.card,
                  border: Border.all(color: color.withOpacity(0.8), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 80),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          text,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
                fontSize: 20,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class IpInfoPanel extends StatelessWidget {
  final String ip;
  const IpInfoPanel({super.key, required this.ip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: context.appColors.card.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.appColors.separator.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.appColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.public,
                  color: context.appColors.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.yourIpAddress,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.appColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ip,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.appColors.textPrimary,
                          fontFamily: 'RobotoMono',
                        ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.copy_rounded,
                  color: context.appColors.primary, size: 20),
              tooltip: l10n.copyIp,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: ip));
                CustomSnackBar.show(
                  context,
                  message: l10n.ipCopied,
                  type: CustomSnackBarType.success,
                  duration: const Duration(seconds: 2),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItemData {
  final IconData icon;
  final String title;
  final String description;

  const _InfoItemData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

enum StepStatus { pending, inProgress, done }
