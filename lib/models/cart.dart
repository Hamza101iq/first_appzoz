import '../core/utils/parsers.dart';

class CartItem {
  final int cartItemId;
  final int productId;
  final String productName;
  final String productDescription;
  final double unitPrice;
  final int quantity;
  final double totalPrice;
  final int availableStock;
  final bool isActive;

  const CartItem({
    required this.cartItemId,
    required this.productId,
    required this.productName,
    required this.productDescription,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    required this.availableStock,
    required this.isActive,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: asInt(json['cartItemId']),
      productId: asInt(json['productId']),
      productName: asString(json['productName']),
      productDescription: asString(json['productDescription']),
      unitPrice: asDouble(json['unitPrice']),
      quantity: asInt(json['quantity'], 1),
      totalPrice: asDouble(json['totalPrice']),
      availableStock: asInt(json['availableStock']),
      isActive: asBool(json['isActive'], true),
    );
  }

  bool get canIncrease => quantity < availableStock;
}

class Cart {
  final int cartId;
  final List<CartItem> items;
  final int totalItems;
  final double totalAmount;

  const Cart({
    required this.cartId,
    required this.items,
    required this.totalItems,
    required this.totalAmount,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    final items = <CartItem>[];
    final raw = json['items'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          items.add(CartItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return Cart(
      cartId: asInt(json['cartId']),
      items: items,
      totalItems: asInt(json['totalItems'], items.length),
      totalAmount: asDouble(json['totalAmount']),
    );
  }

  bool get isEmpty => items.isEmpty;
}

class HomepageBanner {
  final int? bannerId;
  final String title;
  final String? subtitle;
  final String? imageUrl;

  const HomepageBanner({
    required this.bannerId,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  factory HomepageBanner.fromJson(Map<String, dynamic> json) {
    return HomepageBanner(
      bannerId: asIntOrNull(json['bannerId'] ?? json['id']),
      title: asString(json['title']),
      subtitle: asStringOrNull(json['subtitle']),
      imageUrl: asStringOrNull(json['imageUrl']),
    );
  }
}

class HomeSection {
  final int? sectionId;
  final String title;
  final String? subTitle;
  final String type;

  const HomeSection({
    required this.sectionId,
    required this.title,
    required this.subTitle,
    required this.type,
  });

  factory HomeSection.fromJson(Map<String, dynamic> json) {
    return HomeSection(
      sectionId: asIntOrNull(json['sectionId'] ?? json['id']),
      title: asString(json['title']),
      subTitle: asStringOrNull(json['subTitle'] ?? json['subtitle']),
      type: asString(json['type']),
    );
  }
}

class HomepageData {
  final List<HomepageBanner> banners;
  final List<HomeSection> sections;

  const HomepageData({required this.banners, required this.sections});

  factory HomepageData.fromJson(Map<String, dynamic> json) {
    final banners = <HomepageBanner>[];
    final rawBanners = json['banners'];
    if (rawBanners is List) {
      for (final item in rawBanners) {
        if (item is Map) {
          banners.add(HomepageBanner.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final sections = <HomeSection>[];
    final rawSections = json['sections'];
    if (rawSections is List) {
      for (final item in rawSections) {
        if (item is Map) {
          sections.add(HomeSection.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return HomepageData(banners: banners, sections: sections);
  }

  bool get isEmpty => banners.isEmpty && sections.isEmpty;
}
