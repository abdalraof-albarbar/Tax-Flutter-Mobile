import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import 'format.dart';
import 'report_screen.dart';
import 'start_inspection_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/info_list.dart';
import 'widgets/layout.dart';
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

  Future<void> _startInspection() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => StartInspectionScreen(
          controller: c,
          location: widget.session.location,
        ),
      ),
    );
    if (created == true && mounted) _openReport();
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
      InfoRow('حالة الزيارة', v.status, icon: Icons.flag_outlined),
      if (business != null && business.status.isNotEmpty)
        InfoRow('حالة المحل', business.status, icon: Icons.storefront_outlined),
    ]);
  }

  Widget _reportBlock() {
    final report = c.report;
    if (report == null) {
      if (c.visit.isCompleted) return const SizedBox.shrink();
      return const InfoBanner(
        title: 'قبل بدء المعاينة',
        text:
            'يُسجَّل موقعك الحالي (GPS) ووقت البدء مع المحضر. '
            'تأكد أنك في موقع المحل.',
        icon: Icons.my_location_rounded,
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
              StatusBadge(report.status),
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

  Widget? _actions() {
    final hasReport = c.visit.hasReport;
    if (c.visit.isCompleted && !hasReport) return null;
    if (!hasReport) {
      return BottomActionBar(
        child: FilledButton.icon(
          onPressed: c.busy || c.loading ? null : _startInspection,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('بدء المعاينة'),
        ),
      );
    }
    return BottomActionBar(
      child: FilledButton.icon(
        onPressed: _openReport,
        icon: Icon(
          c.visit.isCompleted
              ? Icons.description_outlined
              : Icons.edit_document,
        ),
        label: Text(c.visit.isCompleted ? 'عرض المحضر' : 'متابعة المحضر'),
      ),
    );
  }
}
