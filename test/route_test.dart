import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/controllers/route_controller.dart';
import 'package:tax_inspector_mobile/controllers/visit_controller.dart';
import 'package:tax_inspector_mobile/models/geo.dart';
import 'package:tax_inspector_mobile/models/visit.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/directions_service.dart';
import 'package:tax_inspector_mobile/services/location_service.dart';
import 'package:tax_inspector_mobile/services/report_service.dart';
import 'package:tax_inspector_mobile/services/screen_service.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/visit_route_screen.dart';
import 'package:tax_inspector_mobile/view/widgets/app_map.dart';
import 'package:tax_inspector_mobile/view/widgets/route_panel.dart';

import 'support/fakes.dart';
import 'visits_test.dart' show visitJson;

const business = LatLng(32.8872, 13.1913);

/// A phone whose positions are written by the test.
class FakeLocation extends LocationService {
  FakeLocation({this.state = LocationReadiness.ready});
  LocationReadiness state;
  final stream = StreamController<GpsFix>.broadcast(sync: true);

  @override
  Future<LocationReadiness> readiness({bool askPermission = false}) async =>
      state;

  @override
  Stream<GpsFix> positions() => stream.stream;

  /// Puts the inspector [north] meters north and [east] meters east of the
  /// business.
  void moveTo({
    double north = 0,
    double east = 0,
    double accuracy = 8,
    bool isMocked = false,
    double? heading,
  }) => stream.add(
    GpsFix(
      latitude: business.latitude + north / 111320,
      longitude: business.longitude + east / 93480,
      accuracy: accuracy,
      time: DateTime.now(),
      isMocked: isMocked,
      heading: heading,
    ),
  );
}

/// Remembers whether the app asked to keep the screen on.
class FakeScreen extends ScreenService {
  bool isOn = false;

  @override
  Future<void> keepOn(bool isOn) async => this.isOn = isOn;
}

Map<String, dynamic> stepJson(
  String type,
  double meters,
  String text, [
  String? modifier,
]) => {
  'distance': meters,
  'maneuver': {'type': type, 'instruction': text, 'modifier': ?modifier},
};

/// A straight road from 2 km north of the business down to it. It has one
/// turn after 1100 meters.
String roadJson() => jsonEncode({
  'code': 'Ok',
  'routes': [
    {
      'distance': 2100.5,
      'duration': 421.0,
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [business.longitude, business.latitude + 2000 / 111320],
          [business.longitude, business.latitude],
        ],
      },
      'legs': [
        {
          'steps': [
            stepJson('depart', 1100, 'اتجه جنوبا'),
            stepJson('turn', 1000.5, 'انعطف يسارا', 'left'),
            stepJson('arrive', 0, 'لقد وصلت'),
          ],
        },
      ],
    },
  ],
});

