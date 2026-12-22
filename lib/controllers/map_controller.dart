import 'package:flutter/foundation.dart';

import '../models/report.dart';
import '../models/visit.dart';
import '../services/api_exception.dart';
import '../services/report_service.dart';
import 'safe_notifier.dart';

/// A place on the map: where the report of a visit was written.
class MapPoint {
  const MapPoint(this.visit, this.report);
  final Visit visit;
  final Report report;
}

/// Businesses have no coordinates in the database yet, so the map shows the
/// location saved with each report (one request per report).
class MapPointsController extends SafeNotifier {
  MapPointsController(this.reports, {required this.onSessionExpired});
  final ReportService reports;
  final VoidCallback onSessionExpired;

  List<MapPoint> points = const [];
  bool loading = false;
  String? error;

  Future<void> load(List<Visit> visitsWithReports) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final found = await Future.wait(
        visitsWithReports.map(
          (v) async => MapPoint(v, await reports.report(v.id)),
        ),
      );
      points = found;
    } on ApiException catch (e) {
      if (e.isUnauthorized) onSessionExpired();
      error = e.message;
    } catch (e, stack) {
      debugPrint('Loading map points failed: $e\n$stack');
      error = 'تعذر تحميل مواقع المحاضر.';
    }
    loading = false;
    notifyListeners();
  }
}
