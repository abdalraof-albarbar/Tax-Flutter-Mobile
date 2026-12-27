import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../controllers/route_controller.dart';
import '../theme.dart';
import 'app_map.dart';

enum _MapView {
  /// The map moves and turns with the inspector.
  follow,

  /// The whole way, with the north up.
  whole,

  /// The inspector moved the map by hand, so it stays there.
  free,
}

/// The map of the way: the road, the business and the moving inspector.
class NavigationMap extends StatefulWidget {
  const NavigationMap({super.key, required this.route});
  final RouteController route;

  @override
  State<NavigationMap> createState() => _NavigationMapState();
}

class _NavigationMapState extends State<NavigationMap> {
  var _view = _MapView.follow;

  RouteController get r => widget.route;

  void _show(_MapView view) {
    if (_view != view) setState(() => _view = view);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: _map()),
      PositionedDirectional(
        bottom: AppSpacing.xxl,
        end: AppSpacing.sm,
        child: _viewButton(),
      ),
    ],
  );

  Widget _map() {
    final me = r.fix?.point;
    // The screen shows this map only when one of the two places is known.
    final center = me ?? r.business!;

    // Made once here, not on every frame of the movement below.
    final lines = [if (r.route != null) _line(r.route!.points)];
    final circles = [
      if (r.business != null && r.startMeters != null)
        meterCircle(r.business!, r.startMeters!, AppColors.success),
    ];

    // GPS gives one place in a second. The inspector glides between them.
    return TweenAnimationBuilder(
      // A new map for the first position: it opens there without a long glide.
      key: ValueKey(me == null),
      tween: _SpotTween((point: center, heading: r.heading ?? 0)),
      duration: AppMotion.of(context, const Duration(milliseconds: 800)),
      builder: (context, spot, _) => AppMap(
        center: center,
        zoom: 17,
        follow: _view == _MapView.follow && me != null ? spot : null,
        fit: _view == _MapView.whole ? _wholeWay() : const [],
        onDrag: () => _show(_MapView.free),
        lines: lines,
        circles: circles,
        markers: [
          if (r.business != null)
            mapPin(
              r.business!,
              color: AppColors.primary,
              icon: Icons.storefront,
            ),
          if (me != null) _inspector(spot),
        ],
      ),
    );
  }

  List<LatLng> _wholeWay() => [
    if (r.fix != null) r.routeStart ?? r.fix!.point,
    if (r.business != null) r.business!,
    ...?r.route?.points,
  ];

  /// An arrow in the direction of movement, or a pin before the first move.
  Marker _inspector(MapSpot spot) {
    if (r.heading == null) {
      return mapPin(spot.point, color: AppColors.secondary, icon: Icons.person);
    }
    return Marker(
      point: spot.point,
      width: 48,
      height: 48,
      // The arrow turns with the map, so it always points along the road.
      rotate: false,
      child: Transform.rotate(
        angle: spot.heading * pi / 180,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: AppShadows.floating,
          ),
          child: Icon(Icons.navigation, size: 34, color: AppColors.info),
        ),
      ),
    );
  }

  Polyline _line(List<LatLng> points) => Polyline(
    points: points,
    strokeWidth: 8,
    color: AppColors.info,
    borderStrokeWidth: 2,
    borderColor: Colors.white,
  );

  Widget _viewButton() {
    final isFollowing = _view == _MapView.follow;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
      ),
      onPressed: () => _show(isFollowing ? _MapView.whole : _MapView.follow),
      icon: Icon(isFollowing ? Icons.route_outlined : Icons.navigation),
      label: Text(isFollowing ? 'كل الطريق' : 'متابعة موقعي'),
    );
  }
}

/// Glides from one place to the next and turns the short way round.
class _SpotTween extends Tween<MapSpot> {
  _SpotTween(MapSpot end) : super(end: end);

  @override
  MapSpot lerp(double t) {
    final from = begin!;
    final to = end!;
    // From 350 to 10 degrees is 20 to the right, not 340 to the left.
    final turn = (to.heading - from.heading + 180) % 360 - 180;
    return (
      point: LatLng(
        from.point.latitude + (to.point.latitude - from.point.latitude) * t,
        from.point.longitude + (to.point.longitude - from.point.longitude) * t,
      ),
      heading: from.heading + turn * t,
    );
  }
}
