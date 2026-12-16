import '../core/api/api_client.dart';
import '../models/order.dart';

class OrderService {
  static Future<List<Order>> fetchMyOrders({int pageNumber = 1, int limit = 20}) async {
    final data = await ApiClient.get('/api/v1/users/me/orders', query: {
      'PageNumber': pageNumber,
      'Limit': limit,
      'SortBy': 'OrderDate',
      'SortOrder': 'Desc',
    });
    return _toOrders(data);
  }

  static Future<Order> fetchOrder(int orderId) async {
    final data = await ApiClient.get('/api/v1/orders/$orderId');
    return Order.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<void> cancelOrder(int orderId) async {
    await ApiClient.delete('/api/v1/orders/$orderId/cancel');
  }

  /// The list endpoint may answer with a paged envelope or a bare array.
  static List<Order> _toOrders(dynamic data) {
    final orders = <Order>[];

    void readList(dynamic raw) {
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            orders.add(Order.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
    }

    if (data is List) {
      readList(data);
    } else if (data is Map) {
      readList(data['data']);
    }

    return orders;
  }
}
