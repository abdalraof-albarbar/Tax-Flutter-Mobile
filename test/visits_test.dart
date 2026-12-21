import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/controllers/visit_controller.dart';
import 'package:tax_inspector_mobile/controllers/visits_controller.dart';
import 'package:tax_inspector_mobile/models/report.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/api_exception.dart';
import 'package:tax_inspector_mobile/services/location_service.dart';
import 'package:tax_inspector_mobile/services/report_service.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';

import 'support/fakes.dart';

/// A visit as GET /api/flutter/visits returns it.
Map<String, dynamic> visitJson(
  int id, {
  String status = 'مجدولة',
  Map<String, dynamic>? report,
}) => {
  'visit_id': id,
  'visit_date': '2026-12-20',
  'status': status,
  'risk_level': null,
  'tax_number': 'TX-$id',
  'employee_no': 'E2',
  'business': {
    'tax_number': 'TX-$id',
    'name': 'محل $id',
    'activity_type_id': 1,
    'status': 'نشط',
    'region_id': 1,
  },
  'report': report,
};

Map<String, dynamic> page(List<Map<String, dynamic>> items, int p, int last) =>
    {'data': items, 'current_page': p, 'last_page': last};

ApiClient client(Future<http.Response> Function(http.Request) handler) =>
    ApiClient(ApiConfig('https://example.test'), client: MockClient(handler));

void main() {
  test('allVisits reads every page with the token', () async {
    final paths = <String>[];
    final service = VisitService(
      client((request) async {
        paths.add(request.url.toString());
        expect(request.headers['Authorization'], 'Bearer t');
        final p = int.parse(request.url.queryParameters['page']!);
        return utf8Response(jsonEncode(page([visitJson(p)], p, 2)), 200);
      }),
      MemoryTokens('t'),
    );
    final visits = await service.allVisits();
    expect(paths, [
      'https://example.test/api/flutter/visits?page=1',
      'https://example.test/api/flutter/visits?page=2',
    ]);
    expect(visits.map((v) => v.title), ['محل 1', 'محل 2']);
  });

  test('setStatus sends PATCH with the backend value', () async {
    final requests = <http.Request>[];
    final service = VisitService(
      client((request) async {
        requests.add(request);
        return utf8Response(jsonEncode(visitJson(5, status: 'مكتملة')), 200);
      }),
      MemoryTokens('t'),
    );
    final visit = await service.setStatus(5, 'مكتملة');
    expect(requests.first.method, 'PATCH');
    expect(requests.first.url.path, '/api/flutter/visits/5');
    expect(jsonDecode(requests.first.body), {'status': 'مكتملة'});
    expect(visit.isCompleted, isTrue);
  });

  test('server errors become Arabic and keep the status code', () async {
    final service = VisitService(
      client(
        (_) async => utf8Response(
          '{"message":"This account has no employee record"}',
          403,
        ),
      ),
      MemoryTokens('t'),
    );
    await expectLater(
      service.allVisits(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'status', 403)
            .having((e) => e.message, 'message', contains('سجل موظف')),
      ),
    );
  });

  test('create report sends location, time and qr code', () async {
    late Map body;
    final service = ReportService(
      client((request) async {
        body = jsonDecode(request.body) as Map;
        expect(request.url.path, '/api/flutter/visits/3/report');
        return utf8Response(
          jsonEncode({
            'report_id': 9,
            'visit_id': 3,
            'status': 'بانتظار المراجعة',
            'qr_code': 'Q',
            'report_time': '2026-12-21 10:05:00',
            'latitude': '32.88',
            'longitude': 13.19,
          }),
          201,
        );
      }),
      MemoryTokens('t'),
    );
    final report = await service.create(
      visitId: 3,
      latitude: 32.88,
      longitude: 13.19,
      time: DateTime(2026, 12, 21, 10, 5),
      qrCode: 'Q',
    );
    expect(body, {
      'latitude': 32.88,
      'longitude': 13.19,
      'report_time': '2026-12-21 10:05:00',
      'qr_code': 'Q',
    });
    // PostgreSQL may send a coordinate as a string.
    expect(report.latitude, 32.88);
  });

  test('report parses photos, documents and violations', () {
    final report = Report.fromJson({
      'report_id': 1,
      'visit_id': 2,
      'status': 'بانتظار المراجعة',
      'qr_code': 'Q',
      'report_time': '2026-12-21 10:05:00',
      'latitude': 32.1,
      'longitude': 13.1,
      'photos': [
        {'photo_id': 4, 'photo_url': 'report_photos/a.jpg', 'report_id': 1},
      ],
      'documents': [
        {'document_id': 5, 'document_url': 'report_documents/b.pdf'},
      ],
      'violation_types': [
        {'violation_type_id': 7, 'name': 'عدم إشهار الأسعار'},
      ],
    });
    expect(report.photos.single.fileName, 'a.jpg');
    expect(report.documents.single.isPdf, isTrue);
    expect(report.violations.single.name, 'عدم إشهار الأسعار');
  });

  test('home counts come from the loaded visits', () async {
    final controller = VisitsController(
      VisitService(
        client(
          (_) async => utf8Response(
            jsonEncode(
              page(
                [
                  visitJson(1),
                  visitJson(
                    2,
                    report: {
                      'report_id': 8,
                      'visit_id': 2,
                      'status': 'بانتظار المراجعة',
                    },
                  ),
                  visitJson(3, status: 'مكتملة'),
                ],
                1,
                1,
              ),
            ),
            200,
          ),
        ),
        MemoryTokens('t'),
      ),
      onSessionExpired: () {},
    );
    await controller.load();
    expect(controller.newCount, 1);
    expect(controller.underReviewCount, 1);
    expect(controller.completedCount, 1);
    expect(controller.reportStatuses, ['بانتظار المراجعة']);
  });

  test('a 401 ends the session', () async {
    var expired = false;
    final controller = VisitsController(
      VisitService(
        client(
          (_) async => utf8Response('{"message":"Unauthenticated."}', 401),
        ),
        MemoryTokens('t'),
      ),
      onSessionExpired: () => expired = true,
    );
    await controller.load();
    expect(expired, isTrue);
  });

  test('file rules match the server limits', () {
    expect(VisitController.fileProblem('a.jpg', 100, isPhoto: true), isNull);
    expect(VisitController.fileProblem('a.pdf', 100, isPhoto: true), isNotNull);
    expect(VisitController.fileProblem('a.pdf', 100, isPhoto: false), isNull);
    expect(
      VisitController.fileProblem('a.png', 6 * 1024 * 1024, isPhoto: false),
      isNotNull,
    );
  });

  test('GPS readings must be accurate, fresh and not mocked', () {
    final location = LocationController(LocationService());
    GpsFix fix({double accuracy = 10, bool mocked = false, int ageSec = 0}) =>
        GpsFix(
          latitude: 32,
          longitude: 13,
          accuracy: accuracy,
          time: DateTime.now().subtract(Duration(seconds: ageSec)),
          isMocked: mocked,
        );
    expect(location.problemWith(fix()), isNull);
    expect(location.problemWith(fix(accuracy: 80)), contains('دقة'));
    expect(location.problemWith(fix(mocked: true)), contains('وهمي'));
    expect(location.problemWith(fix(ageSec: 300)), contains('قديمة'));
  });
}
