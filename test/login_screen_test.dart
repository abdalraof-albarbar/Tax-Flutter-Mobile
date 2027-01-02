import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/auth_controller.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/auth_service.dart';
import 'package:tax_inspector_mobile/view/app.dart';

import 'support/fakes.dart';

const user = {
  'id': 7,
  'name': 'مفتش تجريبي',
  'email': 'i@example.com',
  'role': 'inspector',
  'is_active': true,
  'must_change_password': false,
};

AuthController makeController(
  Future<http.Response> Function(http.Request) handler,
) => AuthController(
  AuthService(
    ApiClient(ApiConfig('https://example.test'), client: MockClient(handler)),
    MemoryTokens(),
  ),
);

void main() {
  testWidgets('shows required and email validation and uses RTL', (
    tester,
  ) async {
    final c = makeController((_) async => utf8Response('{}', 200));
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
    await tester.tap(find.text('دخول'));
    await tester.pump();
    expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'invalid');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await tester.tap(find.text('دخول'));
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
  });

  testWidgets('successful login reaches inspector home', (tester) async {
    final c = makeController(
      (request) async =>
          utf8Response(jsonEncode({'access_token': 't', 'user': user}), 200),
    );
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    await tester.enterText(find.byType(TextFormField).first, 'i@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('مفتش تجريبي'), findsOneWidget);
  });

  testWidgets(
    'temporary passwords block home until the server accepts a change',
    (tester) async {
      var changeAttempts = 0;
      final c = makeController((request) async {
        switch (request.url.path) {
          case '/api/flutter/login':
            return utf8Response(
              jsonEncode({
                'access_token': 't',
                'user': {...user, 'must_change_password': true},
              }),
              200,
            );
          case '/api/flutter/me/password':
            expect(request.method, 'PUT');
            expect(request.headers['authorization'], 'Bearer t');
            expect(jsonDecode(request.body), {
              'current_password': 'temporary',
              'password': 'new-password',
              'password_confirmation': 'new-password',
            });
            changeAttempts++;
            return changeAttempts == 1
                ? utf8Response('{}', 422)
                : utf8Response('{}', 200);
          case '/api/flutter/visits':
            expect(changeAttempts, 2);
            return utf8Response('{"data":[]}', 200);
          default:
            throw StateError('Unexpected request: ${request.url.path}');
        }
      });
      await c.login('i@example.com', 'temporary');
      await tester.pumpWidget(InspectorApp(controller: c));
      expect(find.text('تغيير كلمة المرور'), findsOneWidget);
      expect(find.text('الرئيسية'), findsNothing);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'temporary');
      await tester.enterText(fields.at(1), 'new-password');
      await tester.enterText(fields.at(2), 'new-password');
      final save = find.text('حفظ كلمة المرور');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('تغيير كلمة المرور'), findsOneWidget);
      expect(find.text('الرئيسية'), findsNothing);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('الرئيسية'), findsOneWidget);
    },
  );

  testWidgets('shows server error above submit button', (tester) async {
    final c = makeController(
      (_) async => utf8Response('{"message":"Invalid login credentials"}', 401),
    );
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    await tester.enterText(find.byType(TextFormField).first, 'i@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('server-error')), findsOneWidget);
    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
  });
}
