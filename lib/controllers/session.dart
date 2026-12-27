import '../models/user.dart';
import '../models/visit.dart';
import '../services/directions_service.dart';
import '../services/location_service.dart';
import '../services/report_service.dart';
import '../services/screen_service.dart';
import '../services/visit_service.dart';
import 'auth_controller.dart';
import 'location_controller.dart';
import 'route_controller.dart';
import 'visit_controller.dart';
import 'visits_controller.dart';

/// Everything the signed-in screens share. Created after login and
/// disposed at logout.
class Session {
  Session._(this.auth, this.user, this.visitService, this.reportService)
    : visits = VisitsController(
        visitService,
        onSessionExpired: auth.expireSession,
      ),
      location = LocationController(LocationService());

  factory Session.create(AuthController auth) {
    final service = auth.auth!;
    return Session._(
      auth,
      auth.user!,
      VisitService(service.api, service.tokens),
      ReportService(service.api, service.tokens),
    );
  }

  final AuthController auth;
  final User user;
  final VisitService visitService;
  final ReportService reportService;
  final VisitsController visits;
  final LocationController location;

  /// One for all route screens, so they share its connection.
  final directions = DirectionsService();

  VisitController visitController(Visit visit) => VisitController(
    visit: visit,
    visits: visitService,
    reports: reportService,
    onSessionExpired: auth.expireSession,
  );

  RouteController routeController(Visit visit) => RouteController(
    business: visit.business?.location,
    startMeters: visit.startMeters,
    location: location,
    directions: directions,
    screen: ScreenService(),
  );

  void dispose() {
    visits.dispose();
    location.dispose();
    directions.close();
  }
}
