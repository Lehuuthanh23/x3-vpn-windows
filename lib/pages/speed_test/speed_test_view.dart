import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:x3vpn/widgets/shared/custom_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/responsive_config.dart';
import 'package:x3vpn/pages/speed_test/models/speed_test_result.dart';
import 'package:x3vpn/pages/speed_test/speed_test_logic.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

enum _SpeedMetric { download, upload, ping }

class SpeedTestScreen extends StatefulWidget {
  const SpeedTestScreen({super.key});

  @override
  State<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

class _SpeedTestScreenState extends State<SpeedTestScreen> {
  Color get _pageBottom => context.appColors.pageBottom;
  Color get _card => context.appColors.card;
  Color get _cardLight => context.appColors.cardLight;
  Color get _blue => context.appColors.primary;
  Color get _cyan => context.appColors.cyan;
  Color get _muted => context.appColors.textSecondary;

  late final SpeedTestLogic _logic;
  _SpeedMetric _selectedMetric = _SpeedMetric.download;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<SpeedTestLogic>();
  }

  @override
  void dispose() {
    _logic.cancelSpeedTest(notify: false, reason: 'screen_disposed');
    super.dispose();
  }

  void _startSpeedTest() {
    _selectedMetric = _SpeedMetric.download;
    _logic.startSpeedTest(
      onStarted: () => HapticFeedback.lightImpact(),
      onFinished: (failed) {
        if (!mounted) return;
        failed ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
      },
    );
  }

  void _retryTest() {
    _selectedMetric = _SpeedMetric.download;
    _logic.retry(
      onStarted: () => HapticFeedback.lightImpact(),
      onFinished: (failed) {
        if (!mounted) return;
        failed ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
      },
    );
  }

  void _stopSpeedTest() {
    _logic.cancelSpeedTest(reason: 'user_stopped');
    HapticFeedback.selectionClick();
  }

