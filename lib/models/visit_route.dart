import 'package:latlong2/latlong.dart';

/// The way by car to a business, from the Mapbox Directions API.
class VisitRoute {
  const VisitRoute({
    required this.points,
    required this.meters,
    required this.duration,
    required this.steps,
  });

  final List<LatLng> points;

  /// Length of the road. It is longer than the straight distance.
  final double meters;
  final Duration duration;

  /// Every turn on the way, in order. The last one is the arrival.
  final List<RouteStep> steps;

  /// The road that is left after [metersDone] of it.
  double metersLeft(double metersDone) =>
      (meters - metersDone).clamp(0, meters).toDouble();

  /// The time that is left, as if the speed is the same on the whole way.
  Duration timeLeft(double metersDone) {
    if (meters == 0) return Duration.zero;
    return duration * (metersLeft(metersDone) / meters);
  }

  /// The first turn that is still ahead, or null after the last one.
  RouteStep? nextStep(double metersDone) {
    for (final step in steps) {
      if (step.start > metersDone) return step;
    }
    return null;
  }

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
      steps: _steps(json['legs']),
    );
  }

  /// There is one leg, because there are no stops on the way.
  static List<RouteStep> _steps(dynamic legs) {
    final leg = legs is List && legs.isNotEmpty ? legs.first : null;
    final items = leg is Map ? leg['steps'] : null;
    if (items is! List) {
      throw const FormatException('تعليمات الطريق الواردة غير صالحة.');
    }
    final steps = <RouteStep>[];
    var start = 0.0;
    for (final item in items) {
      final maneuver = item is Map ? item['maneuver'] : null;
      final length = item is Map ? item['distance'] : null;
      if (maneuver is! Map ||
          maneuver['instruction'] is! String ||
          maneuver['type'] is! String ||
          length is! num) {
        throw const FormatException('تعليمات الطريق الواردة غير صالحة.');
      }
      steps.add(
        RouteStep(
          text: maneuver['instruction'] as String,
          type: maneuver['type'] as String,
          direction: maneuver['modifier'] as String?,
          start: start,
        ),
      );
      // The length is the road from this turn to the next one.
      start += length;
    }
    return steps;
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

/// One turn on the way.
class RouteStep {
  const RouteStep({
    required this.text,
    required this.type,
    required this.direction,
    required this.start,
  });

  /// What to do, in Arabic, as Mapbox wrote it.
  final String text;

  /// The Mapbox name of the turn, such as "turn", "roundabout" or "arrive".
  final String type;

  /// Such as "left" or "slight right". Mapbox leaves it out on some turns.
  final String? direction;

  /// Meters from the start of the way to this turn.
  final double start;
}
