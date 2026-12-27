import '../models/visit.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// The inspector's own visits. Routes (routes/flutter.php):
///   GET   /visits            (20 per page, newest first)
///   GET   /visits/{visit}
///   POST  /visits/{visit}/start    latitude, longitude
///   POST  /visits/{visit}/request-review
///   POST  /visits/{visit}/resume
class VisitService {
  VisitService(this.api, this.tokens);
  final ApiClient api;
  final TokenStorage tokens;

  /// Reads every page, so the counts on the home screen are complete.
  Future<List<Visit>> allVisits() async {
    final visits = <Visit>[];
    var page = 1;
    var lastPage = 1;
    do {
      final data = await _call('GET', 'visits?page=$page');
      if (data is! Map || data['data'] is! List) {
        throw const ApiException('قائمة الزيارات من الخادم غير صالحة.');
      }
      visits.addAll(_parseList(data['data'] as List));
      lastPage = data['last_page'] is int ? data['last_page'] as int : page;
      page++;
    } while (page <= lastPage);
    return visits;
  }

  Future<Visit> visit(int id) async {
    final data = await _call('GET', 'visits/$id');
    return _parse(data);
  }

  /// Starts an assigned visit from the inspector's place.
  Future<Visit> start(
    int id, {
    required double latitude,
    required double longitude,
  }) async {
    await _call(
      'POST',
      'visits/$id/start',
      body: {'latitude': latitude, 'longitude': longitude},
    );
    // The answer has no business or report, so read the visit again.
    return visit(id);
  }

  /// Sends a started visit with its report to the supervisor.
  Future<Visit> requestReview(int id) async {
    await _call('POST', 'visits/$id/request-review');
    return visit(id);
  }

  /// Opens a returned visit again, so its report can be fixed.
  Future<Visit> resume(int id) async {
    await _call('POST', 'visits/$id/resume');
    return visit(id);
  }

  Future<dynamic> _call(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await tokens.read();
    if (token == null || token.isEmpty) {
      throw const ApiException('انتهت الجلسة.', statusCode: 401);
    }
    try {
      return await api.request(method, path, body: body, token: token);
    } on ApiException catch (error) {
      throw error.inArabic();
    }
  }

  List<Visit> _parseList(List items) => [
    for (final item in items) _parse(item),
  ];

  Visit _parse(dynamic data) {
    if (data is! Map) {
      throw const ApiException('بيانات الزيارة من الخادم غير صالحة.');
    }
    try {
      return Visit.fromJson(Map<String, dynamic>.from(data));
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
