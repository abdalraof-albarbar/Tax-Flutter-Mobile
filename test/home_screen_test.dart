import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart'
    show BackButton, ChoiceChip, Scrollable;
import 'package:tax_inspector_mobile/controllers/auth_controller.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/auth_service.dart';
import 'package:tax_inspector_mobile/view/app.dart';

import 'support/fakes.dart';
import 'visits_test.dart' show page, visitJson;

/// Signs in with one new visit (1) and one completed visit (2).
Future<void> openHome(WidgetTester tester) async {
  final api = ApiClient(
    ApiConfig('https://example.test'),
    client: MockClient((request) async {
      if (request.url.path.endsWith('/me')) {
        return utf8Response(
          jsonEncode({
            'id': 7,
            'name': 'مفتش تجريبي',
            'email': 'i@example.com',
            'role': 'inspector',
            'is_active': true,
            'must_change_password': false,
          }),
          200,
        );
      }
      return utf8Response(
        jsonEncode(
          page([visitJson(1), visitJson(2, status: 'submitted')], 1, 1),
        ),
        200,
      );
    }),
  );
  final controller = AuthController(AuthService(api, MemoryTokens('t')));
  await controller.restore();
  await tester.pumpWidget(InspectorApp(controller: controller));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows server data and the tasks tab lists visits', (
    tester,
  ) async {
    await openHome(tester);

    expect(find.text('مفتش تجريبي'), findsOneWidget);
    expect(find.text('مهام جديدة'), findsOneWidget);
    // Recent tasks are lower on the page: scroll to them.
    await tester.scrollUntilVisible(
      find.text('محل 1'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('محل 1'), findsOneWidget);

    await tester.tap(find.text('المهام'));
    await tester.pumpAndSettle();
    expect(find.text('محل 2'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'مكتملة'));
    await tester.pumpAndSettle();
    expect(find.text('محل 1'), findsNothing);
    expect(find.text('محل 2'), findsOneWidget);
  });

  testWidgets('a number on the home screen opens its own list', (tester) async {
    await openHome(tester);
    await tester.tap(find.text('مكتملة').first);
    await tester.pumpAndSettle();
    expect(find.text('محل 2'), findsOneWidget);
    expect(find.text('محل 1'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مهام جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('محل 1'), findsOneWidget);
    expect(find.text('محل 2'), findsNothing);
  });
}
