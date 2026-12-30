import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'navigation.dart';
import 'theme.dart';
import 'widgets/filtered_visit_list.dart';
import 'widgets/status_badge.dart';

/// "المحاضر": the visits that have a report, filtered by the visit status.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.session, this.initialStatus});
  final Session session;

  /// A value of [VisitStatus] to filter by at first.
  final String? initialStatus;

  /// A report exists only after the visit was started.
  static const statuses = [
    VisitStatus.started,
    VisitStatus.reviewRequested,
    VisitStatus.notCorrect,
    VisitStatus.submitted,
    VisitStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المحاضر', style: AppTypography.headline)),
    body: FilteredVisitList(
      controller: session.visits,
      source: () => session.visits.withReports,
      filters: [
        VisitFilter('الكل', (_) => true),
        for (final status in statuses)
          VisitFilter(visitStage(status).label, (v) => v.status == status),
      ],
      // Index 0 is "الكل", and an unknown status (-1) lands there too.
      initialFilter: initialStatus == null
          ? 0
          : statuses.indexOf(initialStatus!) + 1,
      showReport: true,
      emptyTitle: 'لا توجد محاضر في هذا التصنيف',
      onOpen: (visit) => openReport(context, session, visit),
    ),
  );
}
