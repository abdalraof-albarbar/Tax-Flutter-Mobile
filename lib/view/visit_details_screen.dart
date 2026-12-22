import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import 'format.dart';
import 'report_screen.dart';
import 'start_inspection_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';
import 'widgets/visit_card.dart';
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
          padding: pagePadding(context, top: AppSpacing.xs),
          children: [
            _header(),
            const SizedBox(height: AppSpacing.lg),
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

  Widget _header() {
    final v = c.visit;
    final stage = visitStage(v);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: Icons.storefront_outlined, color: stage.color, size: 56),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(v.title, style: AppTypography.headline),
              const SizedBox(height: AppSpacing.xxs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(stage.label, color: stage.color),
                  if (v.riskLevel != null) RiskTag(v.riskLevel!),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _details() {
    final v = c.visit;
    final business = v.business;
    return AppCard(
      child: FieldGrid([
        Field('رقم المهمة', '${v.id}'),
        Field('تاريخ الزيارة', formatDate(v.date)),
        Field('الرقم الضريبي', v.taxNumber, ltr: true),
        Field('حالة الزيارة', v.status),
        if (business != null && business.status.isNotEmpty)
          Field('حالة المحل', business.status),
        if (v.riskLevel != null) Field('مستوى الخطورة', v.riskLevel!),
      ]),
    );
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
              const IconTile(
                icon: Icons.description_outlined,
                color: AppColors.secondary,
              ),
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
