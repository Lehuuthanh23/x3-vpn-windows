import 'package:in_app_purchase/in_app_purchase.dart';

class PackageModel {
  const PackageModel({
    required this.id,
    required this.nameKey,
    required this.duration,
    required this.originalPrice,
    required this.discountedPrice,
    required this.pricePerMonth,
    required this.discount,
    required this.isPopular,
    required this.product,
    this.currencyCode,
    this.formattedOriginalPrice,
    this.formattedDiscountedPrice,
    this.formattedPricePerMonth,
  });

  final String id;
  final String nameKey;
  final int duration;
  final double originalPrice;
  final double discountedPrice;
  final double pricePerMonth;
  final int discount;
  final bool isPopular;
  final ProductDetails product;
  final String? currencyCode;
  final String? formattedOriginalPrice;
  final String? formattedDiscountedPrice;
  final String? formattedPricePerMonth;
}
