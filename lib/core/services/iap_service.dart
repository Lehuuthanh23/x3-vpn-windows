import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:x3vpn/data/api/internal_api.dart';
import 'package:x3vpn/core/services/auth_service.dart';

/// Service quản lý In-App Purchase cho cả iOS và Android
/// Tách biệt các chức năng để dễ đọc và maintain
class IAPService {
  static final IAPService _instance = IAPService._internal();
  factory IAPService() => _instance;
  IAPService._internal();

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // Callback để thông báo kết quả purchase cho UI
  Function(PurchaseResult)? onPurchaseUpdate;

  bool _isInitialized = false;
  List<ProductDetails> _availableProducts = [];

  /// Khởi tạo IAP service
  Future<bool> initialize() async {
    try {
      final bool isAvailable = await _inAppPurchase.isAvailable();
      if (!isAvailable) {
        debugPrint('IAP: Store not available');
        return false;
      }

      _startListeningToPurchaseUpdates();
      _isInitialized = true;
      debugPrint('IAP: Initialized successfully');
      return true;
    } catch (e) {
      debugPrint('IAP: Initialization failed: $e');
      return false;
    }
  }

  /// Lấy danh sách product IDs theo nền tảng
  List<String> _getProductIds() {
    // Thứ tự: 0 = gói năm, 1 = gói 6 tháng, 2 = gói tháng
    return Platform.isIOS
        ? ['x3_yearly_ios', 'x3_6m_ios', 'x3_monthly_ios']
        : ['x3_yearly_android', 'x3_6m_android', 'x3_monthly_android'];
  }

  /// Query thông tin sản phẩm từ store
  Future<List<ProductDetails>> queryProducts() async {
    if (!_isInitialized) {
      throw Exception('IAP service not initialized');
    }

    try {
      final Set<String> productIds = _getProductIds().toSet();
      debugPrint('IAP: Querying products: $productIds');
      debugPrint('IAP: Platform: ${Platform.isIOS ? "iOS" : "Android"}');

      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(productIds);

      debugPrint('IAP: Query response - error: ${response.error?.message}');
      debugPrint(
          'IAP: Query response - products found: ${response.productDetails.length}');
      debugPrint('IAP: Query response - not found: ${response.notFoundIDs}');

      if (response.error != null) {
        // Thêm thông tin chi tiết về lỗi
        final errorMsg = 'Query products failed: ${response.error!.message}';
        debugPrint('IAP: $errorMsg');
      }

      _availableProducts = response.productDetails;
      debugPrint('IAP: Found ${_availableProducts.length} products');

      for (var product in _availableProducts) {
        debugPrint('Product: ${product.id} - ${product.price}');
      }

      // Cảnh báo nếu không tìm thấy products
      if (_availableProducts.isEmpty) {
        debugPrint(
            'IAP: WARNING - No products found! Check App Store Connect setup.');
      }

      return _availableProducts;
    } catch (e) {
      debugPrint('IAP: Query products error: $e');
      rethrow;
    }
  }

  /// Tìm product theo index (0=yearly, 1=6months, 2=monthly)
  ProductDetails? getProductByIndex(int index) {
    if (index < 0 || index >= _availableProducts.length) {
      return null;
    }

    final productIds = _getProductIds();
    if (index >= productIds.length) return null;

    final targetProductId = productIds[index];
    return _availableProducts.firstWhere(
      (product) => product.id == targetProductId,
      orElse: () => throw Exception('Product not found: $targetProductId'),
    );
  }

