import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:countries_world_map/countries_world_map.dart';
import 'package:countries_world_map/data/maps/world_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/utils/responsive_config.dart';
import 'package:x3vpn/core/theme/app_colors.dart';

import 'package:x3vpn/routes/app_routes.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/widgets/shared/loading_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_bottom_sheet.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'dart:io' show Platform;

import 'package:x3vpn/pages/vpn/widgets/server_picker/modern_server_picker.dart';
import 'package:x3vpn/core/services/humble_message_service.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';

import '../../core/theme/modern_colors.dart';

part 'widgets/vpn_shared_widgets.dart';
part 'widgets/vpn_free_plan_widgets.dart';
part 'widgets/vpn_premium_widgets.dart';

Future<void> _runVpnOperation(
  BuildContext context, {
  required String message,
  required Future<void> Function() operation,
}) async {
  LoadingDialog.show(context, message: message);
  try {
    await operation();
  } finally {
    if (context.mounted) LoadingDialog.hide(context);
  }
}

class _VpnLogicBuilder extends StatelessWidget {
  const _VpnLogicBuilder({required this.builder});

  final Widget Function(BuildContext context, VpnLogic logic) builder;

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<VpnLogic>();
    return Obx(() {
      logic.revision.value;
      return builder(context, logic);
    });
  }
}

class _VpnLogicListener extends StatefulWidget {
  const _VpnLogicListener({required this.child, required this.listener});

  final Widget child;
  final void Function(BuildContext context, VpnLogic logic) listener;

  @override
  State<_VpnLogicListener> createState() => _VpnLogicListenerState();
}

class _VpnLogicListenerState extends State<_VpnLogicListener> {
  Worker? _worker;
  late VpnConnectionStatus _previousStatus;
  late bool _previousIsFreePlan;
  String? _previousToastMessage;

  @override
  void initState() {
    super.initState();
    final logic = Get.find<VpnLogic>();
    _previousStatus = logic.status;
    _previousIsFreePlan = logic.isFreePlan;
    _previousToastMessage = logic.toastMessage;
    _worker = ever<int>(logic.revision, (_) {
      final shouldNotify = logic.status != _previousStatus ||
          logic.isFreePlan != _previousIsFreePlan ||
          logic.showLocationPicker ||
          logic.toastMessage != _previousToastMessage;
      _previousStatus = logic.status;
      _previousIsFreePlan = logic.isFreePlan;
      _previousToastMessage = logic.toastMessage;
      if (mounted && shouldNotify) widget.listener(context, logic);
    });
  }

  @override
  void dispose() {
    _worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class VpnScreen extends StatelessWidget {
  const VpnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _VpnView();
  }

  static void notifySubscriptionChanged() {
    _VpnViewState.notifySubscriptionChanged();
  }
}

class _VpnView extends StatefulWidget {
  const _VpnView();

  @override
  State<_VpnView> createState() => _VpnViewState();
}

class _VpnViewState extends State<_VpnView>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin<_VpnView> {
  late final AnimationController _connectButtonController;
  late final AnimationController _introController;
  late final VoidCallback _subscriptionChangedCallback;
  bool _subscriptionRefreshScheduled = false;
  bool _forceSubscriptionRefresh = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _subscriptionChangedCallback = () {
      debugPrint('🔔 [HomeScreen] Subscription changed callback triggered!');
      _scheduleSubscriptionRefresh(force: true);
    };
    _onSubscriptionChanged = _subscriptionChangedCallback;
    debugPrint('🔧 [HomeScreen] Subscription callback registered in initState');

