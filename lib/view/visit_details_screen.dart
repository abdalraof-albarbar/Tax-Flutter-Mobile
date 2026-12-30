import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import '../models/visit.dart';
import 'format.dart';
import 'report_screen.dart';
import 'questions_screen.dart';
import 'theme.dart';
import 'visit_route_screen.dart';
import 'widgets/app_button.dart';
import 'widgets/common.dart';
import 'widgets/home_cards.dart';
import 'widgets/info_list.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';
import 'widgets/visit_hero.dart';

/// Details of one visit (task) and the next step the inspector can take.
class VisitDetailsScreen extends StatefulWidget {
  const VisitDetailsScreen({
    super.key,
    required this.session,
    required this.controller,
    this.ownsController = false,
  });
  final Session session;
  final VisitController controller;
  final bool ownsController;

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  VisitController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.load();
  }

  @override
  void dispose() {
    if (widget.ownsController) c.dispose();
    super.dispose();
  }

  /// Shows the way to the business. The visit is started from that screen.
  Future<void> _goToBusiness() async {
    final started = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VisitRouteScreen(
          controller: c,
          route: widget.session.routeController(c.visit),
        ),
      ),
    );
    if (started == true && mounted) await _createReport();
  }

  Future<void> _createReport() async {
    if (await c.createReport() && mounted) _openReport();
  }

  void _openReport() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReportScreen(session: widget.session, controller: c),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('تفاصيل المهمة')),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: pagePadding(context, top: AppSpacing.xs),
          children: [
            VisitHero(visit: c.visit),
            QuestionsLink(widget.session, c.visit),
            if (c.error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                text: c.error!,
                color: AppColors.danger,
                icon: Icons.error_outline_rounded,
                actionLabel: 'إعادة المحاولة',
                onAction: c.load,
              ),
            ],
            FadeSwitcher(
              switchKey: c.report?.id ?? (c.loading ? 'loading' : 'none'),
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: c.loading && c.report == null && c.visit.hasReport
                    ? const SkeletonList(count: 1)
                    : _reportBlock(),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const SectionTitle('بيانات المحل'),
            _business(),
            const SizedBox(height: AppSpacing.md),
            const SectionTitle('بيانات الزيارة'),
            _details(),
          ],
        ),
      ),
      bottomNavigationBar: _actions(),
    ),
  );

  Widget _business() {
    final business = c.visit.business;
    return InfoList([
      InfoRow(
        'الرقم الضريبي',
        c.visit.taxNumber,
        icon: Icons.receipt_long_outlined,
        ltr: true,
      ),
      if (business != null && business.status.isNotEmpty)
        InfoRow('حالة المحل', business.status, icon: Icons.storefront_outlined),
      InfoRow(
        'الموقع على الخريطة',
        business?.location == null ? 'غير مسجل' : 'مسجل',
        icon: Icons.place_outlined,
      ),
    ]);
  }

  Widget _details() {
    final v = c.visit;
    return InfoList([
      InfoRow('رقم الزيارة', '${v.id}', icon: Icons.tag_rounded, ltr: true),
      InfoRow(
        'تاريخ الزيارة',
        formatDate(v.date),
        icon: Icons.event_outlined,
        ltr: true,
      ),
      InfoRow(
        'حالة الزيارة',
        visitStage(v.status).label,
        icon: Icons.flag_outlined,
      ),
    ]);
  }

  /// The report when there is one, or what to do before a new visit.
  Widget _reportBlock() {
    final report = c.report;
    if (report != null) {
      return LinkRow(
        icon: Icons.description_outlined,
        title: 'محضر رقم ${report.id}',
        subtitle: formatDateTime(report.time),
        onTap: _openReport,
      );
    }
    if (c.visit.status != VisitStatus.assigned) {
      return const SizedBox(width: double.infinity);
    }
    return const InfoBanner(
      title: 'قبل بدء الزيارة',
      text:
          'اذهب إلى المحل على الخريطة. يظهر زر البدء عندما تقترب منه، '
          'ويُسجَّل موقعك ووقت البدء.',
      icon: Icons.directions_rounded,
    );
  }

  /// The one next step of the visit, or nothing when there is no step.
  Widget? _actions() {
    final visit = c.visit;
    final waiting = c.busy || c.loading;
    if (visit.hasReport) {
      return _action(
        label: visit.isStarted ? 'متابعة المحضر' : 'عرض المحضر',
        icon: visit.isStarted
            ? Icons.edit_document
            : Icons.description_outlined,
        onPressed: _openReport,
      );
    }
    if (visit.isStarted) {
      return _action(
        label: 'إنشاء المحضر',
        icon: Icons.note_add_outlined,
        onPressed: waiting ? null : _createReport,
      );
    }
    if (visit.status == VisitStatus.assigned) {
      return _action(
        label: 'الذهاب إلى المحل',
        icon: Icons.directions_rounded,
        onPressed: waiting ? null : _goToBusiness,
      );
    }
    return null;
  }

  Widget _action({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) => BottomActionBar(
    child: AppButton(
      label: label,
      icon: icon,
      loading: c.busy,
      onPressed: onPressed,
    ),
  );
}