void main() {
  late FakeLocation phone;
  late List<Uri> requests;
  late http.Response answer;

  RouteController controller({LatLng? place = business}) => RouteController(
    business: place,
    startMeters: 50,
    location: LocationController(phone),
    screen: FakeScreen(),
    directions: DirectionsService(
      token: 'pk.test',
      client: MockClient((request) async {
        requests.add(request.url);
        return answer;
      }),
    ),
  );

  setUp(() {
    phone = FakeLocation();
    requests = [];
    answer = http.Response(roadJson(), 200);
  });

  test('the way is asked from Mapbox with the longitude first', () async {
    final service = DirectionsService(
      token: 'pk.test',
      client: MockClient((request) async {
        requests.add(request.url);
        return answer;
      }),
    );
    final route = await service.route(const LatLng(32.9, 13.2), business);
    expect(
      requests.single.path,
      '/directions/v5/mapbox/driving/13.2,32.9;13.1913,32.8872',
    );
    expect(requests.single.queryParameters['geometries'], 'geojson');
    expect(requests.single.queryParameters['steps'], 'true');
    expect(requests.single.queryParameters['language'], 'ar');
    expect(route.points.last, business);
    expect(route.meters, 2100.5);
    expect(route.duration, const Duration(seconds: 421));
  });

  test('distance to a line is measured to its nearest part', () {
    LatLng at(double north, double east) => LatLng(
      business.latitude + north / 111320,
      business.longitude + east / 93480,
    );
    final road = [at(2000, 0), at(0, 0)];
    expect(placeOnPath(at(1000, 80), road).away, closeTo(80, 1));
    expect(placeOnPath(at(-30, 0), road).away, closeTo(30, 1));
    expect(placeOnPath(at(1000, 0), road).away, closeTo(0, 1));
    expect(placeOnPath(at(1500, 0), road).along, closeTo(500, 1));
  });

  test('the visit can start only within 50 meters', () async {
    final route = controller();
    await route.watch();
    expect(route.startProblem, isNotNull);

    phone.moveTo(north: 60);
    expect(route.isNear, isFalse);
    expect(route.startProblem, contains('50'));

    phone.moveTo(north: 45);
    expect(route.isNear, isTrue);
    expect(route.startProblem, isNull);
    route.dispose();
  });

  test('a mocked or weak position cannot start a near visit', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 10, isMocked: true);
    expect(route.startProblem, contains('وهمي'));
    phone.moveTo(north: 10, accuracy: 90);
    expect(route.startProblem, contains('دقة'));
    route.dispose();
  });

  test('a new way is asked only after leaving the road', () async {
    final route = controller();
    await route.watch();
    phone.moveTo(north: 1900);
    await pumpEventQueue();
    expect(route.route!.meters, 2100.5);

    // Along the road, and a small GPS jump beside it.
    phone.moveTo(north: 1500);
    phone.moveTo(north: 1000, east: 40);
    await pumpEventQueue();
    expect(requests, hasLength(1));

    phone.moveTo(north: 1000, east: 200);
    await pumpEventQueue();
    expect(requests, hasLength(2));
    route.dispose();
  });

  test('a failed way is not asked again until the inspector retries', () async {
    answer = http.Response('{"message":"Not Authorized"}', 401);
    final route = controller();
    await route.watch();
    phone.moveTo(north: 1900);
    await pumpEventQueue();
    phone.moveTo(north: 1500, east: 300);
    await pumpEventQueue();
    expect(route.routeError, contains('401'));
    expect(requests, hasLength(1));

    answer = http.Response(roadJson(), 200);
    await route.loadRoute();
    expect(route.routeError, isNull);
    expect(route.route, isNotNull);
    route.dispose();
  });

  test('no permission shows the reason and reads no position', () async {
    phone.state = LocationReadiness.denied;
    final route = controller();
    await route.watch();
    expect(route.locationError, contains('إذن'));
    expect(phone.stream.hasListener, isFalse);
    route.dispose();
  });

  test('closing the screen stops the GPS', () async {
    final route = controller();
    await route.watch();
    expect(phone.stream.hasListener, isTrue);
    route.dispose();
    expect(phone.stream.hasListener, isFalse);
  });

  test('without a business place there is no way and no distance', () async {
    final route = controller(place: null);
    await route.watch();
    phone.moveTo(north: 3000);
    await pumpEventQueue();
    expect(requests, isEmpty);
    expect(route.metersLeft, isNull);
    expect(route.startProblem, isNull);
    route.dispose();
  });

  testWidgets('the start button appears near the business only', (
    tester,
  ) async {
    final route = controller();
    var started = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: const SizedBox(),
            bottomNavigationBar: ListenableBuilder(
              listenable: route,
              builder: (context, _) => RoutePanel(
                route: route,
                starting: false,
                startError: null,
                onStart: () => started++,
              ),
            ),
          ),
        ),
      ),
    );
    await route.watch();
    phone.moveTo(north: 1900);
    await tester.pumpAndSettle();
    expect(find.text('ابدأ الزيارة'), findsNothing);
    expect(find.text('باقي 7 د'), findsOneWidget);
    expect(find.textContaining('2.0 كم  ·  الوصول'), findsOneWidget);

    phone.moveTo(north: 20);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الزيارة'));
    expect(started, 1);
    route.dispose();
  });

  testWidgets('the whole way is shown on request', (tester) async {
    // A road that leaves the box between the inspector and the business.
    answer = http.Response(
      roadJson().replaceFirst(
        '"coordinates":[',
        '"coordinates":[[${business.longitude - 0.05},${business.latitude}],',
      ),
      200,
    );
    final api = ApiClient(
      ApiConfig('https://example.test'),
      client: MockClient((_) async => http.Response('', 500)),
    );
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
          route: controller(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    phone.moveTo(north: 1900);
    await tester.pumpAndSettle();
    expect(tester.widget<AppMap>(find.byType(AppMap)).follow, isNotNull);

    await tester.tap(find.text('كل الطريق'));
    await tester.pumpAndSettle();
    final map = tester.widget<AppMap>(find.byType(AppMap));
    expect(map.follow, isNull);
    expect(map.lines, hasLength(1));
    expect(map.fit, containsAll(map.lines.single.points));
  });

  testWidgets('starting from the map sends the current place', (tester) async {
    final sent = <http.Request>[];
    final api = ApiClient(
      ApiConfig('https://example.test'),
      client: MockClient((request) async {
        sent.add(request);
        return utf8Response(jsonEncode(visitJson(1, status: 'started')), 200);
      }),
    );
    final visit = VisitController(
      visit: Visit.fromJson(visitJson(1)),
      visits: VisitService(api, MemoryTokens('t')),
      reports: ReportService(api, MemoryTokens('t')),
      onSessionExpired: () {},
    );
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) =>
                      VisitRouteScreen(controller: visit, route: controller()),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    phone.moveTo(north: 30);
    await tester.pumpAndSettle();

    // Leaving while the dialog is open: nothing is sent.
    await tester.tap(find.text('ابدأ الزيارة'));
    await tester.pumpAndSettle();
    phone.moveTo(north: 300);
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);

    phone.moveTo(north: 30);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الزيارة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(sent.first.url.path, '/api/flutter/visits/1/start');
    final body = jsonDecode(sent.first.body) as Map;
    expect(body['latitude'], closeTo(business.latitude + 30 / 111320, 1e-9));
    expect(body['longitude'], business.longitude);
    expect(result, isTrue);
    expect(visit.visit.isStarted, isTrue);
    expect(phone.stream.hasListener, isFalse);
  });
}
