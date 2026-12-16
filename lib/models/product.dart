import '../core/utils/parsers.dart';

class Product {
  final int id;
  final int? sellerProfileId;
  final String storeName;
  final int? categoryId;
  final String categoryName;
  final String name;
  final String description;
  final double price;
  final int stockQuantity;
  final bool isActive;
  final String? mainImageUrl;
  final List<String> images;

  const Product({
    required this.id,
    required this.sellerProfileId,
    required this.storeName,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    required this.stockQuantity,
    required this.isActive,
    required this.mainImageUrl,
    required this.images,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = <String>[];
    final rawImages = json['images'];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is String && item.isNotEmpty) {
          images.add(item);
        } else if (item is Map) {
          final url = item['url'] ?? item['imageUrl'] ?? item['imagePath'];
          if (url is String && url.isNotEmpty) images.add(url);
        }
      }
    }

    return Product(
      id: asInt(json['id']),
      sellerProfileId: asIntOrNull(json['sellerProfileId']),
      storeName: asString(json['storeName']),
      categoryId: asIntOrNull(json['categoryId']),
      categoryName: asString(json['categoryName']),
      name: asString(json['name']),
      description: asString(json['description']),
      price: asDouble(json['price']),
      stockQuantity: asInt(json['stockQuantity']),
      isActive: asBool(json['isActive'], true),
      mainImageUrl: asStringOrNull(json['mainImageUrl']),
      images: images,
    );
  }

  bool get inStock => stockQuantity > 0;

  /// The list endpoint has no images array, so fall back to the main image.
  List<String> get gallery {
    if (images.isNotEmpty) return images;
    if (mainImageUrl != null && mainImageUrl!.isNotEmpty) return [mainImageUrl!];
    return const [];
  }
}
