import 'package:flutter/foundation.dart';

import '../services/location_service.dart';
import 'safe_notifier.dart';

/// GPS state for the home card, the profile, the map and the visit route.
class LocationController extends SafeNotifier {
  LocationController(this.service);
  final LocationService service;

  LocationReadiness? readiness;
  GpsFix? fix;
  bool checking = false;
  bool locating = false;
  String? error;

  bool get isReady => readiness == LocationReadiness.ready;

  String get readinessText => switch (readiness) {
    null => 'جارٍ فحص الموقع...',
    LocationReadiness.ready => 'الموقع مفعّل وجاهز',
    LocationReadiness.serviceOff => 'خدمة الموقع (GPS) متوقفة في الهاتف',
    LocationReadiness.denied => 'لم يُمنح التطبيق إذن الوصول إلى الموقع',
    LocationReadiness.deniedForever =>
      'إذن الموقع مرفوض. فعّله من إعدادات التطبيق',
  };

  Future<void> check({bool askPermission = false}) async {
    checking = true;
    notifyListeners();
    try {
      readiness = await service.readiness(askPermission: askPermission);
    } catch (e, stack) {
      debugPrint('Location check failed: $e\n$stack');
      error = 'تعذر فحص حالة الموقع في الهاتف.';
    }
    checking = false;
    notifyListeners();
  }

  /// Asks for permission when needed, then reads a fresh position.
  Future<void> locate() async {
    if (locating) return;
    locating = true;
    error = null;
    notifyListeners();
    try {
      readiness = await service.readiness(askPermission: true);
      if (isReady) {
        fix = await service.currentFix();
      } else {
        error = readinessText;
      }
    } catch (e, stack) {
      debugPrint('Reading location failed: $e\n$stack');
      error = 'تعذر تحديد الموقع. تأكد من تفعيل GPS ثم أعد المحاولة.';
    }
    locating = false;
    notifyListeners();
  }

  Future<void> openSettings() async {
    final current = readiness;
    if (current == null || current == LocationReadiness.ready) return;
    if (current == LocationReadiness.denied) return check(askPermission: true);
    await service.openSettings(current);
  }
}
