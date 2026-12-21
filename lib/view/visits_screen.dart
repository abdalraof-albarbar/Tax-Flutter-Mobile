import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'navigation.dart';
import 'widgets/filtered_visit_list.dart';

/// "المهام": every visit assigned to the inspector.
class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key, required this.session});
  final Session session;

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
    appBar: AppBar(title: const Text('المهام')),
    body: FilteredVisitList(
      controller: session.visits,
      source: () => session.visits.visits,
      filters: filters,
      emptyTitle: 'لا توجد مهام في هذا التصنيف',
      onOpen: (visit) => openVisit(context, session, visit),
    ),
  );
}
