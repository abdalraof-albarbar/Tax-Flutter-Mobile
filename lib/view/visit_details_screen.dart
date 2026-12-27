import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import '../models/visit.dart';
import 'format.dart';
import 'report_screen.dart';
import 'theme.dart';
import 'visit_route_screen.dart';
import 'widgets/common.dart';
import 'widgets/info_list.dart';
import 'widgets/layout.dart';
import 'widgets/report_actions.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';
import 'widgets/visit_hero.dart';
import 'widgets/workflow_steps.dart';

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
          padding: pagePadding(context),
          children: [
            VisitHero(visit: c.visit),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              child: WorkflowSteps(visit: c.visit),
            ),
            if (RejectionBanner.isNeeded(c.visit)) ...[
              const SizedBox(height: AppSpacing.sm),
              RejectionBanner(visit: c.visit),
            ],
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
            const SizedBox(height: AppSpacing.lg),
            const SectionTitle('بيانات الزيارة'),
            _details(),
            const SizedBox(height: AppSpacing.lg),
            FadeSwitcher(
              switchKey: c.report?.id ?? (c.loading ? 'loading' : 'none'),
              child: c.loading && c.report == null && c.visit.hasReport
                  ? const SkeletonList(count: 1)
                  : _reportBlock(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _actions(),
    ),
  );

  /// The visit number, tax number and risk are already in the card on top.
  Widget _details() {
    final v = c.visit;
    final business = v.business;
    return InfoList([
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
      if (business != null && business.status.isNotEmpty)
        InfoRow('حالة المحل', business.status, icon: Icons.storefront_outlined),
    ]);
  }

  Widget _reportBlock() {
    final report = c.report;
    if (report == null) {
      if (c.visit.status != VisitStatus.assigned) {
        return const SizedBox.shrink();
      }
      return const InfoBanner(
        title: 'قبل بدء الزيارة',
        text:
            'اذهب إلى المحل على الخريطة. يظهر زر البدء عندما تقترب منه، '
            'ويُسجَّل موقعك ووقت البدء.',
        icon: Icons.directions_rounded,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('المحضر'),
        AppCard(
          onTap: _openReport,
          child: Row(
            children: [
              const IconTile(icon: Icons.description_outlined),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'محضر رقم ${report.id}',
                      style: AppTypography.titleSmall,
                    ),
                    Text(
                      formatDateTime(report.time),
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              StatusBadge(c.visit.status),
              const Icon(
                Icons.chevron_right_rounded, // Mirrored in RTL: "forward".
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ],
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
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: c.busy ? const ButtonSpinner() : Icon(icon),
      label: Text(label),
    ),
  );
}
