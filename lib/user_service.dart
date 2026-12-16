import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class UserResult {
  final Map<String, dynamic>? data;
  final String? error;

  const UserResult({this.data, this.error});
}

class Address {
  final int id;
  final String label;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.isDefault,
  });

  factory Address.fromJson(Map<String, dynamic> j) {
    return Address(
      id: (j['id'] as num?)?.toInt() ?? 0,
      label: (j['label'] ?? '').toString(),
      street: (j['street'] ?? '').toString(),
      city: (j['city'] ?? '').toString(),
      state: (j['state'] ?? '').toString(),
      postalCode: (j['postalCode'] ?? '').toString(),
      country: (j['country'] ?? '').toString(),
      isDefault: j['isDefault'] == true,
    );
  }

  String get fullText => [
    street,
    city,
    state,
    postalCode,
    country,
  ].where((e) => e.isNotEmpty).join(', ');
}

class AddressesResult {
  final List<Address> addresses;
  final String? error;

  const AddressesResult({this.addresses = const [], this.error});
}

class UserService {
  static const String baseUrl = 'https://elara3.runasp.net/api/v1/users';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (AuthService.token != null)
      'Authorization': 'Bearer ${AuthService.token}',
  };

  // ---------- الحساب ----------

  static Future<UserResult> getMe() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/me'), headers: _headers)
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        var data = json is Map ? json['data'] : null;
        if (data is Map && data['user'] is Map) data = data['user'];
        if (data is Map) {
          return UserResult(data: Map<String, dynamic>.from(data));
        }
        return UserResult(error: 'Unexpected response: ${response.body}');
      }
      return UserResult(error: _readError(response.body, response.statusCode));
    } catch (e) {
      return UserResult(error: 'Connection error: $e');
    }
  }

  static Future<String?> updateMe({
    required String fullName,
    required String phoneNumber,
  }) {
    return _simple(
      () => http.put(
        Uri.parse('$baseUrl/me'),
        headers: _headers,
        body: jsonEncode({
          'fullName': fullName,
          'phoneNumber': phoneNumber,
        }),
      ),
    );
  }

  // ---------- العناوين ----------

  static Future<AddressesResult> getAddresses() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/me/addresses'), headers: _headers)
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json is Map ? json['data'] : null;
        if (data is List) {
          return AddressesResult(
            addresses: data
                .whereType<Map>()
                .map((e) => Address.fromJson(Map<String, dynamic>.from(e)))
                .toList(),
          );
        }
        return AddressesResult(error: 'Unexpected response: ${response.body}');
      }
      return AddressesResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return AddressesResult(error: 'Connection error: $e');
    }
  }

  static Future<String?> addAddress(Map<String, dynamic> body) {
    return _simple(
      () => http.post(
        Uri.parse('$baseUrl/me/addresses'),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
  }

  static Future<String?> updateAddress(int id, Map<String, dynamic> body) {
    return _simple(
      () => http.put(
        Uri.parse('$baseUrl/me/addresses/$id'),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
  }

  static Future<String?> deleteAddress(int id) {
    return _simple(
      () => http.delete(
        Uri.parse('$baseUrl/me/addresses/$id'),
        headers: _headers,
      ),
    );
  }

  static Future<String?> setDefaultAddress(int id) {
    return _simple(
      () => http.patch(
        Uri.parse('$baseUrl/me/addresses/$id/default'),
        headers: _headers,
      ),
    );
  }

  // ---------- مساعدات ----------

  static Future<String?> _simple(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 40));
      if (response.statusCode == 200) return null;
      return _readError(response.body, response.statusCode);
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static String _readError(String body, int status) {
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        final error = json['error'];
        if (error is Map && error['detail'] is String) {
          return error['detail'];
        }
        final errors = json['errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.map((e) => e is Map ? e['message'] : e).join('\n');
        }
        final data = json['data'] ?? json['message'] ?? json['title'];
        if (data is String) return data;
      }
    } catch (_) {}
    return 'Error $status: $body';
  }
}
