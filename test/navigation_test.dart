import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/controllers/route_controller.dart';
import 'package:tax_inspector_mobile/models/geo.dart';
import 'package:tax_inspector_mobile/models/visit.dart';
import 'package:tax_inspector_mobile/services/api_exception.dart';
import 'package:tax_inspector_mobile/services/directions_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/widgets/app_map.dart';
import 'package:tax_inspector_mobile/view/widgets/navigation_map.dart';
import 'package:tax_inspector_mobile/view/widgets/turn_banner.dart';

import 'route_test.dart' show FakeLocation, FakeScreen, business, roadJson;
import 'support/fakes.dart';
import 'visits_test.dart' show visitJson;

/// Following the inspector on the way, as delivery apps do.
void main() {
  late FakeLocation phone;

  RouteController controller({double? startMeters = 50}) => RouteController(
    business: business,
    startMeters: startMeters,
    location: LocationController(phone),
    screen: FakeScreen(),
    directions: DirectionsService(
      token: 'pk.test',
      client: MockClient((_) async => utf8Response(roadJson(), 200)),
    ),
  );

  Widget page(RouteController route, Widget Function() build) => MaterialApp(
    theme: buildAppTheme(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: ListenableBuilder(listenable: route, builder: (_, _) => build()),
      ),
    ),
  );

  setUp(() => phone = FakeLocation());

  test('the next turn and the road left change while moving', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 2000);
    await pumpEventQueue();
    expect(route.nextStep!.text, 'انعطف يسارا');
    expect(route.route!.metersLeft(route.metersDone), closeTo(2100, 5));

    phone.moveTo(north: 1000);
    expect(route.metersDone, closeTo(1000, 5));
    expect(route.nextStep!.start - route.metersDone, closeTo(100, 5));
    expect(route.route!.timeLeft(route.metersDone).inSeconds, closeTo(220, 3));

    phone.moveTo(north: 800);
    expect(route.nextStep!.type, 'arrive');
    route.dispose();
  });

  test('a road that comes back beside itself does not jump forward', () {
    LatLng at(double north, double east) => LatLng(
      business.latitude + north / 111320,
      business.longitude + east / 93480,
    );
    // 1 km up, a U-turn, and 1 km down on the other side, 15 m away.
    final road = [at(0, 0), at(1000, 0), at(1000, 15), at(0, 15)];
    // GPS puts the inspector a little closer to the other side.
    final going = placeOnPath(at(300, 9), road, lastAlong: 280);
    expect(going.along, closeTo(300, 5));
    final returning = placeOnPath(at(300, 6), road, lastAlong: 1690);
    expect(returning.along, closeTo(1715, 5));
  });

  test('the heading stays while standing', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 1900, heading: 180);
    phone.moveTo(north: 1890);
    expect(route.heading, 180);
    await pumpEventQueue();
    route.dispose();
  });

  test('the start distance comes from the server', () {
    final near = Visit.fromJson({...visitJson(1), 'start_radius_meters': 80});
    expect(near.startMeters, 80);
    expect(Visit.fromJson(visitJson(1)).startMeters, isNull);
    expect(
      () => Visit.fromJson({...visitJson(1), 'start_radius_meters': '80'}),
      throwsFormatException,
    );
  });

  test('another distance from the server changes the start place', () async {
    final route = controller(startMeters: 100);
    await route.watch();
    phone.moveTo(north: 90);
    expect(route.startProblem, isNull);
    phone.moveTo(north: 110);
    expect(route.startProblem, contains('100'));
    await pumpEventQueue();
    route.dispose();
  });

  test('without a distance from the server only the server checks', () async {
    final route = controller(startMeters: null);
    await route.watch();
    phone.moveTo(north: 900);
    expect(route.canCheckDistance, isFalse);
    expect(route.startProblem, isNull);
    await pumpEventQueue();
    route.dispose();
  });

  test('the server refusing a far start is explained in Arabic', () {
    const answer = ApiException(
      'You must be within 50 meters of the business to start the visit',
      statusCode: 422,
    );
    expect(answer.inArabic().message, contains('بعيد عن المحل'));
  });

  testWidgets('the banner shows the turn, and a left arrow stays left', (
    tester,
  ) async {
    final route = controller();
    await tester.pumpWidget(page(route, () => TurnBanner(route: route)));
    await route.watch();
    phone.moveTo(north: 2000);
    await tester.pumpAndSettle();
    phone.moveTo(north: 1100);
    await tester.pumpAndSettle();
    expect(find.text('انعطف يسارا'), findsOneWidget);
    expect(find.text('بعد 200 م'), findsOneWidget);
    final arrow = tester.widget<Icon>(find.byIcon(Icons.turn_left));
    expect(arrow.textDirection, TextDirection.ltr);

    // On arrival the panel below takes over.
    phone.moveTo(north: 20);
    await tester.pumpAndSettle();
    expect(find.byType(Icon), findsNothing);
    route.dispose();
  });

  testWidgets('the map follows until a finger moves it', (tester) async {
    final route = controller();
    await tester.pumpWidget(page(route, () => NavigationMap(route: route)));
    AppMap map() => tester.widget<AppMap>(find.byType(AppMap));
    await route.watch();
    phone.moveTo(north: 2000, heading: 350);
    await tester.pumpAndSettle();
    expect(map().follow!.heading, 350);

    // The short way from 350 to 10 passes the north, not the south.
    phone.moveTo(north: 1900, heading: 10);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(cos(map().follow!.heading * pi / 180), greaterThan(0.98));
    await tester.pumpAndSettle();
    expect(map().follow!.point, route.fix!.point);

    map().onDrag!();
    await tester.pumpAndSettle();
    expect(map().follow, isNull);
    expect(map().fit, isEmpty);
    await tester.tap(find.text('متابعة موقعي'));
    await tester.pumpAndSettle();
    expect(map().follow!.point, route.fix!.point);
    route.dispose();
  });

  testWidgets('the camera moves to the place and turns with it', (
    tester,
  ) async {
    Widget map(MapSpot? follow, {List<LatLng> fit = const []}) => MaterialApp(
      home: AppMap(
        center: business,
        zoom: 17,
        token: 'pk.test',
        follow: follow,
        fit: fit,
      ),
    );
    const place = LatLng(32.9, 13.2);
    await tester.pumpWidget(map(null));
    await tester.pump();
    await tester.pumpWidget(map((point: place, heading: 90)));
    await tester.pump();
    await tester.pump();
    MapCamera camera() =>
        MapCamera.of(tester.element(find.byType(MarkerLayer)));
    expect(camera().center.latitude, closeTo(place.latitude, 1e-6));
    expect(camera().rotation % 360, 270);

    await tester.pumpWidget(map(null, fit: const [place, business]));
    await tester.pump();
    await tester.pump();
    expect(camera().rotation, 0);
    expect(camera().visibleBounds.contains(place), isTrue);
    expect(camera().visibleBounds.contains(business), isTrue);
  });
}
