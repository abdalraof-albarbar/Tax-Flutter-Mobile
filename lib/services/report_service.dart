import 'dart:typed_data';

import '../models/report.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// The report of one visit. Routes (routes/flutter.php):
///   GET  /visits/{visit}/report
///   POST /visits/{visit}/report                 latitude, longitude, report_time, qr_code
///   GET  /violation-types
///   PUT  /visits/{visit}/report/violations      violation_type_ids
///   POST /visits/{visit}/report/photos          multipart "photo"
///   POST /visits/{visit}/report/documents       multipart "document"
///   GET  /visits/{visit}/report/photos/{id}/file
///   GET  /visits/{visit}/report/documents/{id}/file
class ReportService {
  ReportService(this.api, this.tokens);
  final ApiClient api;
  final TokenStorage tokens;

  Future<Report> report(int visitId) async {
    final token = await _token();
    final data = await _guard(
      () => api.request('GET', 'visits/$visitId/report', token: token),
    );
    return _parse(data);
  }

  Future<Report> create({
    required int visitId,
    required double latitude,
    required double longitude,
    required DateTime time,
    required String qrCode,
  }) async {
    final token = await _token();
    final data = await _guard(
      () => api.request(
        'POST',
        'visits/$visitId/report',
        token: token,
        body: {
          'latitude': latitude,
          'longitude': longitude,
          'report_time': _serverTime(time),
          'qr_code': qrCode,
        },
      ),
    );
    return _parse(data);
  }

  /// All violation types (the server sends 50 per page).
  Future<List<ViolationType>> violationTypes() async {
    final token = await _token();
    final types = <ViolationType>[];
    var page = 1;
    var lastPage = 1;
    do {
      final data = await _guard(
        () => api.request('GET', 'violation-types?page=$page', token: token),
      );
      if (data is! Map || data['data'] is! List) {
        throw const ApiException('قائمة المخالفات من الخادم غير صالحة.');
      }
      for (final item in data['data'] as List) {
        types.add(_parseWith(item, ViolationType.fromJson));
      }
      lastPage = data['last_page'] is int ? data['last_page'] as int : page;
      page++;
    } while (page <= lastPage);
    return types;
  }

  Future<void> setViolations(int visitId, List<int> ids) async {
    final token = await _token();
    await _guard(
      () => api.request(
        'PUT',
        'visits/$visitId/report/violations',
        token: token,
        body: {'violation_type_ids': ids},
      ),
    );
  }

  Future<void> uploadPhoto(int visitId, String filePath) =>
      _upload('visits/$visitId/report/photos', 'photo', filePath);

  Future<void> uploadDocument(int visitId, String filePath) =>
      _upload('visits/$visitId/report/documents', 'document', filePath);

  Future<Uint8List> fileBytes(int visitId, ReportFile file) async {
    final token = await _token();
    final kind = file.isPhoto ? 'photos' : 'documents';
    return _guard(
      () => api.bytes(
        'visits/$visitId/report/$kind/${file.id}/file',
        token: token,
      ),
    );
  }

  Future<void> _upload(String path, String field, String filePath) async {
    final token = await _token();
    await _guard(
      () => api.upload(path, field: field, filePath: filePath, token: token),
    );
  }

  Future<String> _token() async {
    final token = await tokens.read();
    if (token == null || token.isEmpty) {
      throw const ApiException('انتهت الجلسة.', statusCode: 401);
    }
    return token;
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (error) {
      throw error.inArabic();
    }
  }

  /// "2026-12-21 14:05:00": the column is a timestamp without time zone.
  String _serverTime(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }

  Report _parse(dynamic data) => _parseWith(data, Report.fromJson);

  T _parseWith<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    if (data is! Map) throw const ApiException('استجابة الخادم غير صالحة.');
    try {
      return parse(Map<String, dynamic>.from(data));
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
