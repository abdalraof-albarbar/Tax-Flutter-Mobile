import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this.config, {
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();
  final ApiConfig config;
  final http.Client _client;
  final Duration timeout;

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (token != null) headers['Authorization'] = 'Bearer $token';
    try {
      final uri = config.apiRoot.resolve(path);
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(timeout);
      dynamic decoded;
      if (response.bodyBytes.isNotEmpty) {
        try {
          // JSON is UTF-8 even when the server sends no charset.
          decoded = jsonDecode(utf8.decode(response.bodyBytes));
        } on FormatException {
          throw const ApiException('استجابة الخادم غير صالحة.');
        }
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = _serverMessage(decoded, response.statusCode);
        throw ApiException(
          message,
          statusCode: response.statusCode,
          retryAfterSeconds: int.tryParse(
            response.headers['retry-after'] ?? '',
          ),
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'انتهت مهلة الاتصال بالخادم. تأكد من الشبكة ثم أعد المحاولة.',
      );
    } on http.ClientException catch (error) {
      debugPrint('HTTP connection failed: $error');
      throw ApiException(_connectionMessage(error));
    } on FormatException catch (error) {
      debugPrint('Invalid API data: $error');
      throw ApiException(error.message);
    } catch (error, stack) {
      debugPrint('Unexpected API request failure: $error\n$stack');
      rethrow;
    }
  }

  String _connectionMessage(http.ClientException error) {
    final text = error.toString().toLowerCase();
    final isBrowserCors =
        kIsWeb &&
        (text.contains('failed to fetch') ||
            text.contains('xmlhttprequest error'));
    if (isBrowserCors) {
      return 'تعذر الاتصال من المتصفح بسبب قيود CORS في الخادم. شغّل التطبيق على Android أو Windows، أو فعّل CORS لمسار /api/flutter على الخادم.';
    }
    return 'تعذر الاتصال بالخادم. تأكد من عنوان الخادم ثم أعد المحاولة.';
  }

  String _serverMessage(dynamic data, int status) {
    if (data is Map &&
        data['message'] is String &&
        (data['message'] as String).isNotEmpty) {
      return data['message'] as String;
    }
    if (status >= 500) return 'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.';
    return 'تعذر إكمال الطلب (رمز $status).';
  }
}
