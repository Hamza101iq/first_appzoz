import '../core/api/api_client.dart';
import '../models/order.dart';
import '../models/paged_result.dart';
import '../models/product.dart';
import '../models/shipment.dart';

/// Seller endpoints. Everything lives under /api/v1/sellers/me and needs the
/// token of an account with the Seller role.
class SellerService {
  static Future<Map<String, dynamic>> fetchMyStore() async {
    final data = await ApiClient.get('/api/v1/sellers/me');
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  static Future<void> updateMyStore({
    required String storeName,
    required String storeDescription,
  }) async {
    await ApiClient.put('/api/v1/sellers/me', body: {
      'storeName': storeName,
      'storeDescription': storeDescription,
    });
  }

  static Future<PagedResult<Product>> fetchMyProducts({
    String? search,
    int pageNumber = 1,
    int limit = 20,
  }) async {
    final data = await ApiClient.get('/api/v1/sellers/me/products', query: {
      'Search': search,
      'PageNumber': pageNumber,
      'Limit': limit,
    });
    return PagedResult<Product>.fromJson(
      Map<String, dynamic>.from(data as Map),
      Product.fromJson,
    );
  }

  static Future<void> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
  }) async {
    await ApiClient.post('/api/v1/sellers/me/products', body: {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
    });
  }

  static Future<void> updateProduct({
    required int productId,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stockQuantity,
  }) async {
    await ApiClient.put('/api/v1/sellers/me/products/$productId', body: {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
    });
  }

  static Future<void> deleteProduct(int productId) async {
    await ApiClient.delete('/api/v1/sellers/me/products/$productId');
  }

  static Future<void> setProductActive(int productId, bool isActive) async {
    await ApiClient.patch('/api/v1/sellers/me/products/$productId/status', body: {
      'isActive': isActive,
    });
  }

  static Future<void> updateStock(int productId, int stockQuantity) async {
    await ApiClient.patch('/api/v1/sellers/me/products/$productId/stock', body: {
      'stockQuantity': stockQuantity,
    });
  }

  static Future<List<Order>> fetchMyOrders({String? status}) async {
    final data = await ApiClient.get('/api/v1/sellers/me/orders', query: {
      'Status': status,
      'PageNumber': 1,
      'Limit': 30,
    });
    return _toOrders(data);
  }

  static Future<List<Shipment>> fetchMyShipments() async {
    final data = await ApiClient.get('/api/v1/sellers/me/shipments', query: {
      'PageNumber': 1,
      'Limit': 30,
    });
    final shipments = <Shipment>[];
    void readList(dynamic raw) {
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            shipments.add(Shipment.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
    }

    if (data is List) {
      readList(data);
    } else if (data is Map) {
      readList(data['data']);
    }
    return shipments;
  }

  static Future<void> markShipped({
    required int shipmentId,
    String? carrier,
    String? trackingNumber,
  }) async {
    await ApiClient.patch('/api/v1/sellers/me/shipments/$shipmentId/ship', body: {
      'carrier': carrier,
      'trackingNumber': trackingNumber,
    });
  }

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
