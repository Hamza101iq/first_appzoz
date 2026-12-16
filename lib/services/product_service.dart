import '../core/api/api_client.dart';
import '../models/cart.dart';
import '../models/category.dart';
import '../models/paged_result.dart';
import '../models/product.dart';

/// Catalog calls: products, categories and the homepage.
/// These endpoints answer without a token.
class ProductService {
  static Future<PagedResult<Product>> fetchProducts({
    String? search,
    int? categoryId,
    int pageNumber = 1,
    int limit = 20,
    String? sortBy,
    String? sortOrder,
  }) async {
    final data = await ApiClient.get('/api/v1/products', query: {
      'Search': search,
      'CategoryId': categoryId,
      'IsActive': true,
      'PageNumber': pageNumber,
      'Limit': limit,
      'SortBy': sortBy,
      'SortOrder': sortOrder,
    });
    return PagedResult<Product>.fromJson(
      Map<String, dynamic>.from(data as Map),
      Product.fromJson,
    );
  }

  static Future<Product> fetchProduct(int productId) async {
    final data = await ApiClient.get('/api/v1/products/$productId');
    return Product.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<PagedResult<Category>> fetchCategories({
    String? search,
    int? parentCategoryId,
    int pageNumber = 1,
    int limit = 50,
  }) async {
    final data = await ApiClient.get('/api/v1/categories', query: {
      'Search': search,
      'ParentCategoryId': parentCategoryId,
      'PageNumber': pageNumber,
      'Limit': limit,
    });
    return PagedResult<Category>.fromJson(
      Map<String, dynamic>.from(data as Map),
      Category.fromJson,
    );
  }

  static Future<HomepageData> fetchHomepage() async {
    final data = await ApiClient.get('/api/v1/homepage');
    return HomepageData.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
