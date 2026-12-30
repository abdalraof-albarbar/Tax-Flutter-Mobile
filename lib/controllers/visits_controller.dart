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

  /// Visits the inspector has not started yet.
  int get newCount =>
      visits.where((v) => v.status == VisitStatus.assigned).length;

  int get underReviewCount =>
      visits.where((v) => v.status == VisitStatus.reviewRequested).length;

  /// Reports the supervisor sent back.
  int get needsCorrectionCount =>
      withReports.where((v) => v.status == VisitStatus.notCorrect).length;

  int get completedCount => visits.where((v) => v.isCompleted).length;

  List<Visit> get withReports => visits.where((v) => v.hasReport).toList();

  /// The visit to work on next: a started one, otherwise the earliest new
  /// visit. Null when nothing is left to do.
  Visit? get nextVisit {
    for (final visit in visits) {
      if (visit.isStarted) return visit;
    }
    final fresh = visits.where((v) => v.status == VisitStatus.assigned).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return fresh.isEmpty ? null : fresh.first;
  }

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
