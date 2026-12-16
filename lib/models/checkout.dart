import '../core/utils/parsers.dart';

class ShippingMethod {
  final int shippingMethodId;
  final String name;
  final String description;
  final double baseCost;
  final int estimatedDays;
  final bool isActive;

  const ShippingMethod({
    required this.shippingMethodId,
    required this.name,
    required this.description,
    required this.baseCost,
    required this.estimatedDays,
    required this.isActive,
  });

  factory ShippingMethod.fromJson(Map<String, dynamic> json) {
    return ShippingMethod(
      shippingMethodId: asInt(json['shippingMethodId'] ?? json['id']),
      name: asString(json['name']),
      description: asString(json['description']),
      baseCost: asDouble(json['baseCost']),
      estimatedDays: asInt(json['estimatedDays']),
      isActive: asBool(json['isActive'], true),
    );
  }
}

class ShippingAddress {
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'phone': phone,
        'street': street,
        'city': city,
        'state': state,
        'postalCode': postalCode,
        'country': country,
      };

  String get oneLine => '$street, $city, $state $postalCode, $country';
}

class PreviewItem {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double discount;
  final double subtotal;
  final String sellerName;

  const PreviewItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.discount,
    required this.subtotal,
    required this.sellerName,
  });

  factory PreviewItem.fromJson(Map<String, dynamic> json) {
    return PreviewItem(
      productId: asInt(json['productId']),
      productName: asString(json['productName']),
      quantity: asInt(json['quantity'], 1),
      unitPrice: asDouble(json['unitPrice']),
      discount: asDouble(json['discount']),
      subtotal: asDouble(json['subtotal']),
      sellerName: asString(json['sellerName']),
    );
  }
}

class CheckoutPreview {
  final double subTotal;
  final double discountAmount;
  final double shippingCost;
  final double totalAmount;
  final List<PreviewItem> items;
  final String? appliedPromoCode;
  final ShippingMethod? shippingMethod;

  const CheckoutPreview({
    required this.subTotal,
    required this.discountAmount,
    required this.shippingCost,
    required this.totalAmount,
    required this.items,
    required this.appliedPromoCode,
    required this.shippingMethod,
  });

  factory CheckoutPreview.fromJson(Map<String, dynamic> json) {
    final items = <PreviewItem>[];
    final rawItems = json['items'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) items.add(PreviewItem.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    final rawMethod = json['shippingMethod'];
    return CheckoutPreview(
      subTotal: asDouble(json['subTotal']),
      discountAmount: asDouble(json['discountAmount']),
      shippingCost: asDouble(json['shippingCost']),
      totalAmount: asDouble(json['totalAmount']),
      items: items,
      appliedPromoCode: asStringOrNull(json['appliedPromoCode']),
      shippingMethod: rawMethod is Map
          ? ShippingMethod.fromJson(Map<String, dynamic>.from(rawMethod))
          : null,
    );
  }
}

class PromoResult {
  final bool isValid;
  final String? errorMessage;
  final double discountAmount;
  final double finalTotal;

  const PromoResult({
    required this.isValid,
    required this.errorMessage,
    required this.discountAmount,
    required this.finalTotal,
  });

  factory PromoResult.fromJson(Map<String, dynamic> json) {
    return PromoResult(
      isValid: asBool(json['isValid']),
      errorMessage: asStringOrNull(json['errorMessage']),
      discountAmount: asDouble(json['discountAmount']),
      finalTotal: asDouble(json['finalTotal']),
    );
  }
}
