import 'package:latlong2/latlong.dart';

/// The way by car to a business, from the Mapbox Directions API.
class VisitRoute {
  const VisitRoute({
    required this.points,
    required this.meters,
    required this.duration,
  });

  final List<LatLng> points;

  /// Length of the road. It is longer than the straight distance.
  final double meters;
  final Duration duration;

  /// Reads one item of `routes` in the Mapbox answer.
  factory VisitRoute.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'];
    final coordinates = geometry is Map ? geometry['coordinates'] : null;
    final meters = json['distance'];
    final seconds = json['duration'];
    if (coordinates is! List || meters is! num || seconds is! num) {
      throw const FormatException('بيانات الطريق الواردة غير صالحة.');
    }
    return VisitRoute(
      points: [for (final pair in coordinates) _point(pair)],
      meters: meters.toDouble(),
      duration: Duration(seconds: seconds.round()),
    );
  }

  /// Mapbox writes a point as [longitude, latitude].
  static LatLng _point(dynamic pair) {
    if (pair is! List ||
        pair.length < 2 ||
        pair[0] is! num ||
        pair[1] is! num) {
      throw const FormatException('بيانات الطريق الواردة غير صالحة.');
    }
    return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
  }
}
