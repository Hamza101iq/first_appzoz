import '../core/utils/parsers.dart';

class PromoCode {
  final int promoCodeId;
  final String code;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final String? expiryDate;
  final int usageLimit;
  final bool isActive;

  const PromoCode({
    required this.promoCodeId,
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    required this.expiryDate,
    required this.usageLimit,
    required this.isActive,
  });

  factory PromoCode.fromJson(Map<String, dynamic> json) {
    return PromoCode(
      promoCodeId: asInt(json['promoCodeId'] ?? json['id']),
      code: asString(json['code']),
      discountType: asString(json['discountType'], 'Percentage'),
      discountValue: asDouble(json['discountValue']),
      minOrderAmount: asDouble(json['minOrderAmount']),
      expiryDate: asStringOrNull(json['expiryDate']),
      usageLimit: asInt(json['usageLimit']),
      isActive: asBool(json['isActive'], true),
    );
  }

  String get shortExpiry {
    final value = expiryDate;
    if (value == null || value.length < 10) return '-';
    return value.substring(0, 10);
  }
}
