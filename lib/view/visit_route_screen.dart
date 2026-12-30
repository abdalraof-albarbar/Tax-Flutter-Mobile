import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/route_controller.dart';
import '../controllers/visit_controller.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/route_panel.dart';
import 'widgets/state_views.dart';

/// The way to the business on the map. The start button appears near it.
/// Returns true to the previous screen when the visit was started.
class VisitRouteScreen extends StatefulWidget {
  const VisitRouteScreen({
    super.key,
    required this.controller,
    required this.route,
  });
  final VisitController controller;

  /// Owned by this screen: closing the screen stops the GPS.
  final RouteController route;

  @override
  State<VisitRouteScreen> createState() => _VisitRouteScreenState();
}

class _VisitRouteScreenState extends State<VisitRouteScreen> {
  VisitController get c => widget.controller;
  RouteController get r => widget.route;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // No GPS while the app is in the background.
    _lifecycle = AppLifecycleListener(onPause: r.stop, onResume: r.resume);
    // After the first frame: the location check notifies other screens, which
    // must not happen while widgets are building.
    WidgetsBinding.instance.addPostFrameCallback((_) => r.watch());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    r.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final confirmed = await confirmAction(
      context,
      title: 'بدء الزيارة',
      message: 'ستبدأ زيارة "${c.visit.title}" ويُسجَّل موقعك الحالي.',
      confirmLabel: 'ابدأ',
      icon: Icons.play_arrow_rounded,
    );
    if (!confirmed || !mounted) return;
    // The inspector may have moved while the dialog was open.
    final problem = r.startProblem;
    if (problem != null) {
      showMessage(context, problem, kind: MessageKind.error);
      return;
    }
    if (await c.startVisit(r.fix!) && mounted) {
      showMessage(context, 'بدأت الزيارة.', kind: MessageKind.success);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([r, c]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text(c.visit.title)),
      // The map continues behind the round corners of the panel only.
      extendBody: true,
      body: Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: math.max(
              0,
              MediaQuery.paddingOf(context).bottom - AppRadius.xl,
            ),
          ),
          child: _map(),
        ),
      ),
      bottomNavigationBar: RoutePanel(
        route: r,
        starting: c.busy,
        startError: c.error,
        onStart: _start,
      ),
    ),
  );

  Widget _map() {
    final me = r.fix?.point;
    final business = r.business;
    final center = business ?? me;
    if (center == null) {
      return const Center(
        child: MessageView(
          icon: Icons.location_searching,
          title: 'جارٍ تحديد موقعك...',
        ),
      );
    }
    return AppMap(
      center: center,
      creditInset: AppRadius.xl,
      fit: [
        if (business != null && r.routeStart != null) ...[
          r.routeStart!,
          business,
          ...?r.route?.points,
        ],
      ],
      lines: [if (r.route != null) _line(r.route!.points)],
      circles: [
        if (business != null)
          meterCircle(business, RouteController.startMeters, AppColors.success),
      ],
      markers: [
        if (business != null)
          mapPin(business, color: AppColors.primary, icon: Icons.storefront),
        if (me != null)
          mapPin(me, color: AppColors.secondary, icon: Icons.person),
      ],
    );
  }

  Polyline _line(List<LatLng> points) => Polyline(
    points: points,
    strokeWidth: 6,
    color: AppColors.primary,
    borderStrokeWidth: 2,
    borderColor: Colors.white,
  );
}
