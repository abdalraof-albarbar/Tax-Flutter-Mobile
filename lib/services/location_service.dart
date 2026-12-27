import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationReadiness { ready, serviceOff, denied, deniedForever }

/// A GPS reading taken on the device.
class GpsFix {
  const GpsFix({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.time,
    required this.isMocked,
    this.heading,
  });
  final double latitude;
  final double longitude;

  /// Meters: the real position is inside this circle.
  final double accuracy;
  final DateTime time;

  /// Android reports a fake-GPS app. It cannot detect every kind of spoofing.
  final bool isMocked;

  /// The direction of movement in degrees from the north, clockwise.
  /// Null while standing: the phone does not know it then.
  final double? heading;

  /// Slower than this (meters per second) the heading is only noise.
  static const minHeadingSpeed = 1.5;

  /// Readings less accurate than this cannot start a visit.
  static const maxAccuracyMeters = 50.0;

  /// Readings older than this cannot start a visit.
  static const maxAge = Duration(minutes: 2);

  LatLng get point => LatLng(latitude, longitude);

  /// Why this reading cannot start a visit, or null when it can.
  String? get problem {
    if (isMocked) {
      return 'تم اكتشاف تطبيق موقع وهمي. أوقفه ثم حدّث الموقع.';
    }
    if (accuracy > maxAccuracyMeters) {
      return 'دقة الموقع ضعيفة (${accuracy.round()} م). '
          'انتقل لمكان مفتوح ثم حدّث الموقع.';
    }
    if (DateTime.now().difference(time) > maxAge) {
      return 'قراءة الموقع قديمة. حدّث الموقع.';
    }
    return null;
  }
}

/// Device GPS only. The app reads the location on the map and on the way to a
/// business; it does not track the inspector in the background.
class LocationService {
  Future<LocationReadiness> readiness({bool askPermission = false}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationReadiness.serviceOff;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && askPermission) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationReadiness.ready,
      LocationPermission.deniedForever => LocationReadiness.deniedForever,
      _ => LocationReadiness.denied,
    };
  }

  Future<GpsFix> currentFix() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 30),
      ),
    );
    return _fix(position);
  }

  /// New readings while someone listens. Cancel the subscription to stop GPS.
  Stream<GpsFix> positions() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
  ).map(_fix);

  GpsFix _fix(Position position) => GpsFix(
    latitude: position.latitude,
    longitude: position.longitude,
    accuracy: position.accuracy,
    time: position.timestamp.toLocal(),
    isMocked: position.isMocked,
    heading: position.speed >= GpsFix.minHeadingSpeed ? position.heading : null,
  );

  /// Opens the phone settings page that fixes [readiness].
  Future<void> openSettings(LocationReadiness readiness) async {
    if (readiness == LocationReadiness.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
