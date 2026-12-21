import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'state_views.dart';

/// Public Mapbox token (pk.*), given at build time:
///   --dart-define=MAPBOX_ACCESS_TOKEN=pk...
/// It is never written in the code: the repository is public.
const mapboxToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');

/// A round pin on the map.
Marker mapPin(
  LatLng point, {
  required Color color,
  IconData icon = Icons.location_on,
  VoidCallback? onTap,
}) => Marker(
  point: point,
  width: 40,
  height: 40,
  child: GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6)],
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

/// Mapbox streets map with markers and circles.
class AppMap extends StatefulWidget {
  const AppMap({
    super.key,
    required this.center,
    this.zoom = 16,
    this.markers = const [],
    this.circles = const [],
  });
  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final List<CircleMarker> circles;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  bool _tilesFailed = false;

  @override
  Widget build(BuildContext context) {
    if (mapboxToken.isEmpty) {
      return const ColoredBox(
        color: AppColors.background,
        child: Center(
          child: MessageView(
            icon: Icons.map_outlined,
            title: 'الخريطة غير مهيأة',
            text: 'شغّل التطبيق مع MAPBOX_ACCESS_TOKEN (راجع README).',
            color: AppColors.warning,
          ),
        ),
      );
    }
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: widget.center,
            initialZoom: widget.zoom,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/512/{z}/{x}/{y}@2x?access_token={accessToken}',
              additionalOptions: const {'accessToken': mapboxToken},
              tileDimension: 512,
              zoomOffset: -1,
              userAgentPackageName: 'com.tax.inspector.tax_inspector_mobile',
              errorTileCallback: (tile, error, stack) {
                if (!_tilesFailed && mounted) {
                  setState(() => _tilesFailed = true);
                }
              },
            ),
            CircleLayer(circles: widget.circles),
            MarkerLayer(markers: widget.markers),
            // Mapbox requires this credit on every map.
            SimpleAttributionLayer.singleLink(text: '© Mapbox © OpenStreetMap'),
          ],
        ),
        if (_tilesFailed)
          const Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: InfoBanner(
              text: 'تعذر تحميل بعض أجزاء الخريطة. تحقق من الاتصال بالإنترنت.',
              color: AppColors.danger,
              icon: Icons.wifi_off,
            ),
          ),
      ],
    );
  }
}
