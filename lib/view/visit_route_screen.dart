import 'package:material_ui/material_ui.dart';

import '../controllers/route_controller.dart';
import '../controllers/visit_controller.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/navigation_map.dart';
import 'widgets/route_panel.dart';
import 'widgets/state_views.dart';
import 'widgets/turn_banner.dart';

/// Leads the inspector to the business, like a delivery app: the map follows
/// the car, the next turn is on top, and the start button appears on arrival.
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
      body: _map(),
      bottomNavigationBar: RoutePanel(
        route: r,
        starting: c.busy,
        startError: c.error,
        onStart: _start,
      ),
    ),
  );

  Widget _map() {
    if (r.business == null && r.fix == null) {
      return const Center(
        child: MessageView(
          icon: Icons.location_searching,
          title: 'جارٍ تحديد موقعك...',
        ),
      );
    }
    return Stack(
      children: [
        Positioned.fill(child: NavigationMap(route: r)),
        PositionedDirectional(
          top: AppSpacing.sm,
          start: AppSpacing.sm,
          end: AppSpacing.sm,
          child: TurnBanner(route: r),
        ),
      ],
    );
  }
}
