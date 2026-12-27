import 'package:material_ui/material_ui.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

Future<void> _tapSubmit(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'تسجيل الدخول');
  await tester.ensureVisible(button);
  await tester.tap(button);
}

void main() {
  testWidgets('shows required and email validation and uses RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = makeController((_) async => utf8Response('{}', 200));
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    expect(
      Directionality.of(tester.element(find.byType(Scaffold))),
      TextDirection.rtl,
    );
    await _tapSubmit(tester);
    await tester.pump();
    expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'invalid');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await _tapSubmit(tester);
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
  });

  testWidgets('successful login reaches inspector home', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = makeController(
      (request) async =>
          utf8Response(jsonEncode({'access_token': 't', 'user': user}), 200),
    );
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    await tester.enterText(find.byType(TextFormField).first, 'i@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await _tapSubmit(tester);
    await tester.pumpAndSettle();
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('مفتش تجريبي'), findsOneWidget);
  });

  testWidgets('shows server error above submit button', (tester) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = makeController(
      (_) async => utf8Response('{"message":"Invalid login credentials"}', 401),
    );
    await c.restore();
    await tester.pumpWidget(InspectorApp(controller: c));
    await tester.enterText(find.byType(TextFormField).first, 'i@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'pw');
    await _tapSubmit(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('server-error')), findsOneWidget);
    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
  });
}
