import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import '../models/report.dart';
import 'format.dart';
import 'report_evidence.dart';
import 'theme.dart';
import 'violations_sheet.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/info_list.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';

/// The inspection report (المحضر) of one visit, laid out like an official
/// document, with its location, violations and evidence.
class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.session,
    required this.controller,
    this.ownsController = false,
  });
  final Session session;
  final VisitController controller;
  final bool ownsController;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  VisitController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    if (c.report == null) c.load();
  }

  @override
  void dispose() {
    if (widget.ownsController) c.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final ok = await confirmAction(
      context,
      title: 'إنهاء الزيارة',
      message:
          'ستُعلَّم الزيارة كمكتملة، ولن تتمكن بعدها من تعديل المخالفات '
          'أو إضافة مرفقات من التطبيق.',
      confirmLabel: 'إنهاء الزيارة',
      icon: Icons.task_alt_rounded,
    );
    if (!ok || !mounted) return;
    if (await c.completeVisit() && mounted) {
      showMessage(
        context,
        'تم إنهاء الزيارة. المحضر لدى المشرف للمراجعة.',
        kind: MessageKind.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final report = c.report;
      return Scaffold(
        appBar: AppBar(
          title: Text(report == null ? 'المحضر' : 'محضر رقم ${report.id}'),
        ),
        body: RefreshIndicator(
          onRefresh: c.load,
          child: FadeSwitcher(
            switchKey: report == null ? 'none' : 'report',
            child: _body(report),
          ),
        ),
        bottomNavigationBar: report != null && c.canEdit ? _bottom() : null,
      );
    },
  );

  Widget _body(Report? report) {
    if (report == null) {
      return ListView(
        padding: pagePadding(context),
        children: [
          if (c.loading)
            const SkeletonList(count: 3, height: 120)
          else if (c.error != null)
            ErrorState(message: c.error!, onRetry: c.load)
          else
            const EmptyState(title: 'لا يوجد محضر لهذه الزيارة بعد'),
        ],
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final first = [
      _document(report),
      ..._banners(report),
      const SizedBox(height: AppSpacing.lg),
      const SectionTitle('موقع المعاينة'),
      PointMap(point: LatLng(report.latitude, report.longitude)),
    ];
    final second = [
      if (!wide) const SizedBox(height: AppSpacing.lg),
      SectionTitle(
        'المخالفات (${report.violations.length})',
        action: c.canEdit && report.violations.isNotEmpty ? 'تعديل' : null,
        actionIcon: Icons.edit_outlined,
        onAction: () => showViolationsSheet(context, c),
      ),
      _violations(report),
      const SizedBox(height: AppSpacing.lg),
      EvidenceSection(controller: c),
    ];
    if (!wide) {
      return ListView(
        padding: pagePadding(context),
        children: [...first, ...second],
      );
    }
    return ListView(
      padding: pagePadding(context, maxWidth: 1100),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: first,
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: second,
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _banners(Report report) => [
    if (!c.canEdit) ...[
      const SizedBox(height: AppSpacing.sm),
      InfoBanner(
        text: c.visit.isCompleted
            ? 'الزيارة مكتملة: المحضر للعرض فقط.'
            : 'حالة المحضر "${report.status}": المحضر للعرض فقط.',
        icon: Icons.lock_outline_rounded,
        color: AppColors.textMuted,
      ),
    ],
    if (c.error != null) ...[
      const SizedBox(height: AppSpacing.sm),
      InfoBanner(
        text: c.error!,
        color: AppColors.danger,
        icon: Icons.error_outline_rounded,
      ),
    ],
  ];

  Widget _document(Report report) => InfoList(header: _letterhead(report), [
    InfoRow('المحل', c.visit.title),
    InfoRow('الرقم الضريبي', c.visit.taxNumber, ltr: true),
    InfoRow('وقت المعاينة', formatDateTime(report.time), ltr: true),
    InfoRow('حالة الزيارة', c.visit.status),
    InfoRow('المفتش', widget.session.user.name),
    InfoRow('رمز المحضر', report.qrCode, ltr: true),
  ]);

  /// The authority and the report status on a blue band.
  Widget _letterhead(Report report) => Container(
    color: AppColors.primary,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        const AppEmblem(size: 48),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'محضر تفتيش ميداني',
                style: AppTypography.titleMedium.copyWith(color: Colors.white),
              ),
              Text(
                'مصلحة الضرائب',
                style: AppTypography.body.copyWith(
                  color: AppColors.onDarkMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              // White under the badge, so its colors read as on a card.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: StatusBadge(report.status),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _violations(Report report) {
    if (report.violations.isEmpty) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'لم تُسجّل مخالفات في هذا المحضر.',
              style: AppTypography.bodyMuted,
            ),
            if (c.canEdit) ...[
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => showViolationsSheet(context, c),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة مخالفات'),
              ),
            ],
          ],
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, v) in report.violations.indexed) ...[
            if (i > 0) const Divider(indent: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  const IconTile(
                    icon: Icons.gavel_rounded,
                    color: AppColors.danger,
                    size: 36,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(v.name, style: AppTypography.body)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bottom() {
    final pending = c.uploads.isNotEmpty;
    return BottomActionBar(
      note: pending
          ? const Text(
              'أكمل رفع المرفقات أو أزل الفاشلة قبل إنهاء الزيارة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.warning, fontSize: 13),
            )
          : null,
      child: FilledButton.icon(
        onPressed: c.busy || pending ? null : _complete,
        icon: c.busy
            ? const ButtonSpinner()
            : const Icon(Icons.task_alt_rounded),
        label: const Text('إنهاء الزيارة'),
      ),
    );
  }
}
