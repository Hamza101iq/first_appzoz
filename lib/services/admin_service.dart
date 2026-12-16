import '../core/api/api_client.dart';
import '../models/admin_user.dart';
import '../models/category.dart';
import '../models/checkout.dart';
import '../models/order.dart';
import '../models/promo_code.dart';

/// Everything here needs a token for an account with the Admin role.
class AdminService {
  // ---------------- categories ----------------
  static Future<List<Category>> fetchCategories() async {
    final data = await ApiClient.get('/api/v1/admin/categories', query: {
      'PageNumber': 1,
      'Limit': 100,
    });
    return _toList(data, Category.fromJson);
  }

  static Future<void> createCategory({
    required String name,
    required String description,
    int? parentCategoryId,
  }) async {
    await ApiClient.post('/api/v1/admin/categories', body: {
      'name': name,
      'description': description,
      'parentCategoryId': parentCategoryId,
    });
  }

  static Future<void> updateCategory({
    required int id,
    required String name,
    required String description,
    int? parentCategoryId,
  }) async {
    await ApiClient.put('/api/v1/admin/categories/$id', body: {
      'name': name,
      'description': description,
      'parentCategoryId': parentCategoryId,
    });
  }

  static Future<void> deleteCategory(int id) async {
    await ApiClient.delete('/api/v1/admin/categories/$id');
  }

  // ---------------- promo codes ----------------
  static Future<List<PromoCode>> fetchPromoCodes() async {
    final data = await ApiClient.get('/api/v1/admin/promo-codes', query: {
      'PageNumber': 1,
      'Limit': 100,
    });
    return _toList(data, PromoCode.fromJson);
  }

  static Future<void> createPromoCode({
    required String code,
    required String discountType,
    required double discountValue,
    required double minOrderAmount,
    required String expiryDate,
    required int usageLimit,
  }) async {
    await ApiClient.post('/api/v1/admin/promo-codes', body: {
      'code': code,
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrderAmount': minOrderAmount,
      'expiryDate': expiryDate,
      'usageLimit': usageLimit,
    });
  }

  static Future<void> deletePromoCode(int id) async {
    await ApiClient.delete('/api/v1/admin/promo-codes/$id');
  }

  static Future<void> setPromoActive(int id, bool isActive) async {
    await ApiClient.patch('/api/v1/admin/promo-codes/$id/status?isActive=$isActive');
  }

  // ---------------- shipping methods ----------------
  static Future<List<ShippingMethod>> fetchShippingMethods() async {
    final data = await ApiClient.get('/api/v1/admin/shipping-methods', query: {
      'PageNumber': 1,
      'Limit': 100,
    });
    return _toList(data, ShippingMethod.fromJson);
  }

  static Future<void> createShippingMethod({
    required String name,
    required String description,
    required double baseCost,
    required int estimatedDays,
    required bool isActive,
  }) async {
    await ApiClient.post('/api/v1/admin/shipping-methods', body: {
      'name': name,
      'description': description,
      'baseCost': baseCost,
      'estimatedDays': estimatedDays,
      'isActive': isActive,
    });
  }

  static Future<void> updateShippingMethod({
    required int id,
    required String name,
    required String description,
    required double baseCost,
    required int estimatedDays,
    required bool isActive,
  }) async {
    await ApiClient.put('/api/v1/admin/shipping-methods/$id', body: {
      'name': name,
      'description': description,
      'baseCost': baseCost,
      'estimatedDays': estimatedDays,
      'isActive': isActive,
    });
  }

  // ---------------- orders ----------------
  static Future<List<Order>> fetchOrders({String? status}) async {
    final data = await ApiClient.get('/api/v1/admin/orders', query: {
      'Status': status,
      'PageNumber': 1,
      'Limit': 50,
    });
    return _toList(data, Order.fromJson);
  }

  static Future<void> updateOrderStatus({
    required int orderId,
    required String status,
    String? notes,
  }) async {
    await ApiClient.patch('/api/v1/admin/orders/$orderId/status', body: {
      'status': status,
      'notes': notes,
    });
  }

  // ---------------- users ----------------
  static Future<List<AdminUser>> fetchUsers({String? search}) async {
    final data = await ApiClient.get('/api/v1/admin/users', query: {
      'Search': search,
      'PageNumber': 1,
      'Limit': 50,
    });
    return _toList(data, AdminUser.fromJson);
  }

  static Future<void> suspendUser(int userId) async {
    await ApiClient.patch('/api/v1/admin/users/$userId/suspend');
  }

  static Future<void> unsuspendUser(int userId) async {
    await ApiClient.patch('/api/v1/admin/users/$userId/unsuspend');
  }

  /// Works with a paged envelope or a bare array.
  static List<T> _toList<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    final items = <T>[];
    void readList(dynamic raw) {
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) items.add(parse(Map<String, dynamic>.from(item)));
        }
      }
    }

    if (data is List) {
      readList(data);
    } else if (data is Map) {
      readList(data['data']);
    }
    return items;
  }
}
