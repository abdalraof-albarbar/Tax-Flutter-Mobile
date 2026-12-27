import 'dart:math';

import 'package:latlong2/latlong.dart';

/// The straight distance between two points, in meters.
double metersBetween(LatLng a, LatLng b) =>
    const Distance(roundResult: false).distance(a, b);

/// The place on a line that is nearest to a point.
class PathPlace {
  const PathPlace({required this.along, required this.away});

  /// Meters from the start of the line to this place.
  final double along;

  /// Meters between the point and the line.
  final double away;
}

/// Finds where [point] is on the line [path].
/// The earth is treated as flat, which is exact enough inside a city.
///
/// A road can come back beside itself after a U-turn. Between two near parts
/// the one closer to [lastAlong] wins, so the place does not jump forward.
PathPlace placeOnPath(LatLng point, List<LatLng> path, {double lastAlong = 0}) {
  const metersPerDegree = 111320.0;
  final longitudeScale = cos(point.latitude * pi / 180);

  // Every corner of the path in meters, with [point] at (0, 0).
  final corners = [
    for (final corner in path)
      Point(
        (corner.longitude - point.longitude) * metersPerDegree * longitudeScale,
        (corner.latitude - point.latitude) * metersPerDegree,
      ),
  ];

  // A jump of 100 m along the road counts like 5 m beside it.
  const jumpCost = 0.05;
  var best = const PathPlace(along: 0, away: double.infinity);
  var bestCost = double.infinity;
  var segmentStart = 0.0;
  for (var i = 0; i < corners.length - 1; i++) {
    final onSegment = _placeOnSegment(corners[i], corners[i + 1]);
    final place = PathPlace(
      along: segmentStart + onSegment.along,
      away: onSegment.away,
    );
    final cost = place.away + (place.along - lastAlong).abs() * jumpCost;
    if (cost < bestCost) {
      best = place;
      bestCost = cost;
    }
    segmentStart += (corners[i + 1] - corners[i]).magnitude;
  }
  return best;
}

/// The place nearest to (0, 0) on the segment between [start] and [end].
PathPlace _placeOnSegment(Point<double> start, Point<double> end) {
  final along = end - start;
  final lengthSquared = along.x * along.x + along.y * along.y;
  if (lengthSquared == 0) return PathPlace(along: 0, away: start.magnitude);

  // 0 is the start of the segment and 1 is its end.
  final exact = -(start.x * along.x + start.y * along.y) / lengthSquared;
  final position = exact.clamp(0.0, 1.0);
  final nearest = start + along * position;
  return PathPlace(along: along.magnitude * position, away: nearest.magnitude);
}
