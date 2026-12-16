import '../core/api/api_client.dart';

/// Who is signed in: the token lives in [AuthService], the roles live here.
/// We read them from /api/v1/users/me right after login so the app can show
/// the seller or admin sections only to the right account.
class SessionService {
  static List<String> roles = const [];

  static bool get isSeller =>
      roles.any((role) => role.toLowerCase().contains('seller'));

  static bool get isAdmin =>
      roles.any((role) => role.toLowerCase().contains('admin'));

  static Future<void> refresh() async {
    try {
      final data = await ApiClient.get('/api/v1/users/me');
      if (data is Map) {
        final raw = data['roles'] ?? data['role'];
        final list = <String>[];
        if (raw is List) {
          for (final role in raw) {
            list.add(role.toString());
          }
        } else if (raw is String) {
          list.add(raw);
        }
        roles = list;
      } else {
        roles = const [];
      }
    } catch (_) {
      roles = const [];
    }
  }
}
