import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ReferralResult<T> {
  final T? data;
  final String? error;

  const ReferralResult({this.data, this.error});
}

class ReferralService {
  // نسخة /api/v1/referrals بترجع 404، فبنستخدم /api/referrals
  static const String baseUrl = 'https://elara3.runasp.net/api/referrals';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (AuthService.token != null)
      'Authorization': 'Bearer ${AuthService.token}',
  };

  static Future<ReferralResult<String>> getMyCode() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/my-code'), headers: _headers)
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map) {
          final code =
              json['code'] ??
              (json['data'] is Map ? json['data']['code'] : null);
          if (code != null) return ReferralResult(data: code.toString());
        }
        return ReferralResult(error: 'Unexpected response: ${response.body}');
      }
      return ReferralResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return ReferralResult(error: 'Connection error: $e');
    }
  }

  // بترجّع رسالة النجاح في data، أو الخطأ في error
  static Future<ReferralResult<String>> apply(String code) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/apply'),
            headers: _headers,
            body: jsonEncode({'code': code}),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json is Map && json['isSuccess'] == false) {
          return ReferralResult(
            error: (json['errorMessage'] ?? 'Could not apply the code')
                .toString(),
          );
        }
        final points = json is Map ? json['rewardPoints'] : null;
        if (points is num && points > 0) {
          return ReferralResult(data: 'Code applied. You got $points points');
        }
        return const ReferralResult(data: 'Code applied');
      }
      return ReferralResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return ReferralResult(error: 'Connection error: $e');
    }
  }

  static Future<String?> invite(String friendEmail) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/invite'),
            headers: _headers,
            body: jsonEncode({'friendEmail': friendEmail}),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) return null;
      return _readError(response.body, response.statusCode);
    } catch (e) {
      return 'Connection error: $e';
    }
  }

  static Future<ReferralResult<List<Map<String, dynamic>>>> getHistory() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/history'), headers: _headers)
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        var json = jsonDecode(response.body);
        if (json is Map && json['data'] is List) json = json['data'];
        if (json is List) {
          return ReferralResult(
            data: json
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList(),
          );
        }
        return ReferralResult(error: 'Unexpected response: ${response.body}');
      }
      return ReferralResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return ReferralResult(error: 'Connection error: $e');
    }
  }

  static String _readError(String body, int status) {
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['errorMessage'] is String) return json['errorMessage'];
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
    return body.isEmpty ? 'Error $status' : 'Error $status: $body';
  }
}
