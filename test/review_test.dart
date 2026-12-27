import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/visit_controller.dart';
import 'package:tax_inspector_mobile/models/visit.dart';
import 'package:tax_inspector_mobile/services/report_service.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/widgets/report_actions.dart';

import 'support/fakes.dart';
import 'visits_test.dart' show client, visitJson;

/// Sending the report to the supervisor, and fixing a returned one.
void main() {
  /// The visit on the server. The routes below change it.
  late Map<String, dynamic> saved;
  late List<String> posts;
  late List<Map<String, dynamic>> photos;
  http.Response? refusal;

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    if (request.method == 'POST') {
      posts.add(path);
      if (refusal != null) return refusal!;
      if (path.endsWith('/request-review')) {
        saved['status'] = 'review_requested';
      }
      if (path.endsWith('/resume')) saved['status'] = 'started';
    }
    if (path.endsWith('/report')) {
      return utf8Response(
        jsonEncode({
          'report_id': 9,
          'visit_id': 1,
          'qr_code': 'Q',
          'report_time': '2026-12-21 10:05:00',
          'photos': photos,
          'documents': <Object>[],
        }),
        200,
      );
    }
    return utf8Response(jsonEncode(saved), 200);
  }

  Future<VisitController> open(String status, {String? reason}) async {
    saved = visitJson(
      1,
      status: status,
      report: {'report_id': 9, 'visit_id': 1},
    )..['rejection_reason'] = reason;
    final controller = VisitController(
      visit: Visit.fromJson(saved),
      visits: VisitService(client(server), MemoryTokens('t')),
      reports: ReportService(client(server), MemoryTokens('t')),
      onSessionExpired: () {},
    );
    await controller.load();
    return controller;
  }

  Widget page(VisitController controller) => MaterialApp(
    theme: buildAppTheme(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => Scaffold(
          body: RejectionBanner.isNeeded(controller.visit)
              ? RejectionBanner(visit: controller.visit)
              : null,
          bottomNavigationBar: ReportActions.isNeeded(controller)
              ? ReportActions(controller: controller)
              : null,
        ),
      ),
    ),
  );

  setUp(() {
    posts = [];
    photos = [
      {'photo_id': 4, 'photo_url': 'report_photos/a.jpg', 'report_id': 9},
    ];
    refusal = null;
  });

  testWidgets('a started report is sent after a question', (tester) async {
    final controller = await open('started');
    await tester.pumpWidget(page(controller));
    await tester.tap(find.text('إرسال للمراجعة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('لا توجد صور'), findsNothing);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(posts, isEmpty);

    await tester.tap(find.text('إرسال للمراجعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(posts, ['/api/flutter/visits/1/request-review']);
    expect(controller.visit.status, VisitStatus.reviewRequested);
    expect(controller.canEdit, isFalse);
    expect(find.text('أُرسل المحضر للمراجعة.'), findsOneWidget);
    expect(find.text('إرسال للمراجعة'), findsNothing);
  });

  testWidgets('sending without photos warns first', (tester) async {
    photos = [];
    await tester.pumpWidget(page(await open('started')));
    await tester.tap(find.text('إرسال للمراجعة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('لا توجد صور'), findsOneWidget);
  });

  testWidgets('a file that was not uploaded stops the sending', (tester) async {
    final controller = await open('started');
    controller.uploads.add(
      PendingUpload(path: 'a.jpg', name: 'a.jpg', isPhoto: true)..failed = true,
    );
    await tester.pumpWidget(page(controller));
    expect(find.textContaining('لم تُرفع بعض الملفات'), findsOneWidget);
    expect(await controller.sendForReview(), isFalse);
    expect(posts, isEmpty);

    controller.discard(controller.uploads.single);
    await tester.pumpAndSettle();
    expect(find.textContaining('لم تُرفع بعض الملفات'), findsNothing);
  });

  testWidgets('a returned report shows why and opens again', (tester) async {
    final controller = await open('not_correct', reason: 'الصورة غير واضحة');
    await tester.pumpWidget(page(controller));
    expect(find.text('الصورة غير واضحة'), findsOneWidget);
    expect(find.text('إرسال للمراجعة'), findsNothing);

    await tester.tap(find.text('تصحيح المحضر'));
    await tester.pumpAndSettle();
    expect(posts, ['/api/flutter/visits/1/resume']);
    expect(controller.canEdit, isTrue);
    // The reason stays while the inspector is fixing it.
    expect(find.text('الصورة غير واضحة'), findsOneWidget);
    expect(find.text('إرسال للمراجعة'), findsOneWidget);
  });

  testWidgets('a refusal from the server is shown', (tester) async {
    final controller = await open('started');
    refusal = utf8Response(
      '{"message":"Only a started visit can be sent for review"}',
      409,
    );
    await tester.pumpWidget(page(controller));
    await tester.tap(find.text('إرسال للمراجعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(find.textContaining('حالة الزيارة تغيّرت'), findsOneWidget);
    expect(controller.visit.isStarted, isTrue);
  });

  test('other visits have no such button', () async {
    for (final status in ['review_requested', 'submitted', 'cancelled']) {
      final controller = await open(status, reason: 'قديم');
      expect(ReportActions.isNeeded(controller), isFalse, reason: status);
      expect(RejectionBanner.isNeeded(controller.visit), isFalse);
    }
  });
}
