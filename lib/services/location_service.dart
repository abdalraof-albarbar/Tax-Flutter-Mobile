import 'package:geolocator/geolocator.dart';

enum LocationReadiness { ready, serviceOff, denied, deniedForever }

/// A GPS reading taken on the device.
class GpsFix {
  const GpsFix({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.time,
    required this.isMocked,
  });
  final double latitude;
  final double longitude;

  /// Meters: the real position is inside this circle.
  final double accuracy;
  final DateTime time;

  /// Android reports a fake-GPS app. It cannot detect every kind of spoofing.
  final bool isMocked;
}

/// Device GPS only. The app reads the location when the inspector starts an
/// inspection; it does not track the inspector in the background.
class LocationService {
  /// Readings less accurate than this are not accepted for a report.
  static const maxAccuracyMeters = 50.0;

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
    return GpsFix(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      time: position.timestamp.toLocal(),
      isMocked: position.isMocked,
    );
  }

  /// Opens the phone settings page that fixes [readiness].
  Future<void> openSettings(LocationReadiness readiness) async {
    if (readiness == LocationReadiness.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
