import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/controllers/route_controller.dart';
import 'package:tax_inspector_mobile/controllers/visit_controller.dart';
import 'package:tax_inspector_mobile/models/visit.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/directions_service.dart';
import 'package:tax_inspector_mobile/services/location_service.dart';
import 'package:tax_inspector_mobile/services/report_service.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/visit_route_screen.dart';

import 'route_test.dart' show FakeLocation, FakeScreen;
import 'support/fakes.dart';
import 'visits_test.dart' show visitJson;

void main() {
  testWidgets('screens', (tester) async {
    debugDisableShadows = false;
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1688);
    addTearDown(tester.view.reset);
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    await tester.runAsync(() async {
      for (final f in fonts) {
        final loader = FontLoader(f['family'] as String);
        for (final a in f['fonts'] as List) {
          loader.addFont(rootBundle.load(a['asset'] as String));
        }
        await loader.load();
      }
    });
    final boundary = GlobalKey();
    final phone = FakeLocation();
    final api = ApiClient(ApiConfig('https://example.test'),
        client: MockClient((_) async => http.Response('', 500)));
    final json = visitJson(1);
    (json['business'] as Map)['name'] = 'مخبز النخلة';
    final road = File('test/road.json').readAsStringSync();
    await tester.pumpWidget(RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: VisitRouteScreen(
            controller: VisitController(
              visit: Visit.fromJson(json),
              visits: VisitService(api, MemoryTokens('t')),
              reports: ReportService(api, MemoryTokens('t')),
              onSessionExpired: () {},
            ),
            route: RouteController(
              business: const LatLng(32.8878, 13.1936),
              startMeters: 50,
              location: LocationController(phone),
              screen: FakeScreen(),
              directions: DirectionsService(token: 'demo',
                client: MockClient((_) async => http.Response.bytes(utf8.encode(road), 200))),
            ),
          ),
        ),
      ),
    ));
    void go(double lat, double lng, double heading) => phone.stream.add(
      GpsFix(latitude: lat, longitude: lng, accuracy: 6,
        time: DateTime.now(), isMocked: false, heading: heading));
    Future<void> shot(String name) async {
      for (var round = 0; round < 6; round++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }
      final box = boundary.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('shots/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    final mid = jsonDecode(File('test/mid.json').readAsStringSync()) as List;
    await tester.pump();
    go(32.8755, 13.1800, 0);
    await tester.pump(const Duration(milliseconds: 100));
    go(mid[0] as double, mid[1] as double, mid[2] as double);
    await shot('1-follow');
    await tester.tap(find.text('كل الطريق'));
    await shot('2-whole');
    await tester.tap(find.text('متابعة موقعي'));
    go(32.8878 - 0.00025, 13.1936 - 0.0001, 20);
    await shot('3-arrived');
    debugDisableShadows = true;
  });
}
