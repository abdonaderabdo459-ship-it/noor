import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// خطأ موحّد لأي طلب شبكة داخل التطبيق.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// غلاف بسيط حول `http` يوحّد قراءة JSON ومعالجة الأخطاء.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  static const Duration _timeout = Duration(seconds: 20);

  Future<dynamic> getJson(Uri uri) async {
    try {
      final http.Response response = await _httpClient
          .get(uri, headers: <String, String>{'Accept': 'application/json'})
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'تعذّر تحميل البيانات من الخدمة.',
          statusCode: response.statusCode,
        );
      }

      return jsonDecode(utf8.decode(response.bodyBytes));
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('الاتصال أخذ وقتًا أطول من المتوقع. جرّب تاني.');
    } on http.ClientException {
      throw const ApiException('مفيش اتصال بالإنترنت. اتأكد من الشبكة وجرّب تاني.');
    } on FormatException {
      throw const ApiException('البيانات الراجعة من الخدمة غير صالحة.');
    }
  }

  void dispose() => _httpClient.close();
}
