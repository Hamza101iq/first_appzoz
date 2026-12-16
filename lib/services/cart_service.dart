import '../core/api/api_client.dart';
import '../models/cart.dart';

/// The cart belongs to whoever is signed in (Authorization: Bearer ...).
/// There is no "create cart" call: the first add creates it.
class CartService {
  static const String _path = '/api/v1/customers/me/cart/items';

  static Future<Cart> fetchCart() async {
    final data = await ApiClient.get(_path);
    return Cart.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<CartItem> addItem({
    required int productId,
    int quantity = 1,
  }) async {
    final data = await ApiClient.post(_path, body: {
      'productId': productId,
      'quantity': quantity,
    });
    return CartItem.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// The path takes the product id, not the cart item id.
  static Future<CartItem> updateQuantity({
    required int productId,
    required int quantity,
  }) async {
    final data = await ApiClient.patch('$_path/$productId/quantity', body: {
      'quantity': quantity,
    });
    return CartItem.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<void> removeItem(int productId) async {
    await ApiClient.delete('$_path/$productId');
  }
}
