import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import 'navigation.dart';
import 'widgets/filtered_visit_list.dart';

/// "المحاضر": the visits that have a report. The status chips come from the
/// data, because the supervisor may give a report any status.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({
    super.key,
    required this.session,
    this.initialStatus,
    this.standalone = false,
  });
  final Session session;
  final String? initialStatus;

  /// Opened from the home grid (with a back button) instead of as a tab.
  final bool standalone;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(standalone ? initialStatus ?? 'المحاضر' : 'المحاضر'),
      shape: const Border(),
    ),
    body: ListenableBuilder(
      listenable: session.visits,
      builder: (context, _) {
        final statuses = session.visits.reportStatuses;
        if (initialStatus != null && !statuses.contains(initialStatus)) {
          statuses.add(initialStatus!);
        }
        final filters = [
          VisitFilter('الكل', (_) => true),
          for (final s in statuses) VisitFilter(s, (v) => v.reportStatus == s),
        ];
        final start = initialStatus == null
            ? 0
            : filters.indexWhere((f) => f.label == initialStatus);
        return FilteredVisitList(
          // A new key when the chips change, so the selection stays valid.
          key: ValueKey(statuses.join('|')),
          controller: session.visits,
          source: () => session.visits.withReports,
          filters: filters,
          initialFilter: start < 0 ? 0 : start,
          showReport: true,
          emptyTitle: 'لا توجد محاضر في هذا التصنيف',
          onOpen: (visit) => openReport(context, session, visit),
        );
      },
    ),
  );
}
