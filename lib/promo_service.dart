import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class PromoResult<T> {
  final T? data;
  final String? error;

  const PromoResult({this.data, this.error});
}

String _fmt(double v) =>
    v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(2);

class Promotion {
  final String code;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final String expiryDate;
  final bool isActive;

  const Promotion({
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    required this.expiryDate,
    required this.isActive,
  });

  factory Promotion.fromJson(Map<String, dynamic> j) {
    return Promotion(
      code: (j['code'] ?? '').toString(),
      discountType: (j['discountType'] ?? '').toString(),
      discountValue: (j['discountValue'] as num?)?.toDouble() ?? 0,
      minOrderAmount: (j['minOrderAmount'] as num?)?.toDouble() ?? 0,
      expiryDate: (j['expiryDate'] ?? '').toString(),
      isActive: j['isActive'] == true,
    );
  }

  String get discountText => discountType.toLowerCase() == 'percentage'
      ? '${_fmt(discountValue)}%'
      : _fmt(discountValue);

  String get expiryText =>
      expiryDate.length >= 10 ? expiryDate.substring(0, 10) : expiryDate;

  String get minOrderText => _fmt(minOrderAmount);
}

class PromoValidation {
  final bool isValid;
  final String? errorMessage;
  final double discountAmount;
  final double finalTotal;

  const PromoValidation({
    required this.isValid,
    this.errorMessage,
    required this.discountAmount,
    required this.finalTotal,
  });

  factory PromoValidation.fromJson(Map<String, dynamic> j) {
    return PromoValidation(
      isValid: j['isValid'] == true,
      errorMessage: j['errorMessage']?.toString(),
      discountAmount: (j['discountAmount'] as num?)?.toDouble() ?? 0,
      finalTotal: (j['finalTotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PromoService {
  static const String baseUrl = 'https://elara3.runasp.net/api/v1/promotions';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (AuthService.token != null)
      'Authorization': 'Bearer ${AuthService.token}',
  };

  static Future<PromoResult<Promotion>> getPromotion(String code) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/${Uri.encodeComponent(code)}'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        var json = jsonDecode(response.body);
        if (json is Map && json['data'] is Map) json = json['data'];
        if (json is Map) {
          return PromoResult(
            data: Promotion.fromJson(Map<String, dynamic>.from(json)),
          );
        }
        return PromoResult(error: 'Unexpected response: ${response.body}');
      }
      if (response.statusCode == 404) {
        return const PromoResult(error: 'Promo code not found');
      }
      return PromoResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return PromoResult(error: 'Connection error: $e');
    }
  }

  static Future<PromoResult<PromoValidation>> validate(
    String code,
    double orderSubTotal,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/validate'),
            headers: _headers,
            body: jsonEncode({
              'code': code,
              'orderSubTotal': orderSubTotal,
            }),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        var json = jsonDecode(response.body);
        if (json is Map && json['data'] is Map) json = json['data'];
        if (json is Map) {
          return PromoResult(
            data: PromoValidation.fromJson(Map<String, dynamic>.from(json)),
          );
        }
        return PromoResult(error: 'Unexpected response: ${response.body}');
      }
      return PromoResult(
        error: _readError(response.body, response.statusCode),
      );
    } catch (e) {
      return PromoResult(error: 'Connection error: $e');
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
