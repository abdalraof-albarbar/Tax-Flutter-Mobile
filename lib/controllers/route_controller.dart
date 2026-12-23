import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/geo.dart';
import '../models/visit_route.dart';
import '../services/api_exception.dart';
import '../services/directions_service.dart';
import '../services/location_service.dart';
import 'location_controller.dart';
import 'safe_notifier.dart';

/// Follows the inspector to the business: the position, the way and whether
/// the visit can be started here.
class RouteController extends SafeNotifier {
  RouteController({
    required this.business,
    required this.location,
    required this.directions,
  });

  /// The inspector must be this close to the business to start the visit.
  static const startMeters = 50.0;

  /// A new way is requested only after leaving the line by this much.
  static const offRouteMeters = 60.0;

  /// Null when the server has no place for this business.
  final LatLng? business;
  final LocationController location;
  final DirectionsService directions;

  GpsFix? fix;
  String? locationError;

  /// Where the inspector was when the way was asked.
  LatLng? routeStart;
  VisitRoute? route;
  bool loadingRoute = false;
  String? routeError;

  StreamSubscription<GpsFix>? _positions;

  /// Changes on every start and stop, so an older [watch] knows it is over.
  int _watchNumber = 0;

  /// The straight distance to the business, not the length of the road.
  double? get metersLeft {
    if (fix == null || business == null) return null;
    return metersBetween(fix!.point, business!);
  }

  bool get isNear => metersLeft != null && metersLeft! <= startMeters;

  /// Why the visit cannot be started now, or null when it can.
  String? get startProblem {
    if (fix == null) return 'لم يُحدد موقعك بعد.';
    if (fix!.problem != null) return fix!.problem;
    if (business != null && !isNear) {
      return 'اقترب من المحل حتى ${startMeters.round()} م لبدء الزيارة.';
    }
    return null;
  }

  /// Starts reading the position, or starts again after a problem.
  Future<void> watch({bool askPermission = true}) async {
    stop();
    final myNumber = _watchNumber;
    locationError = null;
    notifyListeners();

    await location.check(askPermission: askPermission);
    // Stopped, or started again, while the phone was answering.
    if (myNumber != _watchNumber) return;
    if (!location.isReady) {
      locationError = location.error ?? location.readinessText;
      notifyListeners();
      return;
    }
    _positions = location.service.positions().listen(
      _onFix,
      onError: _onLocationError,
    );
  }

  /// Stops the GPS. The last position is dropped, because the inspector can
  /// move while nothing is read.
  void stop() {
    _watchNumber++;
    _positions?.cancel();
    _positions = null;
    fix = null;
  }

  /// The app is on the screen again, maybe after the phone settings.
  Future<void> resume() async {
    final isWatching = _positions != null;
    if (isWatching && locationError == null) return;
    await watch(askPermission: false);
  }

  Future<void> loadRoute() async {
    // A weak or fake position would draw a wrong way.
    if (fix == null || fix!.problem != null) return;
    final from = fix!.point;
    final to = business;
    if (to == null || loadingRoute) return;
    loadingRoute = true;
    routeError = null;
    routeStart = from;
    notifyListeners();
    try {
      route = await directions.route(from, to);
    } on ApiException catch (error) {
      routeError = error.message;
    } catch (error) {
      // Only the type: the text of a network error can hold the token.
      debugPrint('Loading the way failed: ${error.runtimeType}');
      routeError = 'تعذر تحميل الطريق. تأكد من الاتصال.';
    }
    loadingRoute = false;
    notifyListeners();
  }

  void _onFix(GpsFix newFix) {
    fix = newFix;
    locationError = null;
    notifyListeners();
    if (_needsRoute(newFix.point)) loadRoute();
  }

  void _onLocationError(Object error) {
    debugPrint('Reading positions failed: $error');
    // The old position must not start a visit.
    fix = null;
    locationError = 'توقفت قراءة الموقع. تأكد من تفعيل GPS.';
    notifyListeners();
  }

  /// Mapbox counts every request, so a new way is loaded only when the
  /// inspector really left the old one. After an error the inspector retries.
  bool _needsRoute(LatLng me) {
    if (business == null || isNear || routeError != null) return false;
    if (routeStart == null) return true;
    if (route == null) return false;
    final hasMoved = metersBetween(me, routeStart!) > offRouteMeters;
    return hasMoved && metersToPath(me, route!.points) > offRouteMeters;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
