import '../core/utils/parsers.dart';

class AdminUser {
  final int id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final bool isActive;
  final List<String> roles;

  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.isActive,
    required this.roles,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final roles = <String>[];
    final raw = json['roles'] ?? json['role'];
    if (raw is List) {
      for (final role in raw) {
        roles.add(role.toString());
      }
    } else if (raw is String && raw.isNotEmpty) {
      roles.add(raw);
    }

    return AdminUser(
      id: asInt(json['id'] ?? json['userId']),
      fullName: asString(json['fullName'] ?? json['name']),
      email: asString(json['email']),
      phoneNumber: asString(json['phoneNumber']),
      isActive: asBool(json['isActive'], true),
      roles: roles,
    );
  }
}
