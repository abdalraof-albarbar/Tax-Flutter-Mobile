import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'navigation.dart';
import 'widgets/filtered_visit_list.dart';

/// "المهام": every visit assigned to the inspector.
class VisitsScreen extends StatelessWidget {
  const VisitsScreen({
    super.key,
    required this.session,
    this.initialFilter = 0,
  });
  final Session session;

  /// Index in [filters] to start with.
  final int initialFilter;

  static const newVisits = 1;
  static const completed = 4;

  static final filters = [
    VisitFilter('الكل', (_) => true),
    VisitFilter(
      'جديدة',
      (v) => v.status == VisitStatus.scheduled && !v.hasReport,
    ),
    VisitFilter(
      'قيد التنفيذ',
      (v) => v.status == VisitStatus.scheduled && v.hasReport,
    ),
    VisitFilter(
      'بانتظار المراجعة',
      (v) => v.reportStatus == ReportStatus.pendingReview,
    ),
    VisitFilter('مكتملة', (v) => v.isCompleted),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المهام'), shape: const Border()),
    body: FilteredVisitList(
      controller: session.visits,
      source: () => session.visits.visits,
      filters: filters,
      initialFilter: initialFilter,
      emptyTitle: 'لا توجد مهام في هذا التصنيف',
      onOpen: (visit) => openVisit(context, session, visit),
    ),
  );
}
