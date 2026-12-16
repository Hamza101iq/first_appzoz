import '../core/utils/parsers.dart';

/// Elara list endpoints answer with:
/// { "data": [...], "pageNumber": 1, "limit": 20, "totalCount": 3, "totalPages": 1 }
class PagedResult<T> {
  final List<T> items;
  final int pageNumber;
  final int limit;
  final int totalCount;
  final int totalPages;

  const PagedResult({
    required this.items,
    required this.pageNumber,
    required this.limit,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parse,
  ) {
    final items = <T>[];
    final raw = json['data'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          items.add(parse(Map<String, dynamic>.from(item)));
        }
      }
    }
    return PagedResult<T>(
      items: items,
      pageNumber: asInt(json['pageNumber'], 1),
      limit: asInt(json['limit'], items.length),
      totalCount: asInt(json['totalCount'], items.length),
      totalPages: asInt(json['totalPages'], 1),
    );
  }

  bool get hasMore => pageNumber < totalPages;
}
