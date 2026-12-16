import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth_service.dart';

/// A readable error we can show the user directly.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// One place that knows the base URL, the token and the response envelope.
///
/// Every Elara response looks like:
///   success: { "success": true, "data": ... }
///   error:   { "success": false, "error": { "title": ..., "detail": ... } }
/// so [_unwrap] returns `data` on success and throws [ApiException] otherwise.
class ApiClient {
  static const String baseUrl = 'https://elara3.runasp.net';
  static const Duration _timeout = Duration(seconds: 40);

  static String? get token => AuthService.token;

  static Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final current = token;
    if (current != null && current.isNotEmpty) {
      headers['Authorization'] = 'Bearer $current';
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    if (query != null) {
      query.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          params[key] = value.toString();
        }
      });
    }
    final uri = Uri.parse('$baseUrl$path');
    if (params.isEmpty) return uri;
    return uri.replace(queryParameters: params);
  }

  static Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final response =
        await http.get(_uri(path, query), headers: _headers).timeout(_timeout);
    return _unwrap(response);
  }

  static Future<dynamic> post(String path, {Object? body}) async {
    final response = await http
        .post(_uri(path), headers: _headers, body: jsonEncode(body ?? const {}))
        .timeout(_timeout);
    return _unwrap(response);
  }

  static Future<dynamic> put(String path, {Object? body}) async {
    final response = await http
        .put(_uri(path), headers: _headers, body: jsonEncode(body ?? const {}))
        .timeout(_timeout);
    return _unwrap(response);
  }

  static Future<dynamic> patch(String path, {Object? body}) async {
    final response = await http
        .patch(_uri(path), headers: _headers, body: jsonEncode(body ?? const {}))
        .timeout(_timeout);
    return _unwrap(response);
  }

  static Future<dynamic> delete(String path) async {
    final response = await http.delete(_uri(path), headers: _headers).timeout(_timeout);
    return _unwrap(response);
  }

  static dynamic _unwrap(http.Response response) {
    final ok = response.statusCode >= 200 && response.statusCode < 300;

    if (response.statusCode == 204 || response.body.isEmpty) {
      if (ok) return null;
      throw ApiException(_defaultMessage(response.statusCode),
          statusCode: response.statusCode);
    }

    dynamic json;
    try {
      json = jsonDecode(response.body);
    } catch (_) {
      if (ok) return response.body;
      throw ApiException('Error ${response.statusCode}', statusCode: response.statusCode);
    }

    if (json is Map) {
      final map = Map<String, dynamic>.from(json);

      if (map['success'] == true) return map['data'];

      if (map['success'] == false) {
        final error = map['error'];
        if (error is Map && error['detail'] is String) {
          throw ApiException(error['detail'] as String, statusCode: response.statusCode);
        }
        throw ApiException(_defaultMessage(response.statusCode),
            statusCode: response.statusCode);
      }

      // ASP.NET validation errors: { "errors": { "Field": ["message"] } }
      final errors = map['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final messages = <String>[];
        errors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            messages.add(value.first.toString());
          }
        });
        if (messages.isNotEmpty) {
          throw ApiException(messages.join('\n'), statusCode: response.statusCode);
        }
      }

      // Promo endpoints answer with their own flat shape.
      if (map['errorMessage'] is String) {
        throw ApiException(map['errorMessage'] as String, statusCode: response.statusCode);
      }
      if (map['title'] is String) {
        throw ApiException(map['title'] as String, statusCode: response.statusCode);
      }

      if (ok) return map;
      throw ApiException('Error ${response.statusCode}', statusCode: response.statusCode);
    }

    if (ok) return json;
    throw ApiException('Error ${response.statusCode}', statusCode: response.statusCode);
  }

  /// Same as [post] but returns the decoded body whatever the status code.
  /// The promo endpoints answer 400 with a useful body, so we read it instead
  /// of treating it as a failure.
  static Future<Map<String, dynamic>> postRaw(String path, {Object? body}) async {
    final response = await http
        .post(_uri(path), headers: _headers, body: jsonEncode(body ?? const {}))
        .timeout(_timeout);
    if (response.body.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return <String, dynamic>{};
  }

  static String _defaultMessage(int status) {
    if (status == 401) return 'Please sign in again.';
    if (status == 403) return 'You are not allowed to do that.';
    if (status == 404) return 'Not found.';
    if (status >= 500) return 'Server error. Try again in a moment.';
    return 'Request failed ($status).';
  }
}
