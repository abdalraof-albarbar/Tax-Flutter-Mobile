import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/visit_controller.dart';
import 'format.dart';
import 'report_screen.dart';
import 'start_inspection_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';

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
      appBar: AppBar(title: Text('مهمة رقم ${c.visit.id}')),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.page),
          children: [
            _header(),
            const SizedBox(height: AppSizes.gap),
            if (c.error != null) ...[
              InfoBanner(
                text: c.error!,
                color: AppColors.danger,
                icon: Icons.error_outline,
              ),
              const SizedBox(height: AppSizes.gap),
            ],
            _details(),
            const SizedBox(height: AppSizes.gap),
            if (c.loading && c.report == null && c.visit.hasReport)
              const SkeletonList(count: 1)
            else
              _reportBlock(),
          ],
        ),
      ),
      bottomNavigationBar: _actions(),
    ),
  );

  Widget _header() {
    final v = c.visit;
    return AppCard(
      child: Row(
        children: [
          const IconTile(icon: Icons.storefront_outlined, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                StatusBadge(v.status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details() {
    final v = c.visit;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          InfoRow(icon: Icons.tag, label: 'رقم المهمة', value: '${v.id}'),
          InfoRow(
            icon: Icons.numbers,
            label: 'الرقم الضريبي',
            value: v.taxNumber,
            ltr: true,
          ),
          InfoRow(
            icon: Icons.event_outlined,
            label: 'تاريخ الزيارة',
            value: formatDate(v.date),
          ),
          if (v.business != null && v.business!.status.isNotEmpty)
            InfoRow(
              icon: Icons.storefront_outlined,
              label: 'حالة المحل',
              value: v.business!.status,
            ),
          if (v.riskLevel != null)
            InfoRow(
              icon: Icons.warning_amber_rounded,
              label: 'مستوى الخطورة',
              value: v.riskLevel!,
            ),
        ],
      ),
    );
  }

  Widget _reportBlock() {
    final report = c.report;
    if (report == null) {
      if (c.visit.isCompleted) return const SizedBox.shrink();
      return const InfoBanner(
        text:
            'عند بدء المعاينة يُسجَّل موقعك الحالي (GPS) ووقت البدء مع المحضر. '
            'تأكد أنك في موقع المحل قبل البدء.',
        icon: Icons.my_location,
      );
    }
    return AppCard(
      onTap: _openReport,
      child: Row(
        children: [
          const IconTile(
            icon: Icons.description_outlined,
            color: AppColors.secondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'محضر رقم ${report.id}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  formatDateTime(report.time),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(report.status),
        ],
      ),
    );
  }

  Widget? _actions() {
    final hasReport = c.visit.hasReport;
    if (c.visit.isCompleted && !hasReport) return null;
    final Widget button;
    if (!hasReport) {
      button = FilledButton.icon(
        onPressed: c.busy || c.loading ? null : _startInspection,
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('بدء المعاينة'),
      );
    } else {
      button = FilledButton.icon(
        onPressed: _openReport,
        icon: const Icon(Icons.description_outlined),
        label: Text(c.visit.isCompleted ? 'عرض المحضر' : 'متابعة المحضر'),
      );
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: button,
      ),
    );
  }
}
