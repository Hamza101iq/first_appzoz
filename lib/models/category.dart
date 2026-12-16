import '../core/utils/parsers.dart';

class Category {
  final int id;
  final String name;
  final int? parentCategoryId;
  final String? parentCategoryName;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.parentCategoryId,
    required this.parentCategoryName,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: asInt(json['id']),
      name: asString(json['name']),
      parentCategoryId: asIntOrNull(json['parentCategoryId']),
      parentCategoryName: asStringOrNull(json['parentCategoryName']),
      description: asString(json['description']),
    );
  }
}
