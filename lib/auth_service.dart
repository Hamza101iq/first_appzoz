import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'https://elara3.runasp.net/api/v1/Auth';

  static String? token;
  static String? userName;

  static Future<String?> register({
    required String fullName,
    required String username,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
              'role': 'Customer',
              'phoneNumber': phone,
              'fullName': fullName,
            }),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return null;
      }
      return _readError(response.body, response.statusCode);
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static Future<String?> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json['data'];
        if (json['success'] == true && data is Map) {
          token = data['token'] as String?;
          userName = data['fullName'] as String?;
          return null;
        }
      }
      return _readError(response.body, response.statusCode);
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static Future<String?> resendVerification(String email) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/resend-verification'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) return null;
      return _readError(response.body, response.statusCode);
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static Future<String?> forgotPassword(String email) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/forgot-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 40));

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
