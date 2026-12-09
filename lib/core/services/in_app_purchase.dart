import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/utils/app_platform.dart';

/// Production-ready In-App Purchase service
/// Uses App Store/Play Store as the single source of truth for subscription status
class PurchaseProvider extends GetxController {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  List<ProductDetails> _products = [];
  List<String> _notFoundIds = [];
  bool _isSubscribed = false;
  bool _isLoading = false;
  bool _isInitializing = false;
  bool _isAvailable = false;
  bool _shouldStartPolling = false;
  bool _isNewPurchaseFlow = false;
  String? _queryProductError;

  int _selectedPlan = 0;
  final RxInt stateVersion = 0.obs;

  void _notify() {
    update();
    stateVersion.value++;
  }

  List<ProductDetails> get products => _products;
  List<String> get notFoundIds => _notFoundIds;
  bool get isSubscribed => _isSubscribed;
  bool get isLoading => _isLoading;
  bool get isAvailable => _isAvailable;
  bool get shouldStartPolling => _shouldStartPolling;
  String? get queryProductError => _queryProductError;
  int get selectedPlan => _selectedPlan;

  PurchaseProvider() {
    _initialize();
  }

  void selectPlan(int index) {
    _selectedPlan = index;
    _notify();
  }

  /// Initialize the purchase service
  Future<void> _initialize() async {
    // `in_app_purchase` has no Windows implementation; touching the platform
    // channel there throws. Desktop uses the Web Checkout flow instead
    // (see PackageScreen on Windows), so mark the store as unavailable.
    if (!AppPlatform.supportsNativeIap) {
      _isAvailable = false;
      _isLoading = false;
      _products = [];
      _notFoundIds = [];
      _queryProductError = 'In-app purchases are not available on this platform';
      _notify();
      return;
    }

    _isLoading = true;
    _notify();

    try {
      // Check if in-app purchases are available
      final bool available = await _inAppPurchase.isAvailable();
      _isAvailable = available;

      if (!available) {
        print('[IAP] In-app purchases are not available');
        _isLoading = false;
        _products = [];
        _notFoundIds = [];
        _queryProductError = 'In-app purchases are not available';
        _notify();
        return;
      }

      print('[IAP] In-app purchases available');

      // Set up the payment queue delegate for iOS
      if (Platform.isIOS) {
        final InAppPurchaseStoreKitPlatformAddition iosPlatformAddition =
            _inAppPurchase
                .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
        await iosPlatformAddition.setDelegate(_ExamplePaymentQueueDelegate());
        print('[IAP] iOS payment queue delegate set up successfully');
      }

      // Listen for purchase updates
      _subscription = _inAppPurchase.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (error) {
          print('Purchase Stream Error: $error');
          _isLoading = false;
          _notify();
        },
      );

      // Fetch products
      await _fetchProducts();
    } catch (e) {
      print('Error initializing purchase service: $e');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Fetch available products from the App Store/Play Store
  Future<void> _fetchProducts() async {
    _isLoading = true;
    _notify();

    try {
      // Define the desired order
      const List<String> productOrder = [
        "ios_12m_sub",
        "ios_6m_sub",
        "ios_1m_sub",
      ];
      final Set<String> productIds = productOrder.toSet();

      print('[IAP] Querying products: $productIds');
      print(
          '[IAP] Environment: ${kDebugMode ? "LOCAL (Xcode/StoreKit)" : "PRODUCTION (TestFlight/AppStore)"}');

      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(productIds);

      // Debug: Always log the response details
      print('[IAP] Response error: ${response.error}');
      print('[IAP] Found ${response.productDetails.length} products');
      print('[IAP] Not found IDs: ${response.notFoundIDs}');

      if (response.error != null) {
        print("[IAP] ❌ Error fetching products: ${response.error}");
        print("[IAP] Error details: ${response.error?.details}");
        print("[IAP] Error code: ${response.error?.code}");

        _queryProductError = response.error!.message;
        _products = response.productDetails;
        _notFoundIds = response.notFoundIDs;

        if (kDebugMode) {
          print("[IAP] 🚨 LOCAL TESTING CHECKLIST:");
          print("[IAP] 1. Is StoreKit Configuration selected in Xcode scheme?");
          print(
              "[IAP] 2. Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration");
          print(
              "[IAP] 3. Are products in subscriptionGroups (not products array)?");
          print("[IAP] 4. Clean build and restart simulator/device");
        }

        _isLoading = false;
        _notify();
        return;
      }

      // Handle case where no products found (common in local testing)
      if (response.productDetails.isEmpty) {
        print("[IAP] ⚠️  No products found! This is the main issue.");
        print("[IAP] Not found IDs: ${response.notFoundIDs}");

        _queryProductError = null;
        _products = response.productDetails;
        _notFoundIds = response.notFoundIDs;

        if (kDebugMode && response.notFoundIDs.isNotEmpty) {
          print("[IAP] 🔧 SOLUTIONS FOR LOCAL TESTING:");
          print("[IAP] 1. Check Xcode scheme has StoreKit config selected");
          print(
              "[IAP] 2. Verify StoreKit2Configuration.storekit has subscriptions in subscriptionGroups");
          print("[IAP] 3. Clean build: Product → Clean Build Folder");
          print("[IAP] 4. Restart Xcode and simulator");
          print(
              "[IAP] 5. If still failing, test on TestFlight (which works for you)");
        }

        _isLoading = false;
        _notify();
        return;
      }

      // Success case: products found
      print(
          "[IAP] ✅ Successfully found ${response.productDetails.length} products");

      _queryProductError = null;
      _notFoundIds = response.notFoundIDs;

      // Sort the products to match the desired order
      _products = List<ProductDetails>.from(response.productDetails)
        ..sort((a, b) =>
            productOrder.indexOf(a.id).compareTo(productOrder.indexOf(b.id)));

      // Debug: Log found products
      for (final product in _products) {
        print(
            "[IAP] Product: ${product.id} - ${product.title} - ${product.price}");
      }

      // Check initial subscription status - DISABLED to prevent restore polling
      // await _checkInitialSubscriptionStatus(response.productDetails);
      print(
          '[IAP] 🚫 Skipping automatic restore - subscription status will be checked via backend only');
    } catch (e) {
      print("Error in _fetchProducts: $e");
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // REMOVED: _checkInitialSubscriptionStatus() - caused 18 restore purchases trigger polling
  // Now subscription status will be checked via backend polling only

  /// Purchase a product
  Future<void> buyProduct(ProductDetails product) async {
    print('[IAP] ========== STARTING PURCHASE =========');
    print('[IAP] Product ID: ${product.id}');
    print('[IAP] Product title: ${product.title}');
    print('[IAP] Product price: ${product.rawPrice}');
    print('[IAP] Product currency: ${product.currencyCode}');

    _isNewPurchaseFlow = true;
    _isLoading = true;
    _notify();

    try {
      // Check if in-app purchases are available
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) {
        throw Exception('In-app purchases are not available');
      }
      final userId = await AuthService().getUserId();

      // Create purchase parameter
      final PurchaseParam purchaseParam =
          PurchaseParam(productDetails: product, applicationUserName: userId);
      final success =
          await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
      print('[IAP] Purchase flow initiated: $success');
    } catch (e) {
      print('[IAP] Purchase error: $e');
      _isLoading = false;
      _notify();
      rethrow;
    }
  }

  /// Handle purchase updates from the App Store/Play Store
  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    print('[IAP] Received ${purchases.length} purchase update(s)');
    for (final purchase in purchases) {
      await _processSinglePurchase(purchase);
    }
  }

  /// Process a single purchase update
  Future<void> _processSinglePurchase(PurchaseDetails purchase) async {
    print('[IAP] ========== PROCESSING PURCHASE ==========');
    print('[IAP] Product ID: ${purchase.productID}');
    print('[IAP] Status: ${purchase.status}');
    print('[IAP] Transaction ID: ${purchase.purchaseID ?? "null"}');

    try {
      // StoreKit still asks the app to finish a canceled transaction.
      // Finishing it must not be treated as a successful purchase.
      await _finishTransaction(purchase);
      switch (purchase.status) {
        case PurchaseStatus.pending:
          await _handlePendingPurchase(purchase);
          break;

        case PurchaseStatus.purchased:
          await _handleSuccessfulPurchase(purchase);
          _triggerSubscriptionPolling();
          break;

        case PurchaseStatus.restored:
          await _handleRestoredPurchase(purchase);
          break;

        case PurchaseStatus.error:
          await _handleFailedPurchase(purchase);
          break;

        case PurchaseStatus.canceled:
          await _handleCanceledPurchase(purchase);
          break;
      }
    } catch (e) {
      print('[IAP] Error processing purchase ${purchase.productID}: $e');
      _isLoading = false;
      _isSubscribed = false;
      _notify();
    }
  }

  /// Handle pending purchase
  Future<void> _handlePendingPurchase(PurchaseDetails purchase) async {
    print('[IAP] Purchase pending - showing loading state');
    _isLoading = true;
    _notify();
  }

  /// Handle successful purchase
  Future<void> _handleSuccessfulPurchase(PurchaseDetails purchase) async {
    print('[IAP] Processing successful purchase');
    await _validateAndUpdateSubscription(purchase);
  }

  /// Handle restored purchase
  Future<void> _handleRestoredPurchase(PurchaseDetails purchase) async {
    // Skip restored purchases during initialization
    if (_isInitializing) {
      print('[IAP] Skipping restored purchase during initialization');
      return;
    }

    print('[IAP] Processing restored purchase');
    await _validateAndUpdateSubscription(purchase);
    _triggerSubscriptionPolling();
  }

  /// Handle failed purchase
  Future<void> _handleFailedPurchase(PurchaseDetails purchase) async {
    print('[IAP] Purchase failed: ${purchase.error?.message}');
    _stopPurchaseFlow();
  }

  /// Handle canceled purchase
  Future<void> _handleCanceledPurchase(PurchaseDetails purchase) async {
    print('[IAP] Purchase canceled by user');
    _stopPurchaseFlow();
  }

  void _stopPurchaseFlow() {
    _isLoading = false;
    _isSubscribed = false;
    _isNewPurchaseFlow = false;
    _shouldStartPolling = false;
    _notify();
  }

  /// Validate purchase locally only, backend polling handled separately
  Future<void> _validateAndUpdateSubscription(PurchaseDetails purchase) async {
    print('[IAP] Starting local validation');

    // Local verification first
    final bool isValid = await _verifyPurchase(purchase);
    if (!isValid) {
      print('[IAP] Local verification failed');
      _handleInvalidPurchase(purchase);
      _isLoading = false;
      _isSubscribed = false;
      _notify();
      return;
    }

    // Get receipt data for logging
    final receiptData = purchase.verificationData.serverVerificationData;
    if (receiptData.isEmpty) {
      print('[IAP] WARNING: Receipt data is empty!');
      _isLoading = false;
      _isSubscribed = false;
      _notify();
      return;
    }

    print('[IAP] Receipt data length: ${receiptData.length}');
    print('[IAP] Local purchase validation SUCCESS');

    print('[IAP] Receipt validation passed');
  }

  Future<void> _finishTransaction(PurchaseDetails purchase) async {
    if (!purchase.pendingCompletePurchase) return;
    try {
      await _inAppPurchase.completePurchase(purchase);
      print('[IAP] Store transaction finished');
    } catch (e) {
      print('[IAP] Error finishing transaction: $e');
      rethrow;
    }
  }

  void _triggerSubscriptionPolling() {
    if (_isInitializing) {
      print('[IAP] Skipping polling during initialization');
      _isSubscribed = true;
      _isLoading = false;
      _notify();
      return;
    }

    if (!_isNewPurchaseFlow) {
      print('[IAP] Skipping polling - not a new purchase');
      _isSubscribed = true;
      _isLoading = false;
      _notify();
      return;
    }

    print('[IAP] Triggering subscription polling');
    _isSubscribed = true;
    _isLoading = false;
    _shouldStartPolling = true;
    _isNewPurchaseFlow = false;
    _notify();
  }

  void clearPollingFlag() {
    _shouldStartPolling = false;
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchase) async {
    return purchase.verificationData.serverVerificationData.isNotEmpty;
  }

  void _handleInvalidPurchase(PurchaseDetails purchase) {
    print('[IAP] Invalid purchase: ${purchase.productID}');
  }

  /// Restore purchases from the App Store/Play Store
  Future<void> restorePurchases() async {
    print('Restoring purchases...');
    _isLoading = true;
    _notify();

    try {
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      print('Error restoring purchases: $e');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void clearSubscriptionState() {
    _isSubscribed = false;
    _notify();
  }

  Future<bool> refreshSubscriptionStatus() async {
    print('Refreshing subscription status from store');

    try {
      // Clear current state
      _isSubscribed = false;
      _notify();

      // Restore purchases to get latest status
      await restorePurchases();

      // Wait for purchase stream to update (with timeout)
      await Future.any([
        Future.delayed(const Duration(seconds: 5)),
        Future.doWhile(() async {
          await Future.delayed(const Duration(milliseconds: 100));
          return !_isLoading; // Stop waiting when loading is complete
        })
      ]);

      print('Subscription status after refresh: $_isSubscribed');
      return _isSubscribed;
    } catch (e) {
      print('Error refreshing subscription status: $e');
      _isSubscribed = false;
      _notify();
      return false;
    }
  }

  @override
  void onClose() {
    print('Disposing PurchaseProvider');
    _subscription?.cancel();

    // Clean up the payment queue delegate for iOS
    if (Platform.isIOS) {
      final InAppPurchaseStoreKitPlatformAddition iosPlatformAddition =
          _inAppPurchase
              .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
      iosPlatformAddition.setDelegate(null);
    }

    super.onClose();
  }
}

/// Example implementation of the SKPaymentQueueDelegate
class _ExamplePaymentQueueDelegate implements SKPaymentQueueDelegateWrapper {
  @override
  bool shouldContinueTransaction(
      SKPaymentTransactionWrapper transaction, SKStorefrontWrapper storefront) {
    return true;
  }

  @override
  bool shouldShowPriceConsent() {
    return false;
  }
}
