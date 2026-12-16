import '../core/utils/parsers.dart';

class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final quantity = asInt(json['quantity'], 1);
    final unitPrice = asDouble(json['unitPrice'] ?? json['price']);
    return OrderItem(
      productId: asInt(json['productId']),
      productName: asString(json['productName'] ?? json['name']),
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: asDouble(json['totalPrice'] ?? json['subtotal'], unitPrice * quantity),
    );
  }
}

/// The order endpoints had no documented response shape, so every field here
/// falls back to a sensible default instead of crashing on a missing key.
class Order {
  final int id;
  final String status;
  final String? orderDate;
  final double totalAmount;
  final double subTotal;
  final double shippingCost;
  final double discountAmount;
  final List<OrderItem> items;
  final String? shippingAddress;

  const Order({
    required this.id,
    required this.status,
    required this.orderDate,
    required this.totalAmount,
    required this.subTotal,
    required this.shippingCost,
    required this.discountAmount,
    required this.items,
    required this.shippingAddress,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = <OrderItem>[];
    final rawItems = json['items'] ?? json['orderItems'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) items.add(OrderItem.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    final rawAddress = json['shippingAddress'];
    String? address;
    if (rawAddress is String) {
      address = rawAddress;
    } else if (rawAddress is Map) {
      final parts = [
        rawAddress['street'],
        rawAddress['city'],
        rawAddress['state'],
        rawAddress['country'],
      ].where((part) => part != null && part.toString().isNotEmpty).join(', ');
      address = parts.isEmpty ? null : parts;
    }

    final total = asDouble(json['totalAmount'] ?? json['total']);
    final subTotal = asDouble(json['subTotal'] ?? json['subtotal'], total);

    return Order(
      id: asInt(json['orderId'] ?? json['id']),
      status: asString(json['status'], 'Pending'),
      orderDate: asStringOrNull(json['orderDate'] ?? json['createdAt']),
      totalAmount: total,
      subTotal: subTotal,
      shippingCost: asDouble(json['shippingCost']),
      discountAmount: asDouble(json['discountAmount']),
      items: items,
      shippingAddress: address,
    );
  }

  String get shortDate {
    final value = orderDate;
    if (value == null || value.length < 10) return '';
    return value.substring(0, 10);
  }

  bool get canCancel => status.toLowerCase() != 'cancelled' && status.toLowerCase() != 'delivered';
}
