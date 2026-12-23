import 'dart:math';

import 'package:latlong2/latlong.dart';

/// The straight distance between two points, in meters.
double metersBetween(LatLng a, LatLng b) =>
    const Distance(roundResult: false).distance(a, b);

/// How far [point] is from the nearest part of the line [path], in meters.
/// The earth is treated as flat, which is exact enough inside a city.
double metersToPath(LatLng point, List<LatLng> path) {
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

  var nearest = double.infinity;
  for (var i = 0; i < corners.length - 1; i++) {
    nearest = min(nearest, _metersToSegment(corners[i], corners[i + 1]));
  }
  return nearest;
}

/// The distance from (0, 0) to the segment between [start] and [end].
double _metersToSegment(Point<double> start, Point<double> end) {
  final along = end - start;
  final lengthSquared = along.x * along.x + along.y * along.y;
  if (lengthSquared == 0) return start.magnitude;

  // 0 is the start of the segment and 1 is its end.
  final position = -(start.x * along.x + start.y * along.y) / lengthSquared;
  final nearest = start + along * position.clamp(0.0, 1.0);
  return nearest.magnitude;
}