  /// Thực hiện mua hàng
  Future<void> buyProduct(int packageIndex) async {
    if (!_isInitialized) {
      throw Exception('IAP service not initialized');
    }

    try {
      final ProductDetails? product = getProductByIndex(packageIndex);
      if (product == null) {
        throw Exception('Product not found for index: $packageIndex');
      }

      debugPrint('IAP: Starting purchase for ${product.id}');

      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
      );

      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint('IAP: Buy product error: $e');
      _notifyPurchaseResult(PurchaseResult(
        success: false,
        message: 'Mua hàng thất bại: $e',
        productId: null,
      ));
    }
  }

  /// Khôi phục giao dịch đã mua
  Future<void> restorePurchases() async {
    if (!_isInitialized) {
      throw Exception('IAP service not initialized');
    }

    try {
      debugPrint('IAP: Restoring purchases');
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      debugPrint('IAP: Restore purchases error: $e');
      _notifyPurchaseResult(PurchaseResult(
        success: false,
        message: 'Khôi phục giao dịch thất bại: $e',
        productId: null,
      ));
    }
  }

  /// Lắng nghe cập nhật giao dịch
  void _startListeningToPurchaseUpdates() {
    _subscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () {
        debugPrint('IAP: Purchase stream closed');
        _subscription?.cancel();
      },
      onError: (error) {
        debugPrint('IAP: Purchase stream error: $error');
      },
    );
  }

  /// Xử lý cập nhật giao dịch
  Future<void> _handlePurchaseUpdates(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      await _processPurchaseDetails(purchaseDetails);
    }
  }

  /// Xử lý chi tiết giao dịch
  Future<void> _processPurchaseDetails(PurchaseDetails purchaseDetails) async {
    debugPrint(
        'IAP: Processing purchase: ${purchaseDetails.productID}, status: ${purchaseDetails.status}');
    final platform = Platform.isIOS ? "ios" : "android";
    final receipId = purchaseDetails.purchaseID;
    final productId = purchaseDetails.productID;

    switch (purchaseDetails.status) {
      case PurchaseStatus.pending:
        _notifyPurchaseResult(PurchaseResult(
          success: false,
          message: 'Giao dịch đang xử lý...',
          productId: purchaseDetails.productID,
        ));
        break;

      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        await _handleSuccessfulPurchase(receipId!, productId, platform);
        break;

      case PurchaseStatus.error:
        _handlePurchaseError(purchaseDetails);
        break;

      case PurchaseStatus.canceled:
        _notifyPurchaseResult(PurchaseResult(
          success: false,
          message: 'Giao dịch đã bị hủy',
          productId: purchaseDetails.productID,
        ));
        break;
    }

    // Hoàn thành giao dịch
    if (purchaseDetails.pendingCompletePurchase) {
      await _inAppPurchase.completePurchase(purchaseDetails);
    }
  }

  /// Xử lý giao dịch thành công
  Future<void> _handleSuccessfulPurchase(
      String receipId, String productId, String platform) async {
    try {
      // Xác thực với backend
      final bool isValid =
          await _verifyPurchaseWithBackend(receipId, productId, platform);

      if (isValid) {
        _notifyPurchaseResult(PurchaseResult(
          success: true,
          message: 'Mua hàng thành công!',
          productId: productId,
        ));
      } else {
        _notifyPurchaseResult(PurchaseResult(
          success: false,
          message: 'Xác thực giao dịch thất bại',
          productId: productId,
        ));
      }
    } catch (e) {
      debugPrint('IAP: Handle successful purchase error: $e');
      _notifyPurchaseResult(PurchaseResult(
        success: false,
        message: 'Lỗi xử lý giao dịch: $e',
        productId: productId,
      ));
    }
  }

  /// Xử lý lỗi giao dịch
  void _handlePurchaseError(PurchaseDetails purchaseDetails) {
    final String errorMessage =
        purchaseDetails.error?.message ?? 'Lỗi không xác định';
    debugPrint('IAP: Purchase error: $errorMessage');

    _notifyPurchaseResult(PurchaseResult(
      success: false,
      message: 'Giao dịch thất bại: $errorMessage',
      productId: purchaseDetails.productID,
    ));
  }

  /// Xác thực giao dịch với backend
  Future<bool> _verifyPurchaseWithBackend(
      String receiptData, String productId, String platform) async {
    try {
      final String? token = await AuthService().getAccessToken();
      if (token == null) {
        throw Exception('No access token');
      }
      print("IAP: Verifying purchase with backend...");

      // TODO: Gọi API backend để xác thực receipt
      // Ví dụ: POST /api/verify-purchase
      // Body: {
      //   "platform": Platform.isIOS ? "ios" : "android",
      //   "productId": purchaseDetails.productID,
      //   "transactionId": purchaseDetails.purchaseID,
      //   "receipt": purchaseDetails.verificationData.serverVerificationData
      // }
      final verify =
          await validatePurchaseWithBackend(receiptData: receiptData);
      if (!verify.isValid) {
        debugPrint('IAP: Backend verification failed: ${verify.errorMessage}');
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('IAP: Backend verification error: $e');
      return false;
    }
  }

  /// Thông báo kết quả purchase
  void _notifyPurchaseResult(PurchaseResult result) {
    onPurchaseUpdate?.call(result);
  }

  /// Dọn dẹp resource
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    onPurchaseUpdate = null;
    debugPrint('IAP: Service disposed');
  }

  /// Getter cho danh sách sản phẩm
  List<ProductDetails> get availableProducts => _availableProducts;

  /// Kiểm tra service đã khởi tạo chưa
  bool get isInitialized => _isInitialized;
}

/// Model cho kết quả purchase
class PurchaseResult {
  final bool success;
  final String message;
  final String? productId;

  PurchaseResult({
    required this.success,
    required this.message,
    this.productId,
  });
}
