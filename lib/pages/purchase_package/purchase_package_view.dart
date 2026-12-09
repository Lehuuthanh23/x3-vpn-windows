import 'dart:async';
import 'dart:math' show cos, sin;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/services/in_app_purchase.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/pages/profile/support_ticket_view.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_logic.dart';
import 'package:x3vpn/pages/purchase_package/models/package_model.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

class PackageScreen extends StatefulWidget {
  final VoidCallback? onNavigateBack;
  final bool showLeading;

  const PackageScreen({
    super.key,
    this.onNavigateBack,
    this.showLeading = false,
  });

  @override
  State<PackageScreen> createState() => _PackageScreenState();
}

class _PackageScreenState extends State<PackageScreen>
    with TickerProviderStateMixin {
  late final PurchasePackageLogic _logic;
  int get selectedPackage => _logic.selectedPackage;
  bool get _isPurchasing => _logic.isPurchasing;
  bool get _showingSuccess => _logic.showingSuccess;
  String get _purchaseStatusText => _logic.purchaseStatusText;
  late AnimationController _selectionAnimationController;
  late AnimationController _fireworkController;
  late AnimationController _purchaseAnimationController;
  late AnimationController _successAnimationController;
  late Animation<double> _purchaseScaleAnimation;
  late Animation<double> _purchasePulseAnimation;
  Worker? _purchaseWorker;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<PurchasePackageLogic>();

    // Initialize animation controllers
    _selectionAnimationController = AnimationController(
      duration: const Duration(milliseconds: 360),
      vsync: this,
    );

    _fireworkController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Purchase button animation controller
    _purchaseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Success animation controller
    _successAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // Scale animation for button press feedback
    _purchaseScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _purchaseAnimationController,
      curve: const Interval(0.0, 0.1, curve: Curves.easeInOut),
    ));

    // Pulse animation for processing state
    _purchasePulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _purchaseAnimationController,
      curve: const Interval(0.1, 1.0, curve: Curves.elasticInOut),
    ));

    // Setup purchase result listener
    _setupPurchaseListener();

    // Windows (không có IAP): lấy danh sách gói từ backend `FetchPlan`.
    if (!AppPlatform.supportsNativeIap) {
      _logic.loadWebPlans();
    }
  }

  @override
  void dispose() {
    _selectionAnimationController.dispose();
    _fireworkController.dispose();
    _purchaseAnimationController.dispose();
    _successAnimationController.dispose();
    _purchaseWorker?.dispose();
    super.dispose();
  }

  /// Setup purchase result listener - SIMPLIFIED for polling trigger only
  void _setupPurchaseListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _purchaseWorker = ever<int>(
        _logic.purchaseProvider.stateVersion,
        (_) => _handlePurchasePollingTrigger(),
      );
    });
  }

  /// Handle polling trigger - CHỈ TRIGGER KHI CÓ shouldStartPolling FLAG
  void _handlePurchasePollingTrigger() {
    final purchaseProvider = _logic.purchaseProvider;

    if (_isPurchasing && purchaseProvider.shouldStartPolling) {
      print(
          '🎯 [PURCHASE] EXPLICIT polling trigger detected from _triggerSubscriptionPolling()');
      _startSubscriptionPolling();

      purchaseProvider.clearPollingFlag();
    } else if (_isPurchasing &&
        !purchaseProvider.isLoading &&
        !purchaseProvider.isSubscribed &&
        !purchaseProvider.shouldStartPolling) {
      print('❌ [PURCHASE] Purchase failed - resetting state');
      _resetPurchaseState(false);
    }
  }

  /// Start subscription polling after successful local purchase
  Future<void> _startSubscriptionPolling() async {
    try {
      final pollingSuccess = await _logic.pollSubscription(
        context,
        onStatusUpdate: (status) {
          if (!mounted) return;
        },
      );

      // Handle polling result
      if (pollingSuccess) {
        print('✅ [PURCHASE] Subscription polling completed successfully');
        _resetPurchaseState(true);
      } else {
        print(
            '⚠️ [PURCHASE] Subscription polling completed without detecting new subscription');
        _resetPurchaseState(false);
      }
    } catch (e) {
      print('❌ [PURCHASE] Error during subscription polling: $e');
      _resetPurchaseState(false);
    }
  }

  /// Reset purchase processing state
  void _resetPurchaseState(bool success) {
    if (mounted) {
      _logic.finishPurchase();
      _purchaseAnimationController.reset();

      if (success) {
        // Show success animation immediately
        _showSuccessAnimation();
      }
    }
  }

  /// Show success animation overlay
  void _showSuccessAnimation() {
    _logic.showPurchaseSuccess();

    // Start success animation
    _successAnimationController.forward();

    // Success haptic feedback
    HapticFeedback.selectionClick();

    print('🎉 [PURCHASE] Showing success animation...');

    // Auto-close after animation completes + delay
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        print('🚪 [PURCHASE] Navigating back after successful purchase...');
        // Use callback if available (route management), otherwise use Navigator.pop
        if (widget.onNavigateBack != null) {
          widget.onNavigateBack!();
        } else {
          Navigator.of(context).pop();
        }
      }
    });
  }

  /// Enhanced smart currency formatting for better readability
  String formatCurrency(double value, String currencySymbol) {
    // Handle very large numbers with abbreviation
    if (value >= 1000000) {
      final millions = value / 1000000;
      if (millions % 1 == 0) {
        return '$currencySymbol${millions.toInt()}M';
      } else {
        return '$currencySymbol${millions.toStringAsFixed(1)}M';
      }
    } else if (value >= 10000) {
      final thousands = value / 1000;
      if (thousands % 1 == 0) {
        return '$currencySymbol${thousands.toInt()}K';
      } else {
        return '$currencySymbol${thousands.toStringAsFixed(1)}K';
      }
    }

    // For normal ranges, use enhanced formatting
    if (value % 1 == 0) {
      // Integer values - use proper thousand separators
      final formatter = NumberFormat.currency(
        symbol: currencySymbol,
        decimalDigits: 0,
        locale: 'en_US', // Ensures consistent comma separators
      );
      return formatter.format(value);
    } else {
      // Decimal values - smart decimal handling
      final formatter = NumberFormat.currency(
        symbol: currencySymbol,
        decimalDigits: value < 10
            ? 2
            : value < 100
                ? 2
                : 2,
        locale: 'en_US',
      );
      return formatter.format(value);
    }
  }

  /// Compact price formatting for per-month display
  String formatCompactPrice(double value, String currencySymbol) {
    if (value >= 1000) {
      final thousands = value / 1000;
      return '${currencySymbol}${thousands.toStringAsFixed(1)}K';
    } else if (value >= 100) {
      return '${currencySymbol}${value.toStringAsFixed(0)}';
    } else if (value >= 10) {
      return '${currencySymbol}${value.toStringAsFixed(1)}';
    } else {
      return '${currencySymbol}${value.toStringAsFixed(2)}';
    }
  }

  List<PackageModel> _createPackagesFromProducts(
      List<ProductDetails> products) {
    print('📦 [PACKAGES] ========== CREATING PACKAGES ==========');
    print('📦 [PACKAGES] Total products received: ${products.length}');

    const productOrder = [
      "ios_12m_sub",
      "ios_6m_sub",
      "ios_1m_sub",
    ];
    const durations = [365, 180, 30];

    // Calculate dynamic discounts based on monthly price
    double? monthlyPrice;
    for (final p in products) {
      if (p.id == "ios_1m_sub") {
        try {
          monthlyPrice = p.rawPrice;
          print('📦 [PACKAGES] Monthly price found: $monthlyPrice');
          break;
        } catch (e) {
          print('📦 [PACKAGES] ERROR getting monthly price: $e');
          monthlyPrice = 0;
          break;
        }
      }
    }
    // If not found, fallback to 0
    monthlyPrice ??= 0;
    final List<int> discounts = List.generate(3, (i) {
      if (i == 2 || monthlyPrice == 0) return 0; // Monthly plan, no discount
      final sortedProducts = List<ProductDetails>.from(products)
        ..sort((a, b) {
          final aIndex = productOrder.indexOf(a.id);
          final bIndex = productOrder.indexOf(b.id);
          return aIndex.compareTo(bIndex);
        });
      final p = sortedProducts.length > i ? sortedProducts[i] : null;
      if (p == null) return 0;
      final planPrice = p.rawPrice;
      // Tính tổng giá nếu mua lẻ theo tháng
      final months = durations[i] / 30.0;
      final fullPrice = (monthlyPrice ?? 0) * months;
      if (fullPrice == 0) return 0;
      final discount = ((1 - (planPrice / fullPrice)) * 100).round();
      return discount > 0 ? discount : 0;
    });

    final sortedProducts = List<ProductDetails>.from(products)
      ..sort((a, b) {
        final aIndex = productOrder.indexOf(a.id);
        final bIndex = productOrder.indexOf(b.id);
        return aIndex.compareTo(bIndex);
      });

    // Only create packages for products that are available
    final availablePackages = <PackageModel>[];

    for (int index = 0; index < 3; index++) {
      final product =
          sortedProducts.length > index ? sortedProducts[index] : null;

      if (product != null) {
        try {
          // Get the actual price from App Store with error handling
          double actualPrice;
          try {
            actualPrice = product.rawPrice;
          } catch (e) {
            // Try to parse from price string if rawPrice fails
            try {
              final priceString = product.price;
              final cleanPrice = priceString.replaceAll(RegExp(r'[^\d.,]'), '');
              actualPrice = double.parse(cleanPrice.replaceAll(',', '.'));
              print('📦 [PACKAGES] Price parsed from string: $actualPrice');
            } catch (e2) {
              print('📦 [PACKAGES] ERROR parsing price from string: $e2');
              actualPrice = 0.0;
            }
          }

          // Validate that we have a valid price
          if (actualPrice < 0) {
            actualPrice = 0.0;
          }

          double originalPrice = discounts[index] > 0
              ? actualPrice / (1 - discounts[index] / 100)
              : actualPrice;

          // Ensure we don't have negative prices
          if (originalPrice < 0) {
            originalPrice = actualPrice;
          }

          // Calculate price per month
          double pricePerMonth = actualPrice / (durations[index] / 30.0);

          // Ensure we don't have negative prices
          if (pricePerMonth < 0) {
            pricePerMonth = 0.0;
          }

          print(
              '📦 [PACKAGES] Package: ${productOrder[index]}, Actual Price: $actualPrice, Original Price: $originalPrice, Price Per Month: $pricePerMonth');

          final packageModel = PackageModel(
            id: productOrder[index],
            nameKey: index == 0
                ? 'yearlyPlan'
                : index == 1
                    ? 'sixMonthPlan'
                    : 'monthlyPlan',
            duration: durations[index],
            originalPrice: originalPrice,
            discountedPrice: actualPrice,
            pricePerMonth: pricePerMonth,
            discount: discounts[index],
            isPopular: index == 0,
            product: product,
            currencyCode: product.currencyCode,
            // Format prices with enhanced readability
            formattedOriginalPrice:
                formatCurrency(originalPrice, product.currencySymbol),
            formattedDiscountedPrice:
                formatCurrency(actualPrice, product.currencySymbol),
            formattedPricePerMonth:
                formatCompactPrice(pricePerMonth, product.currencySymbol),
          );

          availablePackages.add(packageModel);
        } catch (e) {
          print(
              '📦 [PACKAGES] ERROR creating package model for ${productOrder[index]}: $e');
          // Skip this package if there's an error
        }
      }
    }

    return availablePackages;
  }

  /// Trigger package selection animation
  void _onPackageSelected(int index) {
    if (selectedPackage == index) return;

    print('📦 [SELECTION] Package selected: index $index');
    _logic.selectPackage(index);
    print('📦 [SELECTION] selectedPackage updated to: $selectedPackage');

    // Start selection animation (tick blink)
    _selectionAnimationController.reset();
    _selectionAnimationController.forward();

    // Start firework animation
    _fireworkController.reset();
    _fireworkController.forward();

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  /// Handle purchase button press with animation
  Future<void> _onPurchasePressed(List packages) async {
    print('🛒 [PURCHASE] ========== PURCHASE BUTTON PRESSED ==========');

    if (selectedPackage >= packages.length) {
      print('🛒 [PURCHASE] ERROR: Invalid package selection!');
      return;
    }

    final selectedPkg = packages[selectedPackage];

    // Start purchase animation
    _logic.startPurchase();

    // Start button animation
    _purchaseAnimationController.forward();

    // Haptic feedback for button press
    HapticFeedback.mediumImpact();

    try {
      await _logic.buyProduct(selectedPkg.product);

      print('🛒 [PURCHASE] Purchase initiated for: ${selectedPkg.product.id}');

      // Note: Processing state will be reset by purchase listener
      // when purchase completes (success or failure)
    } catch (e) {
      print('🛒 [PURCHASE] ERROR during purchase initiation: $e');

      HapticFeedback.heavyImpact();

      _resetPurchaseState(false);
    }
  }

  /// Build purchase loading content with animation
  Widget _buildPurchaseLoadingContent(dynamic l10n) {
    return Row(
      key: const ValueKey('loading'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            _purchaseStatusText,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Build default purchase button content
  Widget _buildPurchaseDefaultContent(dynamic l10n) {
    return Row(
      key: const ValueKey('default'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.security,
          size: 20,
          color: Colors.white,
        ),
        const SizedBox(width: 8),
        Text(
          l10n.startSubscription,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  String _getLocalizedPlanName(String nameKey, dynamic l10n) {
    switch (nameKey) {
      case 'yearlyPlan':
        return l10n.yearlyPlan;
      case 'sixMonthPlan':
        return l10n.sixMonthPlan;
      case 'monthlyPlan':
        return l10n.monthlyPlan;
      default:
        return nameKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);

    return GetBuilder<PurchasePackageLogic>(
      autoRemove: false, // The route binding owns the controller, not this tab.
      builder: (_) => Stack(
        children: [
          // Main Scaffold
          BasePage(
            backgroundColor: context.appColors.pageBottom,
            title: l10n.chooseYourProtectionPlan,
            centerTitle: true,
            showLeading: widget.showLeading,
            body: Container(
              decoration: BoxDecoration(
                gradient: context.appColors.pageGradient,
              ),
              child: Stack(
                children: [
                  // Main purchase content
                  // Mobile dùng IAP (App Store/Play Store); Windows dùng
                  // Web Checkout + danh sách gói từ `FetchPlan` vì không có
                  // store billing trên desktop.
                  AppPlatform.supportsNativeIap
                      ? GetBuilder<PurchaseProvider>(
                    builder: (purchaseProvider) {
                      final packages = _createPackagesFromProducts(
                          purchaseProvider.products);

                      if (purchaseProvider.products.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: context.appColors.cyan,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.loadingPackageInfo,
                                style: TextStyle(
                                  color: context.appColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: [
                          // Subtitle text
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 8),
                            child: Text(
                              '${l10n.noCommitmentRequired} ${l10n.cancelAnytime}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.appColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),

                          // // Illustration
                          // SizedBox(
                          //   height: size.height * 0.14,
                          //   child: Center(
                          //     child: Stack(
                          //       alignment: Alignment.center,
                          //       children: [
                          //         Positioned(
                          //           child: Image.asset(
                          //             'assets/images/promotion.png',
                          //             width: 160,
                          //             height: 160,
                          //             fit: BoxFit.contain,
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),

                          const SizedBox(height: 16),

                          // Subscription options
                          Expanded(
                            child: ListView(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              children: [
                                // Yearly option
                                _buildSubscriptionOption(
                                    0, theme, packages, l10n),
                                const SizedBox(height: 16),

                                // 6-month option
                                _buildSubscriptionOption(
                                    1, theme, packages, l10n),
                                const SizedBox(height: 16),

                                // Monthly option
                                _buildSubscriptionOption(
                                    2, theme, packages, l10n),
                                const SizedBox(height: 22),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  width: double.infinity,
                                  child: AnimatedBuilder(
                                    animation: _purchaseAnimationController,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: _isPurchasing
                                            ? _purchasePulseAnimation.value
                                            : _purchaseScaleAnimation.value,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: _isPurchasing
                                                ? [
                                                    BoxShadow(
                                                      color: context
                                                          .appColors.primary
                                                          .withOpacity(0.3),
                                                      blurRadius: 12 *
                                                          _purchasePulseAnimation
                                                              .value,
                                                      spreadRadius: 2 *
                                                          _purchasePulseAnimation
                                                              .value,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: CustomButton(
                                            fullWidth: true,
                                            height: 56,
                                            onPressed: _isPurchasing
                                                ? null
                                                : () => _onPurchasePressed(
                                                    packages),
                                            backgroundColor:
                                                context.appColors.primary,
                                            foregroundColor: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(28),
                                            elevation: _isPurchasing ? 8 : 2,
                                            child: AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              transitionBuilder:
                                                  (child, animation) {
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: ScaleTransition(
                                                    scale: animation,
                                                    child: child,
                                                  ),
                                                );
                                              },
                                              child: _isPurchasing
                                                  ? _buildPurchaseLoadingContent(
                                                      l10n)
                                                  : _buildPurchaseDefaultContent(
                                                      l10n),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                      )
                      : _buildWebCheckoutContent(theme, l10n),
                ],
              ),
            ),
          ),

          if (_showingSuccess)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.8),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _successAnimationController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale:
                                0.8 + (0.4 * _successAnimationController.value),
                            child: Lottie.asset(
                              'assets/animations/success_animation.json',
                              width: 200,
                              height: 200,
                              fit: BoxFit.contain,
                              controller: _successAnimationController,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // Success message
                      AnimatedBuilder(
                        animation: _successAnimationController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _successAnimationController.value,
                            child: Column(
                              children: [
                                Text(
                                  l10n.subscriptionActivated,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.premiumFeaturesReady,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Web Checkout content (Windows / nền tảng không có IAP)
  // ------------------------------------------------------------------

  Widget _buildWebCheckoutContent(ThemeData theme, dynamic l10n) {
    final logic = _logic;

    // Đang chờ người dùng thanh toán trên trình duyệt.
    if (_isPurchasing) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              height: 44,
              width: 44,
              child: CircularProgressIndicator(color: Colors.white),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.webCheckoutWaiting,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _purchaseStatusText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),
            CustomButton(
              fullWidth: true,
              height: 52,
              onPressed: _recheckWebPayment,
              backgroundColor: context.appColors.primary,
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.circular(28),
              text: l10n.webCheckoutCheckNow,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _resetPurchaseState(false),
              child: Text(
                l10n.cancel,
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    if (logic.isWebPlansLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: context.appColors.cyan),
            const SizedBox(height: 16),
            Text(
              l10n.loadingPackageInfo,
              style: TextStyle(
                color: context.appColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    final List<WebPlan> plans = logic.webPlans;

    if (plans.isEmpty) {
      // Không lấy được danh sách gói (lỗi mạng/parse) — vẫn cho mở web checkout
      // và nhập mã để user không bị chặn mua.
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            Text(
              logic.webPlansError == null
                  ? l10n.webPlansUnavailable
                  : l10n.webPlansUnavailable,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.textSecondary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            _buildWebPrimaryButton(l10n),
            const SizedBox(height: 12),
            _buildRedeemShortcut(l10n),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          Text(
            '${l10n.noCommitmentRequired} ${l10n.cancelAnytime}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < plans.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _WebPlanCard(
              plan: plans[i],
              isSelected: selectedPackage == i,
              onTap: () => _onPackageSelected(i),
            ),
          ],
          const SizedBox(height: 22),
          _buildWebPrimaryButton(l10n),
          const SizedBox(height: 12),
          _buildRedeemShortcut(l10n),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Nút chính: mở trình duyệt để thanh toán trên website X3VPN.
  /// Trạng thái chờ thanh toán được hiển thị bởi
  /// [_buildWebCheckoutContent] (khi [_isPurchasing]).
  Widget _buildWebPrimaryButton(dynamic l10n) {
    return CustomButton(
      fullWidth: true,
      height: 56,
      onPressed: _onWebPurchasePressed,
      backgroundColor: context.appColors.primary,
      foregroundColor: Colors.white,
      borderRadius: BorderRadius.circular(28),
      elevation: 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.open_in_new, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            l10n.webCheckoutOpen,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Lối tắt nhập mã / Support Ticket — chạy pure HTTP nên hoạt động trên
  /// mọi nền tảng.
  Widget _buildRedeemShortcut(dynamic l10n) {
    return TextButton(
      onPressed: () => Get.to(() => const SupportTicketScreen()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.confirmation_number_outlined, size: 18),
          const SizedBox(width: 6),
          Text(
            l10n.redeemCodeShortcut,
            style: TextStyle(
              color: context.appColors.cyan,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onWebPurchasePressed() async {
    _logic.startPurchase();
    _purchaseAnimationController.forward();
    HapticFeedback.mediumImpact();

    final opened = await _logic.openWebCheckout();
    if (!mounted) return;
    if (!opened) {
      _resetPurchaseState(false);
      return;
    }

    // Người dùng có thể mất nhiều phút để thanh toán trên trình duyệt, nên
    // không tự poll liên tục. Chạy 1 vòng poll nền để bắt giao dịch nhanh;
    // đồng thời cho phép bấm "Kiểm tra trạng thái" để poll lại.
    unawaited(_logic.pollSubscription(context, onStatusUpdate: (_) {}).then((
        ok) {
      if (!mounted || !_isPurchasing) return;
      if (ok) _resetPurchaseState(true);
    }));
  }

  /// Cho phép người dùng chủ động kiểm tra trạng thái thanh toán web.
  void _recheckWebPayment() {
    if (_isPurchasing) return;
    _logic.startPurchase();
    _purchaseAnimationController.forward();
    unawaited(_logic.pollSubscription(context, onStatusUpdate: (_) {}).then((
        ok) {
      if (!mounted) return;
      _resetPurchaseState(ok);
    }));
  }

  Widget _buildSubscriptionOption(
      int index, ThemeData theme, List packages, l10n) {
    if (index >= packages.length) return const SizedBox.shrink();

    final package = packages[index];
    final isSelected = selectedPackage == index;
    final hasDiscount = (package.discount as int) > 0;

    return AnimatedScale(
      scale: isSelected ? 1.0 : 0.985,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isSelected
              ? context.appColors.cardLight.withValues(alpha: .96)
              : context.appColors.card.withValues(alpha: .84),
          border: Border.all(
            color: isSelected
                ? context.appColors.primary
                : context.appColors.separator,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.appColors.primary.withValues(alpha: .22),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onPackageSelected(index),
            borderRadius: BorderRadius.circular(20),
            splashColor: context.appColors.cyan.withValues(alpha: .10),
            highlightColor: context.appColors.primary.withValues(alpha: .06),
            child: Stack(
              children: [
                // Popular badge
                if (package.isPopular == true)
                  Positioned(
                    top: -1,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.appColors.primary,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        l10n.mostPopular,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Radio button with animation
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Firework particles
                          if (isSelected)
                            AnimatedBuilder(
                              animation: _fireworkController,
                              builder: (context, child) {
                                return CustomPaint(
                                  size: const Size(60, 60),
                                  painter: FireworkPainter(
                                    _fireworkController.value,
                                    context.appColors.cyan,
                                  ),
                                );
                              },
                            ),
                          // Main radio button
                          AnimatedBuilder(
                            animation: _selectionAnimationController,
                            builder: (context, child) {
                              final blinkValue = isSelected
                                  ? (1.0 -
                                              (_selectionAnimationController
                                                              .value *
                                                          2 -
                                                      1)
                                                  .abs()) *
                                          0.3 +
                                      0.7
                                  : 1.0;

                              return Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? context.appColors.primary
                                        : context.appColors.textSecondary,
                                    width: 2,
                                  ),
                                  color: isSelected
                                      ? Color.lerp(context.appColors.primary,
                                          Colors.white, 1 - blinkValue)
                                      : Colors.transparent,
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: context.appColors.primary
                                                .withOpacity(0.3 * blinkValue),
                                            blurRadius: 8,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Color.lerp(
                                            Colors.white,
                                            context.appColors.primary,
                                            1 - blinkValue),
                                      )
                                    : null,
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(width: 16),

                      // Package info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _getLocalizedPlanName(
                                      package.nameKey as String, l10n),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: context.appColors.textPrimary,
                                  ),
                                ),
                                if (hasDiscount)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6347),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '-${package.discount}%',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${package.duration} ${l10n.days}',
                              style: TextStyle(
                                fontSize: 14,
                                color: context.appColors.textSecondary,
                              ),
                            ),
                            if (hasDiscount) ...[
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          package.formattedOriginalPrice ??
                                              '', // Show original price before discount
                                          style: TextStyle(
                                            fontSize: 20,
                                            color:
                                                context.appColors.textSecondary,
                                            fontWeight: FontWeight.bold,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    package.formattedDiscountedPrice ??
                                        '', // Show discounted price
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFFF6347),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Price per month
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatCompactPrice(package.pricePerMonth,
                                package.product.currencySymbol),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.appColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            l10n.perMonth,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for firework animation
class FireworkPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  FireworkPainter(this.animationValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (animationValue == 0) return;

    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Create multiple particles
    final particleCount = 8;
    for (int i = 0; i < particleCount; i++) {
      final angle = (i * 2 * 3.14159) / particleCount;
      final distance = maxRadius * animationValue;

      final particleX = center.dx + distance * cos(angle);
      final particleY = center.dy + distance * sin(angle);

      // Fade out particles as they move away
      final opacity = (1 - animationValue).clamp(0.0, 1.0);
      paint.color = color.withOpacity(opacity * 0.8);

      // Draw particle
      canvas.drawCircle(
        Offset(particleX, particleY),
        3 * (1 - animationValue * 0.5), // Shrink as they move
        paint,
      );

      // Add sparkle effect
      paint.color = Colors.white.withOpacity(opacity * 0.6);
      canvas.drawCircle(
        Offset(particleX, particleY),
        1.5 * (1 - animationValue * 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(FireworkPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.color != color;
  }
}

/// Card hiển thị 1 gói từ `FetchPlan` cho nền tảng không có IAP (Windows).
/// Giọng thiết kế đồng bộ với [_buildSubscriptionOption] bên trên.
class _WebPlanCard extends StatelessWidget {
  const _WebPlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  final WebPlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  /// Map thời hạn gói sang tên gói quen thuộc (12 tháng / 6 tháng / 1 tháng).
  /// Backend không gửi duration thì hiển thị tên gói gốc.
  String _planName(dynamic l10n) {
    final days = plan.durationDays;
    if (days == null || days <= 0) return plan.name;
    if (days >= 330) return l10n.yearlyPlan;
    if (days >= 150 && days <= 200) return l10n.sixMonthPlan;
    if (days <= 45) return l10n.monthlyPlan;
    return plan.name;
  }

  String _currencySymbol() {
    switch (plan.currency) {
      case 'USD':
        return '\$';
      case 'VND':
        return 'đ';
      case final String code:
        return '$code ';
      case null:
        return '';
    }
  }

  String _formatAmount(double value, {int decimals = 0}) {
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(decimals);
    return '${_currencySymbol()}$text';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final price = plan.price;
    final perMonth = price != null &&
            plan.durationDays != null &&
            plan.durationDays! > 0
        ? price / (plan.durationDays! / 30.0)
        : null;

    return AnimatedScale(
      scale: isSelected ? 1.0 : 0.985,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isSelected
              ? context.appColors.cardLight.withValues(alpha: .96)
              : context.appColors.card.withValues(alpha: .84),
          border: Border.all(
            color: isSelected
                ? context.appColors.primary
                : context.appColors.separator,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: context.appColors.primary.withValues(alpha: .22),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: context.appColors.cyan.withValues(alpha: .10),
            highlightColor: context.appColors.primary.withValues(alpha: .06),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _planName(l10n),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.appColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (plan.maxMember > 1) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: context.appColors.cyan
                                      .withValues(alpha: .15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  l10n.privatePlanLabel(plan.maxMember),
                                  style: TextStyle(
                                    color: context.appColors.cyan,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (price != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            perMonth != null
                                ? '${_formatAmount(price, decimals: 2)}  ·  '
                                    '${_formatAmount(perMonth)}${l10n.perMonthSuffix}'
                                : _formatAmount(price, decimals: 2),
                            style: TextStyle(
                              color: context.appColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? context.appColors.primary
                            : context.appColors.separator,
                        width: 2,
                      ),
                      color: isSelected ? context.appColors.primary : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            size: 16, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
