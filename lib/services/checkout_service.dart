import '../core/api/api_client.dart';
import '../models/checkout.dart';

class PlaceOrderResult {
  final bool success;
  final String message;
  final int? orderId;
  final String? redirectUrl;

  const PlaceOrderResult({
    required this.success,
    required this.message,
    this.orderId,
    this.redirectUrl,
  });
}

class CheckoutService {
  static Future<List<ShippingMethod>> fetchShippingMethods() async {
    final data = await ApiClient.get('/api/v1/shipping-methods');
    final methods = <ShippingMethod>[];
    if (data is List) {
      for (final item in data) {
        if (item is Map) {
          methods.add(ShippingMethod.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    methods.removeWhere((method) => !method.isActive);
    return methods;
  }

  static Future<CheckoutPreview> preview({
    required int cartId,
    required int shippingMethodId,
    required ShippingAddress address,
    String? promoCode,
  }) async {
    final data = await ApiClient.post('/api/v1/checkout/preview', body: {
      'cartId': cartId,
      'shippingMethodId': shippingMethodId,
      'shippingAddress': address.toJson(),
      'promoCode': promoCode,
    });
    return CheckoutPreview.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<PromoResult> validatePromo({
    required String code,
    required double orderSubTotal,
  }) async {
    final json = await ApiClient.postRaw('/api/v1/promotions/validate', body: {
      'code': code,
      'orderSubTotal': orderSubTotal,
    });
    return PromoResult.fromJson(json);
  }

  /// The order response shape was not documented, so this reads whatever comes
  /// back: an order object, a plain id, or a PayPal redirect link.
  static Future<PlaceOrderResult> placeOrder({
    required int cartId,
    required int shippingMethodId,
    required ShippingAddress address,
    required String paymentMethod,
    String? promoCode,
  }) async {
    final data = await ApiClient.post('/api/v1/checkout', body: {
      'cartId': cartId,
      'shippingMethodId': shippingMethodId,
      'shippingAddress': address.toJson(),
      'paymentMethod': paymentMethod,
      'promoCode': promoCode,
    });

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final id = map['orderId'] ?? map['id'];
      final url = map['redirectUrl'] ?? map['paymentUrl'] ?? map['url'];
      return PlaceOrderResult(
        success: true,
        message: 'Order placed successfully',
        orderId: id is int ? id : int.tryParse(id?.toString() ?? ''),
        redirectUrl: url is String ? url : null,
      );
    }

    if (data is String) {
      final isLink = data.startsWith('http');
      return PlaceOrderResult(
        success: true,
        message: isLink ? 'Continue to the payment page' : data,
        redirectUrl: isLink ? data : null,
      );
    }

    if (data is int) {
      return PlaceOrderResult(success: true, message: 'Order placed successfully', orderId: data);
    }

    return const PlaceOrderResult(success: true, message: 'Order placed successfully');
  }
}
