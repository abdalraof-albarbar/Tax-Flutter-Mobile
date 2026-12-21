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
    this.uploadTimeout = const Duration(seconds: 90),
  }) : _client = client ?? http.Client();
  final ApiConfig config;
  final http.Client _client;
  final Duration timeout;
  final Duration uploadTimeout;

  /// Sends JSON (when [body] is given) and returns the decoded JSON answer.
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final request = http.Request(method, config.apiRoot.resolve(path));
    request.headers.addAll(_headers(token));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await _send(request, timeout);
    return _decode(response);
  }

  /// Uploads one file as multipart form data under the field [field].
  Future<dynamic> upload(
    String path, {
    required String field,
    required String filePath,
    required String token,
  }) async {
    final request = http.MultipartRequest('POST', config.apiRoot.resolve(path));
    request.headers.addAll(_headers(token));
    try {
      request.files.add(await http.MultipartFile.fromPath(field, filePath));
    } catch (error) {
      debugPrint('Could not read file for upload: $error');
      throw const ApiException('تعذر قراءة الملف من الجهاز.');
    }
    final response = await _send(request, uploadTimeout);
    return _decode(response);
  }

  /// Downloads a protected file (report photo or document) as bytes.
  Future<Uint8List> bytes(String path, {required String token}) async {
    final request = http.Request('GET', config.apiRoot.resolve(path));
    request.headers['Authorization'] = 'Bearer $token';
    final response = await _send(request, uploadTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response); // throws the server's error
    }
    return response.bodyBytes;
  }

  Map<String, String> _headers(String? token) => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<http.Response> _send(http.BaseRequest request, Duration limit) async {
    try {
      final streamed = await _client.send(request).timeout(limit);
      return await http.Response.fromStream(streamed).timeout(limit);
    } on TimeoutException {
      throw const ApiException(
        'انتهت مهلة الاتصال بالخادم. تأكد من الشبكة ثم أعد المحاولة.',
      );
    } on http.ClientException catch (error) {
      debugPrint('HTTP connection failed: $error');
      throw const ApiException(
        'لا يوجد اتصال بالإنترنت، يرجى التحقق من الاتصال والمحاولة مرة أخرى.',
      );
    }
  }

  dynamic _decode(http.Response response) {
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
      throw ApiException(
        _serverMessage(decoded, response.statusCode),
        statusCode: response.statusCode,
        retryAfterSeconds: int.tryParse(response.headers['retry-after'] ?? ''),
      );
    }
    return decoded;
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
