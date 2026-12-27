import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/controllers/route_controller.dart';
import 'package:tax_inspector_mobile/controllers/visit_controller.dart';
import 'package:tax_inspector_mobile/models/visit.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/directions_service.dart';
import 'package:tax_inspector_mobile/services/report_service.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/visit_route_screen.dart';

import 'route_test.dart' show FakeLocation, FakeScreen, business, roadJson;
import 'support/fakes.dart';
import 'visits_test.dart' show visitJson;

/// What happens to the route screen when the GPS or the network misbehaves.
void main() {
  late FakeLocation phone;
  late FakeScreen screen;
  late int requests;
  Exception? networkError;

  RouteController controller() => RouteController(
    business: business,
    startMeters: 50,
    location: LocationController(phone),
    screen: screen,
    directions: DirectionsService(
      token: 'pk.test',
      client: MockClient((_) async {
        requests++;
        if (networkError != null) throw networkError!;
        return http.Response(roadJson(), 200);
      }),
    ),
  );

  setUp(() {
    phone = FakeLocation();
    screen = FakeScreen();
    requests = 0;
    networkError = null;
  });

  test('an unexpected network error ends the loading', () async {
    networkError = const HandshakeException('bad certificate');
    final route = controller();
    await route.watch();
    phone.moveTo(north: 1900);
    await pumpEventQueue();
    expect(route.loadingRoute, isFalse);
    expect(route.routeError, isNotNull);

    networkError = null;
    await route.loadRoute();
    expect(route.routeError, isNull);
    expect(route.route, isNotNull);
    route.dispose();
  });

  test('a stopped GPS cannot start a visit with the old position', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 10);
    expect(route.startProblem, isNull);

    phone.stream.addError(Exception('GPS is off'));
    expect(route.locationError, isNotNull);
    expect(route.startProblem, isNotNull);

    // Trying again is not a new position.
    await route.watch();
    expect(route.startProblem, isNotNull);
    phone.moveTo(north: 10);
    expect(route.startProblem, isNull);
    route.dispose();
  });

  test('a weak or mocked position does not ask for a way', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 1900, accuracy: 400);
    phone.moveTo(north: 1900, isMocked: true);
    await pumpEventQueue();
    expect(requests, 0);

    phone.moveTo(north: 1900);
    await pumpEventQueue();
    expect(requests, 1);
    route.dispose();
  });

  test('two starts together leave one GPS reading to close', () async {
    final route = controller();
    await Future.wait([route.watch(), route.watch()]);
    expect(phone.stream.hasListener, isTrue);
    route.dispose();
    expect(phone.stream.hasListener, isFalse);
  });

  test('closing while the phone is answering starts no GPS', () async {
    final route = controller();
    final starting = route.watch();
    route.dispose();
    await starting;
    expect(phone.stream.hasListener, isFalse);
  });

  testWidgets('the GPS stops in the background and starts again', (
    tester,
  ) async {
    final api = ApiClient(
      ApiConfig('https://example.test'),
      client: MockClient((_) async => http.Response('', 500)),
    );
    final route = controller();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: VisitRouteScreen(
          controller: VisitController(
            visit: Visit.fromJson(visitJson(1)),
            visits: VisitService(api, MemoryTokens('t')),
            reports: ReportService(api, MemoryTokens('t')),
            onSessionExpired: () {},
          ),
          route: route,
        ),
      ),
    );
    await tester.pumpAndSettle();
    phone.moveTo(north: 10);
    await tester.pumpAndSettle();
    expect(find.text('ابدأ الزيارة'), findsOneWidget);
    expect(screen.isOn, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(phone.stream.hasListener, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(phone.stream.hasListener, isFalse);
    expect(screen.isOn, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(phone.stream.hasListener, isTrue);
    expect(find.text('ابدأ الزيارة'), findsNothing);

    phone.moveTo(north: 10);
    await tester.pumpAndSettle();
    expect(find.text('ابدأ الزيارة'), findsOneWidget);
  });
}
