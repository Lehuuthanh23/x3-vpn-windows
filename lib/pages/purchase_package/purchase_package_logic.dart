import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/in_app_purchase.dart';
import 'package:x3vpn/core/services/subscription_polling_service.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/data/api/internal_api.dart';

class PurchasePackageLogic extends GetxController {
  PurchasePackageLogic(this.purchaseProvider);

  final PurchaseProvider purchaseProvider;
  int selectedPackage = 0;
  bool isPurchasing = false;
  bool showingSuccess = false;
  String purchaseStatusText = 'Processing...';

  /// Trang thanh toán web của X3VPN — dùng trên Windows (không có IAP).
  /// User đăng nhập bằng tài khoản x3vpn rồi đặt gói; app tự phát hiện giao
  /// dịch qua [SubscriptionPollingService].
  static final Uri webCheckoutUrl = Uri.parse('https://x3vpn.com');

  /// Danh sách gói từ `FetchPlan` cho nền tảng không có IAP.
  List<WebPlan> webPlans = const [];
  bool isWebPlansLoading = false;
  String? webPlansError;

  void selectPackage(int index) {
    selectedPackage = index;
    update();
  }

  void setPurchaseStatus(String status) {
    purchaseStatusText = status;
    update();
  }

  void startPurchase() {
    isPurchasing = true;
    showingSuccess = false;
    update();
  }

  void finishPurchase() {
    isPurchasing = false;
    purchaseStatusText = 'Processing...';
    update();
  }

  void showPurchaseSuccess() {
    showingSuccess = true;
    update();
  }

  Future<void> buyProduct(ProductDetails product) =>
      purchaseProvider.buyProduct(product);

  Future<bool> pollSubscription(
    BuildContext context, {
    required void Function(String status) onStatusUpdate,
  }) async {
    final accessToken = await AuthService().getAccessToken();
    if (accessToken == null || accessToken.isEmpty) return false;
    return SubscriptionPollingService.startPollingAfterPurchase(
      accessToken: accessToken,
      context: context,
      onStatusUpdate: (status) {
        setPurchaseStatus(status);
        onStatusUpdate(status);
      },
    );
  }

  // ---------------------------------------------------------------------
  // Web Checkout (Windows)
  // ---------------------------------------------------------------------

  Future<void> loadWebPlans() async {
    isWebPlansLoading = true;
    webPlansError = null;
    update();
    try {
      webPlans = await fetchPlan();
    } catch (error) {
      debugPrint('Failed to fetch web plans: $error');
      webPlans = const [];
      webPlansError = error.toString();
    } finally {
      isWebPlansLoading = false;
      update();
    }
  }

  /// Mở trình duyệt để user thanh toán trên website X3VPN.
  Future<bool> openWebCheckout() async {
    try {
      return await launchUrl(
        webCheckoutUrl,
        mode: LaunchMode.externalApplication,
      );
    } catch (error) {
      debugPrint('Failed to open web checkout: $error');
      return false;
    }
  }
}
