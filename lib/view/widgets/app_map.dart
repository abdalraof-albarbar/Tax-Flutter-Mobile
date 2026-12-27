import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/mapbox_config.dart';
import '../theme.dart';
import 'state_views.dart';

/// A round pin on the map.
Marker mapPin(
  LatLng point, {
  required Color color,
  IconData icon = Icons.location_on,
  VoidCallback? onTap,
}) => Marker(
  point: point,
  // 48 to tap, 40 to see.
  width: 48,
  height: 48,
  child: GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: AppShadows.floating,
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    ),
  ),
);

/// A circle measured in meters (GPS accuracy).
CircleMarker meterCircle(LatLng point, double meters, Color color) =>
    CircleMarker(
      point: point,
      radius: meters,
      useRadiusInMeter: true,
      color: color.withValues(alpha: 0.12),
      borderColor: color.withValues(alpha: 0.6),
      borderStrokeWidth: 1.5,
    );

/// A small rounded map of one place, with its coordinates in a corner.
class PointMap extends StatelessWidget {
  const PointMap({super.key, required this.point, this.height = 200});
  final LatLng point;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.card,
    child: SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: AppMap(
              center: point,
              markers: [mapPin(point, color: AppColors.primary)],
            ),
          ),
          // On top: the map credit must stay visible at the bottom.
          PositionedDirectional(
            start: AppSpacing.sm,
            top: AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: AppShadows.floating,
              ),
              child: Text(
                '${point.latitude.toStringAsFixed(6)}, '
                '${point.longitude.toStringAsFixed(6)}',
                textDirection: TextDirection.ltr,
                style: AppTypography.labelSmall,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A place on the map and the direction that is up on the screen.
typedef MapSpot = ({LatLng point, double heading});

/// Mapbox streets map with markers, circles and lines.
class AppMap extends StatefulWidget {
  const AppMap({
    super.key,
    required this.center,
    this.zoom = 16,
    this.markers = const [],
    this.circles = const [],
    this.lines = const [],
    this.fit = const [],
    this.follow,
    this.onDrag,
    this.token = mapboxToken,
  });
  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final List<CircleMarker> circles;
  final List<Polyline> lines;

  /// Points the map must show. The map moves when they change.
  final List<LatLng> fit;

  /// The map stays on this place and turns with it. It wins over [fit].
  final MapSpot? follow;

  /// Called when a finger moves the map.
  final VoidCallback? onDrag;
  final String token;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  final _map = MapController();
  bool _tilesFailed = false;

  @override
  void didUpdateWidget(AppMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sameFit = listEquals(oldWidget.fit, widget.fit);
    if (sameFit && oldWidget.follow == widget.follow) return;
    // The map cannot move while widgets are building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _moveCamera();
    });
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _moveCamera() {
    // Without a token there is no map to move.
    if (widget.token == 'x') return;
    final spot = widget.follow;
    if (spot != null) {
      _map.moveAndRotate(spot.point, widget.zoom, -spot.heading);
      return;
    }
    if (widget.fit.isEmpty) return;
    _map.rotate(0);
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: widget.fit,
        // Room for the turn banner on top and the button at the bottom.
        padding: const EdgeInsets.fromLTRB(32, 112, 32, 88),
        maxZoom: 17,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.token == 'x') {
      return const ColoredBox(
        color: AppColors.surfaceMuted,
        child: Center(
          child: SingleChildScrollView(
            child: MessageView(
              icon: Icons.map_outlined,
              title: 'الخريطة غير متاحة',
              text: 'لم تُفعّل خدمة الخرائط في هذه النسخة. أبلغ الإدارة.',
              color: AppColors.warning,
              compact: true,
            ),
          ),
        ),
      );
    }
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: widget.center,
            initialZoom: widget.zoom,
            onMapReady: _moveCamera,
            onPositionChanged: (camera, hasGesture) {
              if (hasGesture) widget.onDrag?.call();
            },
          ),
          children: [
            TileLayer(
              tileProvider: _FileTiles(),
              userAgentPackageName: 'com.tax.inspector.tax_inspector_mobile',
              errorTileCallback: (tile, error, stack) {
                if (!_tilesFailed && mounted) {
                  setState(() => _tilesFailed = true);
                }
              },
            ),
            CircleLayer(circles: widget.circles),
            if (widget.lines.isNotEmpty) PolylineLayer(polylines: widget.lines),
            // Pins stay upright when the map turns.
            MarkerLayer(markers: widget.markers, rotate: true),
            // Mapbox requires this credit on every map.
            SimpleAttributionLayer.singleLink(text: '© OpenStreetMap'),
          ],
        ),
        if (_tilesFailed)
          const PositionedDirectional(
            top: AppSpacing.xs,
            start: AppSpacing.xs,
            end: AppSpacing.xs,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.card,
              ),
              child: InfoBanner(
                text: 'تعذر تحميل بعض أجزاء الخريطة. تحقق من الاتصال.',
                color: AppColors.danger,
                icon: Icons.wifi_off_rounded,
              ),
            ),
          ),
      ],
    );
  }
}

class _FileTiles extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates c, TileLayer options) {
    final file = File('test/tiles/${c.z}_${c.x}_${c.y}.png');
    return file.existsSync()
        ? MemoryImage(file.readAsBytesSync())
        : MemoryImage(TileProvider.transparentImage);
  }
}