    _connectButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scheduleSubscriptionRefresh();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _introController.forward();
    });
  }

  static VoidCallback? _onSubscriptionChanged;

  void _scheduleSubscriptionRefresh({bool force = false}) {
    if (!mounted) return;
    _forceSubscriptionRefresh = _forceSubscriptionRefresh || force;
    if (_subscriptionRefreshScheduled) return;
    _subscriptionRefreshScheduled = true;
    // A retained Home may still observe this controller while a new Home is
    // mounting. Publish loading state only after the build phase completes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _subscriptionRefreshScheduled = false;
      if (!mounted) return;
      final forceRefresh = _forceSubscriptionRefresh;
      _forceSubscriptionRefresh = false;
      refreshSubscriptionState(force: forceRefresh);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    // The previous route can dispose after its replacement registered a new
    // callback. Only remove the callback owned by this view.
    if (identical(_onSubscriptionChanged, _subscriptionChangedCallback)) {
      _onSubscriptionChanged = null;
    }
    _connectButtonController.dispose();
    _introController.dispose();
    super.dispose();
  }

  // Check if user is on free plan
  Future<void> _checkPlanType({bool force = false}) {
    final logic = Get.find<VpnLogic>();
    return force
        ? logic.refreshSubscription(context)
        : logic.ensureSubscriptionLoaded(context);
  }

  /// 🔄 Refresh plan type - Call this after subscription changes
  Future<void> refreshPlanType() async {
    debugPrint('🔄 [HomeScreen] Refreshing plan type...');
    await _checkPlanType();
  }

  /// 🚀 Force refresh subscription data and plan type
  Future<void> refreshSubscriptionState({bool force = false}) async {
    await _checkPlanType(force: force);
  }

  /// 🎯 Static method to notify subscription changes - ONLY call when subscription actually changes
  /// Usage: _HomeViewState.notifySubscriptionChanged() after successful purchase/upgrade
  static void notifySubscriptionChanged() {
    if (_onSubscriptionChanged != null) {
      _onSubscriptionChanged!();
      debugPrint('✅ [HomeScreen] Subscription change notification sent');
    } else {
      debugPrint('⚠️ [HomeScreen] No subscription callback registered');
    }
  }

  void _showLocationPicker(BuildContext context) {
    CustomBottomSheet.show(
      context: context,
      isScrollControlled: true,
      showHandle: false,
      builder: (_) => _VpnLogicBuilder(
        builder: (context, state) => ModernServerPicker(
          locations: state.locations,
          selectedLocation: state.selectedLocation,
          isLoadingLocations: state.isChangingServer,
          isFreePlan: state.isFreePlan,
          onRandomServerChange: () async {
            await Get.find<VpnLogic>().changeRandomServer();
          },
          onServerChange: (location) async {
            await Get.find<VpnLogic>().changeServerLocation(location);
          },
        ),
      ),
    );
  }

  // Widget cho trang VPN chính với responsive design system
  Widget _buildVpnPage(VpnLogic state) {
    // 🎯 Advanced responsive configuration for all iPhone sizes
    final safeAreaPadding = ResponsiveConfig.getSafeAreaPadding(context);
    final screenInfo = ResponsiveConfig.getScreenInfo(context);
    debugPrint('📱 [HomeScreen] $screenInfo');

    // 📐 Bottom navigation height calculation

    final bottomNavigationHeight = ResponsiveConfig.isIOS
        ? kBottomNavigationBarHeight + safeAreaPadding.bottom
        : kBottomNavigationBarHeight;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Background layer - full screen
        Positioned.fill(
          child: FadeTransition(
            opacity: _introController,
            child: Lottie.asset(
              'assets/images/lottie/bg-radar.json',
              fit: BoxFit.cover,
              repeat: true,
            ),
          ),
        ),

        // Header stays pinned; only the content below scrolls.
        Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).padding.top +
                  context.responsiveSize(
                    defaultSize: 16,
                    seSize: 12,
                    plusSize: 14,
                    standardSize: 14,
                    largeSize: 16,
                    proSize: 15,
                    proMaxSize: 16,
                  ),
            ),
            const AnimatedSlideFadeIn(
              delay: Duration(milliseconds: 300),
              child: _Header(),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: context.responsiveSize(
                          defaultSize: 0,
                          seSize: 4,
                          plusSize: 6,
                          standardSize: 8,
                          largeSize: 8,
                          proSize: 8,
                          proMaxSize: 12,
                        ),
                        right: context.responsiveSize(
                          defaultSize: 0,
                          seSize: 4,
                          plusSize: 6,
                          standardSize: 8,
                          largeSize: 8,
                          proSize: 8,
                          proMaxSize: 12,
                        ),
                        bottom: MediaQuery.of(context).padding.bottom +
                            bottomNavigationHeight,
                      ),
                      child: Column(
                        children: [
                          if (state.isSubscriptionLoading)
                            const _SubscriptionLoadingSkeleton(),

                          // Location selector with optimized spacing
                          if (!state.isSubscriptionLoading && !state.isFreePlan)
                            AnimatedSlideFadeIn(
                              delay: const Duration(milliseconds: 400),
                              child: Padding(
                                padding: context.responsiveSpacing(
                                  defaultSpacing:
                                      const EdgeInsets.only(bottom: 32),
                                  seSpacing: const EdgeInsets.only(bottom: 20),
                                  plusSpacing:
                                      const EdgeInsets.only(bottom: 24),
                                  standardSpacing:
                                      const EdgeInsets.only(bottom: 26),
                                  largeSpacing:
                                      const EdgeInsets.only(bottom: 28),
                                  proSpacing: const EdgeInsets.only(bottom: 26),
                                  proMaxSpacing:
                                      const EdgeInsets.only(bottom: 32),
                                ),
                                child: _LocationSelectorCard(
                                  onChangeServer: () async {
                                    if (!Get.find<VpnLogic>()
                                        .status
                                        .isDisconnected) {
                                      CustomSnackBar.warning(
                                        context,
                                        AppLocalizations.of(context)
                                            .pleaseDisconnectToVPNFirst,
                                      );
                                      return;
                                    }
                                    await Get.find<VpnLogic>()
                                        .requestLocationChange();
                                  },
                                ),
                              ),
                            ),

                          // Free plan card with improved spacing
                          if (!state.isSubscriptionLoading && state.isFreePlan)
                            AnimatedSlideFadeIn(
                              delay: const Duration(milliseconds: 400),
                              child: const _FreePlanCard(),
                            ),

                          // Free plan: upgrade tip card between plan card and connect button
                          if (!state.isSubscriptionLoading && state.isFreePlan)
                            AnimatedSlideFadeIn(
                              delay: const Duration(milliseconds: 450),
                              child: Padding(
                                padding: context.responsiveSpacing(
                                  defaultSpacing:
                                      const EdgeInsets.only(bottom: 8),
                                  seSpacing: const EdgeInsets.only(bottom: 6),
                                  plusSpacing: const EdgeInsets.only(bottom: 8),
                                  standardSpacing:
                                      const EdgeInsets.only(bottom: 8),
                                  largeSpacing:
                                      const EdgeInsets.only(bottom: 10),
                                  proSpacing: const EdgeInsets.only(bottom: 8),
                                  proMaxSpacing:
                                      const EdgeInsets.only(bottom: 10),
                                ),
                                child: const _FreeUpgradeTipCard(),
                              ),
                            ),

                          // Connect button with optimized spacing
                          if (!state.isSubscriptionLoading)
                            AnimatedSlideFadeIn(
                              delay: const Duration(milliseconds: 500),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical:
                                        state.status.isConnected ? 0 : 100),
                                child: state.isFreePlan
                                    ? _FreeConnectButton(
                                        isFreePlan: state.isFreePlan,
                                      )
                                    : _ConnectButton(
                                        controller: _connectButtonController),
                              ),
                            ),

                          // Security status with optimized spacing
                          // AnimatedSlideFadeIn(
                          //   delay: const Duration(milliseconds: 600),
                          //   child: Padding(
                          //     padding: context.responsiveSpacing(
                          //       defaultSpacing: const EdgeInsets.only(top: 24, bottom: 32),
                          //       seSpacing: const EdgeInsets.only(top: 16, bottom: 20),
                          //       plusSpacing: const EdgeInsets.only(top: 18, bottom: 24),
                          //       standardSpacing: const EdgeInsets.only(top: 20, bottom: 26),
                          //       largeSpacing: const EdgeInsets.only(top: 22, bottom: 28),
                          //       proSpacing: const EdgeInsets.only(top: 20, bottom: 26),
                          //       proMaxSpacing: const EdgeInsets.only(top: 24, bottom: 32),
                          //     ),
                          //     child: _SecurityStatusCard(controller: _securityController, isFreePlan: state.isFreePlan),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return _VpnLogicBuilder(
      builder: (context, state) => _VpnLogicListener(
        listener: (context, state) {
          // Use a stable ScaffoldMessenger tied to this page
          // 🎯 Auto-hide loading dialog on state changes
          if (state.status.isConnected || state.status.isDisconnected) {
            LoadingDialog.hide(context);
          }

          // Handle connection animation
          if (state.status.isConnected) {
            _connectButtonController.forward();
            // _validateVpnConnection(context);
          } else if (state.status.isDisconnected) {
            _connectButtonController.reverse();
          }

          if (state.toastMessage != null) {
            CustomSnackBar.warning(context, state.toastMessage!);
            state.clearToastMessage();
          }

          if (state.showLocationPicker) {
            _showLocationPicker(context);
            state.consumeLocationPickerRequest();
          }
        },
        child: _buildVpnPage(state),
      ),
    );
  }
}
