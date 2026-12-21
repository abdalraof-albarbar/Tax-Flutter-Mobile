import 'package:flutter/foundation.dart';

import '../models/report.dart';
import '../models/visit.dart';
import '../services/api_exception.dart';
import '../services/location_service.dart';
import '../services/report_service.dart';
import '../services/visit_service.dart';
import 'safe_notifier.dart';

/// A file the inspector picked that is not saved on the server yet.
class PendingUpload {
  PendingUpload({
    required this.path,
    required this.name,
    required this.isPhoto,
  });
  final String path;
  final String name;
  final bool isPhoto;
  bool failed = false;
  String? error;
}

/// One visit and its report: the inspection workflow.
class VisitController extends SafeNotifier {
  VisitController({
    required this.visit,
    required this.visits,
    required this.reports,
    required this.onSessionExpired,
  });

  Visit visit;
  final VisitService visits;
  final ReportService reports;
  final VoidCallback onSessionExpired;

  Report? report;
  bool loading = false;
  bool busy = false;
  String? error;
  final List<PendingUpload> uploads = [];

  /// Evidence can change while the report waits for review and the visit is
  /// still open. After that the report is read-only in the app.
  bool get canEdit =>
      report != null &&
      report!.status == ReportStatus.pendingReview &&
      !visit.isCompleted;

  bool get isUploading => uploads.any((u) => !u.failed);

  /// The same limits as the server (InspectorReportController): photos are
  /// jpg/png, documents pdf/jpg/png, up to 5 MB. Returns null when fine.
  static String? fileProblem(String name, int bytes, {required bool isPhoto}) {
    final ext = name.split('.').last.toLowerCase();
    final allowed = isPhoto
        ? const ['jpg', 'jpeg', 'png']
        : const ['pdf', 'jpg', 'jpeg', 'png'];
    if (!allowed.contains(ext)) {
      return 'نوع الملف "$name" غير مسموح. المسموح: ${allowed.join('، ')}.';
    }
    if (bytes > 5 * 1024 * 1024) {
      return 'حجم الملف "$name" أكبر من 5 ميجابايت.';
    }
    return null;
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    await _run(() async {
      visit = await visits.visit(visit.id);
      report = visit.hasReport ? await reports.report(visit.id) : null;
    });
    loading = false;
    notifyListeners();
  }

  /// Creates the report with the inspector's location. Returns true on success.
  Future<bool> startInspection(GpsFix fix) async {
    if (busy) return false;
    return _busy(() async {
      final now = DateTime.now();
      report = await reports.create(
        visitId: visit.id,
        latitude: fix.latitude,
        longitude: fix.longitude,
        time: now,
        // A unique code for the report's QR (the column must be unique).
        qrCode: 'TAX-V${visit.id}-${now.millisecondsSinceEpoch}',
      );
      visit = await visits.visit(visit.id);
      report = await reports.report(visit.id);
    });
  }

  /// Marks the visit مكتملة: the inspector has finished the report.
  Future<bool> completeVisit() => _busy(() async {
    visit = await visits.setStatus(visit.id, VisitStatus.completed);
  });

  Future<List<ViolationType>> violationTypes() => reports.violationTypes();

  Future<bool> saveViolations(List<int> ids) => _busy(() async {
    await reports.setViolations(visit.id, ids);
    report = await reports.report(visit.id);
  });

  /// Uploads files one by one. Failed files stay in [uploads] for a retry.
  Future<void> addFiles(List<PendingUpload> files) async {
    uploads.addAll(files);
    notifyListeners();
    for (final file in files) {
      await _upload(file);
    }
    await _refreshReport();
  }

  Future<void> retry(PendingUpload file) async {
    file.failed = false;
    file.error = null;
    notifyListeners();
    await _upload(file);
    await _refreshReport();
  }

  void discard(PendingUpload file) {
    uploads.remove(file);
    notifyListeners();
  }

  Future<Uint8List> fileBytes(ReportFile file) =>
      reports.fileBytes(visit.id, file);

  Future<void> _upload(PendingUpload file) async {
    try {
      if (file.isPhoto) {
        await reports.uploadPhoto(visit.id, file.path);
      } else {
        await reports.uploadDocument(visit.id, file.path);
      }
      uploads.remove(file);
    } on ApiException catch (e) {
      if (e.isUnauthorized) onSessionExpired();
      file
        ..failed = true
        ..error = e.message;
    } catch (e, stack) {
      debugPrint('Upload failed: $e\n$stack');
      file
        ..failed = true
        ..error = 'فشل رفع الملف. أعد المحاولة.';
    }
    notifyListeners();
  }

  Future<void> _refreshReport() async {
    await _run(() async => report = await reports.report(visit.id));
    notifyListeners();
  }

  Future<bool> _busy(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    final ok = await _run(action);
    busy = false;
    notifyListeners();
    return ok;
  }

  /// Runs a server call and turns any failure into an Arabic [error].
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) onSessionExpired();
      error = e.message;
    } catch (e, stack) {
      debugPrint('Visit action failed: $e\n$stack');
      error = 'حدث خطأ غير متوقع. أعد المحاولة.';
    }
    return false;
  }
}