  void _showDetails() {
    final l10n = L10n.of(context);
    CustomBottomSheet.show<void>(
      context: context,
      showHandle: false,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: context.appColors.separator,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 22),
              _DetailRow(
                icon: Icons.dns_rounded,
                title: l10n.speedTestServer,
                value: l10n.nearestAvailableServer,
              ),
              const SizedBox(height: 16),
              _DetailRow(
                icon: Icons.lock_outline_rounded,
                title: l10n.speedTestProtocol,
                value: 'HTTPS',
              ),
              if (_logic.testHistory.isNotEmpty) ...[
                const SizedBox(height: 16),
                _DetailRow(
                  icon: Icons.history_rounded,
                  title: l10n.savedTests,
                  value: '${_logic.testHistory.length}',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SpeedTestLogic>(
      autoRemove: false,
      builder: (logic) {
        final activeMetric = _activeMetric(logic);
        final speed = _displaySpeed(logic, activeMetric);

        return BasePage(
          backgroundColor: _pageBottom,
          title: L10n.of(context).speedTest,
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _RoundIconButton(
                icon: Icons.more_horiz_rounded,
                semanticLabel: L10n.of(context).speedTestInformation,
                onTap: _showDetails,
              ),
            ),
          ],
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    _buildMetricTabs(activeMetric, logic.isTestRunning),
                    const SizedBox(height: 10),
                    _buildGauge(logic, activeMetric, speed),
                    const SizedBox(height: 10),
                    _buildActionButton(logic),
                    if (logic.isTestRunning) ...[
                      const SizedBox(height: 12),
                      _buildTestProgress(logic),
                    ],
                    if (logic.hasError) ...[
                      const SizedBox(height: 12),
                      _buildErrorCard(logic.errorMessage),
                    ],
                    if (logic.isTestCompleted) ...[
                      const SizedBox(height: 12),
                      _buildMetricCards(logic),
                      const SizedBox(height: 12),
                      _buildNetworkCard(),
                      if (logic.testHistory.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _buildHistory(logic.testHistory),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricTabs(_SpeedMetric active, bool isRunning) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _cardLight.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: context.appColors.separator),
      ),
      child: Row(
        children: _SpeedMetric.values.map((metric) {
          final selected = active == metric;
          return Expanded(
            child: Semantics(
              selected: selected,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: isRunning
                    ? null
                    : () => setState(() => _selectedMetric = metric),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? _blue : Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: _blue.withValues(alpha: .3),
                              blurRadius: 16,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    _metricName(context, metric),
                    style: TextStyle(
                      color: selected ? Colors.white : _muted,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGauge(
    SpeedTestLogic logic,
    _SpeedMetric activeMetric,
    double speed,
  ) {
    final hasValue = speed > 0;
    final scaleValues = activeMetric == _SpeedMetric.ping
        ? const <double>[0, 25, 50, 75, 100, 125, 150, 175, 200]
        : const <double>[0, 5, 10, 50, 100, 250, 500, 750, 1000];
    final progress = hasValue ? _progressForScale(speed, scaleValues) : 0.0;
    final scaleLabels =
        scaleValues.map((value) => value.toInt().toString()).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gaugeTrackColor = isDark
        ? context.appColors.cardLight
        : Color.alphaBlend(
            context.appColors.primary.withValues(alpha: .16),
            context.appColors.cardLight,
          );

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, child) {
            return SizedBox(
              height: context.responsiveSize(
                defaultSize: 286,
                seSize: 238,
                plusSize: 252,
                standardSize: 268,
                largeSize: 280,
                proSize: 274,
                proMaxSize: 286,
              ),
              width: double.infinity,
              child: CustomPaint(
                painter: _SpeedGaugePainter(
                  progress: animatedProgress,
                  primaryColor: context.appColors.primary,
                  foregroundColor: context.appColors.textPrimary,
                  trackColor: gaugeTrackColor,
                  accentColor: context.appColors.cyan,
                  labels: scaleLabels,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // _buildPhasePill(logic, activeMetric),
                        // const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            hasValue
                                ? activeMetric == _SpeedMetric.ping
                                    ? speed.round().toString()
                                    : speed.toStringAsFixed(1)
                                : '—',
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 42,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -2.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          activeMetric == _SpeedMetric.ping ? 'ms' : 'Mbps',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPhasePill(SpeedTestLogic logic, _SpeedMetric metric) {
    final l10n = L10n.of(context);
    final IconData icon;
    final String label;
    if (logic.hasError) {
      icon = Icons.error_outline_rounded;
      label = l10n.testFailed;
    } else if (logic.isTestRunning) {
      icon = switch (metric) {
        _SpeedMetric.download => Icons.arrow_downward_rounded,
        _SpeedMetric.upload => Icons.arrow_upward_rounded,
        _SpeedMetric.ping => Icons.bolt_rounded,
      };
      label = switch (metric) {
        _SpeedMetric.download => l10n.testingDownload,
        _SpeedMetric.upload => l10n.testingUpload,
        _SpeedMetric.ping => l10n.testingPing,
      };
    } else if (logic.isTestCompleted) {
      icon = Icons.check_rounded;
      label = l10n.testCompleted;
    } else {
      icon = Icons.speed_rounded;
      label = l10n.readyToTest;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _cardLight.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.appColors.separator),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: context.appColors.textPrimary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestProgress(SpeedTestLogic logic) {
    final progress = logic.progressPercent.clamp(0.0, 100.0);

    return Semantics(
      label: L10n.of(context).speedTestProgress,
      value: '${progress.round()} ${L10n.of(context).percentLabel}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: _card.withValues(alpha: .66),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.appColors.separator),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 18,
                  color: _cyan,
                ),
                const SizedBox(width: 8),
                Text(
                  L10n.of(context).speedTestProgress,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${progress.round()}%',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress / 100),
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: context.appColors.cardLight,
                  valueColor: AlwaysStoppedAnimation<Color>(_cyan),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCards(SpeedTestLogic logic) {
    final l10n = L10n.of(context);
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.arrow_downward_rounded,
            iconColor: _cyan,
            label: l10n.downloadLabel,
            value: _formatSpeed(logic.downloadSpeed),
            unit: 'Mbps',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            icon: Icons.arrow_upward_rounded,
            iconColor: context.appColors.primary,
            label: l10n.uploadLabel,
            value: _formatSpeed(logic.uploadSpeed),
            unit: 'Mbps',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            icon: Icons.bolt_rounded,
            iconColor: context.appColors.success,
            label: l10n.pingLabel,
            value: logic.pingMs > 0 ? logic.pingMs.round().toString() : '—',
            unit: 'ms',
          ),
        ),
      ],
    );
  }

  Widget _buildNetworkCard() {
    final l10n = L10n.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.appColors.separator),
      ),
      child: Row(
        children: [
          _NetworkIcon(),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.nearestAvailableServer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  l10n.speedTestNetworkDescription,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.error.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.appColors.error.withValues(alpha: .35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: context.appColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style:
                  TextStyle(color: context.appColors.textPrimary, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(List<SpeedTestResult> history) {
    final l10n = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history_rounded, color: _muted, size: 20),
            SizedBox(width: 8),
            Text(
              l10n.recentTests,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...history.take(3).map(
              (result) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _card.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.appColors.separator),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          _formatTime(result.timestamp),
                          style: TextStyle(color: _muted, fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _HistoryValue(
                              icon: Icons.arrow_downward_rounded,
                              color: _cyan,
                              value: result.downloadSpeed,
                              unit: 'Mbps',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: context.appColors.separator,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HistoryValue(
                              icon: Icons.arrow_upward_rounded,
                              color: context.appColors.primary,
                              value: result.uploadSpeed,
                              unit: 'Mbps',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: context.appColors.separator,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HistoryValue(
                              icon: Icons.bolt_rounded,
                              color: context.appColors.success,
                              value: result.pingMs,
                              unit: 'ms',
                              fractionDigits: 0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildActionButton(SpeedTestLogic logic) {
    final l10n = L10n.of(context);
    final label = logic.isTestRunning
        ? l10n.stopTest
        : logic.hasError
            ? l10n.retryTest
            : l10n.startTest;
    final callback = logic.isTestRunning
        ? _stopSpeedTest
        : logic.hasError
            ? _retryTest
            : _startSpeedTest;
    final backgroundColor = logic.isTestRunning
        ? context.appColors.error
        : context.appColors.primary;

    return CustomButton(
      text: label,
      fullWidth: true,
      height: 50,
      onPressed: callback,
      icon: Icon(
        logic.isTestRunning
            ? Icons.stop_circle_outlined
            : logic.hasError
                ? Icons.refresh_rounded
                : Icons.play_arrow_rounded,
        size: 22,
      ),
      backgroundColor: backgroundColor,
      foregroundColor: Colors.white,
      color: logic.isTestRunning
          ? CustomButtonColor.danger
          : CustomButtonColor.primary,
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    );
  }

  _SpeedMetric _activeMetric(SpeedTestLogic logic) {
    if (!logic.isTestRunning) return _selectedMetric;
    return switch (logic.testPhase) {
      'Testing Ping...' => _SpeedMetric.ping,
      'Testing Upload...' => _SpeedMetric.upload,
      _ => _SpeedMetric.download,
    };
  }

  double _displaySpeed(SpeedTestLogic logic, _SpeedMetric metric) {
    return switch (metric) {
      _SpeedMetric.download => logic.downloadSpeed,
      _SpeedMetric.upload => logic.uploadSpeed,
      _SpeedMetric.ping => logic.pingMs,
    };
  }

  double _progressForScale(double value, List<double> scale) {
    if (scale.length < 2 || value <= scale.first) return 0;
    if (value >= scale.last) return 1;

    for (var index = 1; index < scale.length; index++) {
      if (value <= scale[index]) {
        final lower = scale[index - 1];
        final upper = scale[index];
        final segmentProgress = (value - lower) / (upper - lower);
        return ((index - 1) + segmentProgress) / (scale.length - 1);
      }
    }
    return 1;
  }

  String _metricName(BuildContext context, _SpeedMetric metric) {
    final l10n = L10n.of(context);
    return switch (metric) {
      _SpeedMetric.download => l10n.downloadLabel,
      _SpeedMetric.upload => l10n.uploadLabel,
      _SpeedMetric.ping => l10n.pingLabel,
    };
  }

  static String _formatSpeed(double speed) =>
      speed > 0 ? speed.toStringAsFixed(1) : '—';

  static String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 58,
        child: Icon(icon, color: context.appColors.textPrimary, size: 25),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.fromLTRB(11, 10, 9, 9),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.appColors.cardLight, context.appColors.card],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: context.appColors.separator),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha:
                  Theme.of(context).brightness == Brightness.dark ? .16 : .06,
            ),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 17),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: value,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(
                    text: value == '—' ? '' : ' $unit',
                    style: TextStyle(
                      color: context.appColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetworkIcon extends StatelessWidget {
  const _NetworkIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: context.appColors.primary,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        Icons.router_rounded,
        color: Colors.white,
        size: 28,
      ),
    );
  }
}

class _HistoryValue extends StatelessWidget {
  const _HistoryValue({
    required this.icon,
    required this.color,
    required this.value,
    required this.unit,
    this.fractionDigits = 1,
  });

  final IconData icon;
  final Color color;
  final double value;
  final String unit;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            '${value.toStringAsFixed(fractionDigits)} $unit',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: context.appColors.primary.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: context.appColors.cyan, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: context.appColors.textSecondary),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpeedGaugePainter extends CustomPainter {
  const _SpeedGaugePainter({
    required this.progress,
    required this.primaryColor,
    required this.foregroundColor,
    required this.trackColor,
    required this.accentColor,
    required this.labels,
  });

  final double progress;
  final Color primaryColor;
  final Color foregroundColor;
  final Color trackColor;
  final Color accentColor;
  final List<String> labels;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = math.pi * .75;
    const sweepAngle = math.pi * 1.5;
    final strokeWidth = math.max(16.0, size.width * .065);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth - 10) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);

    final labelRadius = radius - strokeWidth * 1.72;
    for (var index = 0; index < labels.length; index++) {
      final angle =
          startAngle + (sweepAngle * index / math.max(1, labels.length - 1));
      final point = Offset(
        center.dx + math.cos(angle) * labelRadius,
        center.dy + math.sin(angle) * labelRadius,
      );
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: TextStyle(
            color: foregroundColor.withValues(alpha: .78),
            fontSize: math.max(12, size.shortestSide * .052),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        point - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    if (progress <= 0) return;
    final clamped = progress.clamp(0.0, 1.0);
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [accentColor, primaryColor, primaryColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        rect, startAngle, sweepAngle * clamped, false, progressPaint);

    final knobAngle = startAngle + (sweepAngle * clamped);
    final knobCenter = Offset(
      center.dx + math.cos(knobAngle) * radius,
      center.dy + math.sin(knobAngle) * radius,
    );
    canvas.drawCircle(
      knobCenter,
      strokeWidth * .72,
      Paint()..color = primaryColor.withValues(alpha: .42),
    );
    canvas.drawCircle(
      knobCenter,
      strokeWidth * .47,
      Paint()..color = foregroundColor,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeedGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.foregroundColor != foregroundColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.labels != labels;
  }
}
