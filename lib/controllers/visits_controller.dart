import 'package:flutter/foundation.dart';

import '../models/visit.dart';
import '../services/api_exception.dart';
import '../services/visit_service.dart';
import 'safe_notifier.dart';

/// All visits of the signed-in inspector, shared by the home, tasks and
/// reports tabs. Every number on the home screen is counted from this list.
class VisitsController extends SafeNotifier {
  VisitsController(this.service, {required this.onSessionExpired});
  final VisitService service;
  final VoidCallback onSessionExpired;

  List<Visit> visits = const [];
  bool loading = false;
  bool loaded = false;
  String? error;

  /// Scheduled visits that have no report yet: new work.
  int get newCount => visits
      .where((v) => v.status == VisitStatus.scheduled && !v.hasReport)
      .length;

  int get underReviewCount =>
      visits.where((v) => v.reportStatus == ReportStatus.pendingReview).length;

  int get completedCount => visits.where((v) => v.isCompleted).length;

  List<Visit> get withReports => visits.where((v) => v.hasReport).toList();

  /// The visit to work on next: one whose report is already open, otherwise
  /// the earliest new visit. Null when nothing is left to do.
  Visit? get nextVisit {
    final open = visits.where((v) => v.status == VisitStatus.scheduled);
    final started = open.where((v) => v.hasReport);
    if (started.isNotEmpty) return started.first;
    final fresh = open.toList()..sort((a, b) => a.date.compareTo(b.date));
    return fresh.isEmpty ? null : fresh.first;
  }

  /// Report status values that exist in the data (the supervisor may set any).
  List<String> get reportStatuses => {
    for (final v in visits)
      if (v.reportStatus != null) v.reportStatus!,
  }.toList();

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      visits = await service.allVisits();
      loaded = true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) onSessionExpired();
      error = e.message;
    } catch (e, stack) {
      debugPrint('Loading visits failed: $e\n$stack');
      error = 'تعذر تحميل الزيارات. أعد المحاولة.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
