import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import '../models/report.dart';
import 'format.dart';
import 'report_evidence.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/info_list.dart';
import 'widgets/layout.dart';
import 'widgets/report_actions.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';

/// The inspection report (المحضر) of one visit, laid out like an official
/// document, with its evidence.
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
        bottomNavigationBar: ReportActions.isNeeded(c)
            ? ReportActions(controller: c)
            : null,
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
    final place = c.visit.business?.location;
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final first = [
      _document(report),
      if (RejectionBanner.isNeeded(c.visit)) ...[
        const SizedBox(height: AppSpacing.sm),
        RejectionBanner(visit: c.visit),
      ],
      ..._banners(),
      if (place != null) ...[
        const SizedBox(height: AppSpacing.lg),
        const SectionTitle('موقع المحل'),
        PointMap(point: place),
      ],
    ];
    final second = [
      if (!wide) const SizedBox(height: AppSpacing.lg),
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

  List<Widget> _banners() => [
    if (!c.canEdit) ...[
      const SizedBox(height: AppSpacing.sm),
      InfoBanner(
        text:
            'حالة الزيارة "${visitStage(c.visit.status).label}": '
            'المحضر للعرض فقط.',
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

  Widget _document(Report report) => InfoList(header: _letterhead(), [
    InfoRow('المحل', c.visit.title),
    InfoRow('الرقم الضريبي', c.visit.taxNumber, ltr: true),
    InfoRow('وقت المعاينة', formatDateTime(report.time), ltr: true),
    InfoRow('حالة الزيارة', visitStage(c.visit.status).label),
    InfoRow('المفتش', widget.session.user.name),
    InfoRow('رمز المحضر', report.qrCode, ltr: true),
  ]);

  /// The authority and the visit status on a blue band.
  Widget _letterhead() => Container(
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
                child: StatusBadge(c.visit.status),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
