/// Models for purchase validation with backend
class PurchaseValidationRequest {
  final String receiptData;
  final String? productId;
  final String? platform;

  PurchaseValidationRequest({
    required this.receiptData,
    this.productId,
    this.platform,
  });

  Map<String, dynamic> toJson() {
    return {
      'receipt_data': receiptData,
      if (productId != null) 'product_id': productId,
      if (platform != null) 'platform': platform,
    };
  }
}

class PurchaseValidationResponse {
  final bool isValid;
  final String? errorMessage;
  final int serverTime;
  final AppleReceiptInfo? receiptInfo;

  PurchaseValidationResponse({
    required this.isValid,
    this.errorMessage,
    required this.serverTime,
    this.receiptInfo,
  });

  factory PurchaseValidationResponse.fromJson(Map<String, dynamic> json) {
    return PurchaseValidationResponse(
      isValid: json['is_valid'] ?? false,
      errorMessage: json['error_message'],
      serverTime: json['server_time'] ?? 0,
      receiptInfo: json['receipt_info'] != null
          ? AppleReceiptInfo.fromJson(json['receipt_info'])
          : null,
    );
  }
}

class AppleReceiptInfo {
  final int status;
  final String? environment;
  final AppleReceipt? receipt;
  final List<AppleLatestReceiptInfo>? latestInfo;

  AppleReceiptInfo({
    required this.status,
    this.environment,
    this.receipt,
    this.latestInfo,
  });

  factory AppleReceiptInfo.fromJson(Map<String, dynamic> json) {
    return AppleReceiptInfo(
      status: json['status'] ?? 0,
      environment: json['environment'],
      receipt: json['receipt'] != null
          ? AppleReceipt.fromJson(json['receipt'])
          : null,
      latestInfo: json['latest_receipt_info'] != null
          ? (json['latest_receipt_info'] as List)
              .map((item) => AppleLatestReceiptInfo.fromJson(item))
              .toList()
          : null,
    );
  }
}

class AppleReceipt {
  final String? bundleId;
  final String? applicationVersion;
  final List<AppleInAppPurchase>? inApp;

  AppleReceipt({
    this.bundleId,
    this.applicationVersion,
    this.inApp,
  });

  factory AppleReceipt.fromJson(Map<String, dynamic> json) {
    return AppleReceipt(
      bundleId: json['bundle_id'],
      applicationVersion: json['application_version'],
      inApp: json['in_app'] != null
          ? (json['in_app'] as List)
              .map((item) => AppleInAppPurchase.fromJson(item))
              .toList()
          : null,
    );
  }
}

class AppleInAppPurchase {
  final String? productId;
  final String? transactionId;
  final String? originalTransactionId;
  final String? purchaseDate;
  final String? originalPurchaseDate;
  final String? expiresDate;
  final String? cancellationDate;
  final bool? isTrialPeriod;
  final bool? isInIntroOfferPeriod;

  AppleInAppPurchase({
    this.productId,
    this.transactionId,
    this.originalTransactionId,
    this.purchaseDate,
    this.originalPurchaseDate,
    this.expiresDate,
    this.cancellationDate,
    this.isTrialPeriod,
    this.isInIntroOfferPeriod,
  });

  factory AppleInAppPurchase.fromJson(Map<String, dynamic> json) {
    return AppleInAppPurchase(
      productId: json['product_id'],
      transactionId: json['transaction_id'],
      originalTransactionId: json['original_transaction_id'],
      purchaseDate: json['purchase_date'],
      originalPurchaseDate: json['original_purchase_date'],
      expiresDate: json['expires_date'],
      cancellationDate: json['cancellation_date'],
      isTrialPeriod: json['is_trial_period'] == 'true',
      isInIntroOfferPeriod: json['is_in_intro_offer_period'] == 'true',
    );
  }

  /// Check if this subscription is currently active
  bool get isActive {
    if (expiresDate == null) return false;
    if (cancellationDate != null) return false;

    try {
      final expirationTime =
          DateTime.fromMillisecondsSinceEpoch(int.parse(expiresDate!) * 1000);
      return DateTime.now().isBefore(expirationTime);
    } catch (e) {
      return false;
    }
  }
}

class AppleLatestReceiptInfo {
  final String? productId;
  final String? transactionId;
  final String? originalTransactionId;
  final String? purchaseDate;
  final String? originalPurchaseDate;
  final String? expiresDate;
  final String? cancellationDate;
  final bool? isTrialPeriod;
  final bool? isInIntroOfferPeriod;

  AppleLatestReceiptInfo({
    this.productId,
    this.transactionId,
    this.originalTransactionId,
    this.purchaseDate,
    this.originalPurchaseDate,
    this.expiresDate,
    this.cancellationDate,
    this.isTrialPeriod,
    this.isInIntroOfferPeriod,
  });

  factory AppleLatestReceiptInfo.fromJson(Map<String, dynamic> json) {
    return AppleLatestReceiptInfo(
      productId: json['product_id'],
      transactionId: json['transaction_id'],
      originalTransactionId: json['original_transaction_id'],
      purchaseDate: json['purchase_date'],
      originalPurchaseDate: json['original_purchase_date'],
      expiresDate: json['expires_date'],
      cancellationDate: json['cancellation_date'],
      isTrialPeriod: json['is_trial_period'] == 'true',
      isInIntroOfferPeriod: json['is_in_intro_offer_period'] == 'true',
    );
  }

  /// Check if this subscription is currently active
  bool get isActive {
    if (expiresDate == null) return false;
    if (cancellationDate != null) return false;

    try {
      final expirationTime =
          DateTime.fromMillisecondsSinceEpoch(int.parse(expiresDate!) * 1000);
      return DateTime.now().isBefore(expirationTime);
    } catch (e) {
      return false;
    }
  }
}
