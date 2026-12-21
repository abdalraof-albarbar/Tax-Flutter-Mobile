import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'report_screen.dart';
import 'visit_details_screen.dart';

/// Opens the details of a visit, then refreshes the lists when the
/// inspector comes back (the visit may have changed).
Future<void> openVisit(
  BuildContext context,
  Session session,
  Visit visit,
) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VisitDetailsScreen(
        session: session,
        controller: session.visitController(visit),
        ownsController: true,
      ),
    ),
  );
  session.visits.load();
}

/// Opens the report of a visit directly (from the reports tab or the map).
Future<void> openReport(
  BuildContext context,
  Session session,
  Visit visit,
) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReportScreen(
        session: session,
        controller: session.visitController(visit),
        ownsController: true,
      ),
    ),
  );
  session.visits.load();
}
