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
          'سيتم تعليم الزيارة كمكتملة، ولن تتمكن بعدها من تعديل المخالفات '
          'أو إضافة مرفقات من التطبيق. هل تريد المتابعة؟',
      confirmLabel: 'إنهاء الزيارة',
    );
    if (!ok || !mounted) return;
    if (await c.completeVisit() && mounted) {
      showMessage(context, 'تم إنهاء الزيارة. المحضر لدى المشرف للمراجعة.');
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
        body: RefreshIndicator(onRefresh: c.load, child: _body(report)),
        bottomNavigationBar: report != null && c.canEdit ? _bottom() : null,
      );
    },
  );

  Widget _body(Report? report) {
    const padding = EdgeInsets.all(AppSizes.page);
    if (report == null) {
      return ListView(
        padding: padding,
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
    final point = LatLng(report.latitude, report.longitude);
    return ListView(
      padding: padding,
      children: [
        _document(report),
        const SizedBox(height: AppSizes.gap),
        if (!c.canEdit)
          InfoBanner(
            text: c.visit.isCompleted
                ? 'الزيارة مكتملة: المحضر للعرض فقط.'
                : 'حالة المحضر "${report.status}": المحضر للعرض فقط.',
            icon: Icons.lock_outline,
          ),
        if (c.error != null) ...[
          const SizedBox(height: AppSizes.gap),
          InfoBanner(
            text: c.error!,
            color: AppColors.danger,
            icon: Icons.error_outline,
          ),
        ],
        const SizedBox(height: 16),
        const SectionTitle('موقع المعاينة'),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          child: SizedBox(
            height: 190,
            child: AppMap(
              center: point,
              markers: [mapPin(point, color: AppColors.primary)],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${report.latitude.toStringAsFixed(6)}, '
          '${report.longitude.toStringAsFixed(6)}',
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        SectionTitle(
          'المخالفات (${report.violations.length})',
          action: c.canEdit ? 'تعديل' : null,
          onAction: () => showViolationsSheet(context, c),
        ),
        _violations(report),
        const SizedBox(height: 16),
        EvidenceSection(controller: c),
      ],
    );
  }

  Widget _document(Report report) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const IconTile(icon: Icons.account_balance_outlined, size: 48),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مصلحة الضرائب',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'محضر تفتيش ميداني',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            StatusBadge(report.status),
          ],
        ),
        const Divider(height: 24),
        InfoRow(icon: Icons.tag, label: 'رقم المحضر', value: '${report.id}'),
        InfoRow(
          icon: Icons.qr_code_2,
          label: 'رمز المحضر',
          value: report.qrCode,
          ltr: true,
        ),
        InfoRow(
          icon: Icons.schedule,
          label: 'وقت المعاينة',
          value: formatDateTime(report.time),
        ),
        InfoRow(
          icon: Icons.storefront_outlined,
          label: 'المحل',
          value: c.visit.title,
        ),
        InfoRow(
          icon: Icons.numbers,
          label: 'الرقم الضريبي',
          value: c.visit.taxNumber,
          ltr: true,
        ),
        InfoRow(
          icon: Icons.badge_outlined,
          label: 'المفتش',
          value: widget.session.user.name,
        ),
        InfoRow(
          icon: Icons.flag_outlined,
          label: 'حالة الزيارة',
          value: c.visit.status,
        ),
      ],
    ),
  );

  Widget _violations(Report report) {
    if (report.violations.isEmpty) {
      return const Text(
        'لم تُسجّل مخالفات في هذا المحضر.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in report.violations)
          StatusBadge(v.name, color: AppColors.danger, icon: Icons.gavel),
      ],
    );
  }

  Widget _bottom() {
    final blocked = c.busy || c.uploads.isNotEmpty;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.uploads.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'أكمل رفع المرفقات أو أزل الفاشلة قبل إنهاء الزيارة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.warning, fontSize: 12),
                ),
              ),
            FilledButton.icon(
              onPressed: blocked ? null : _complete,
              icon: c.busy
                  ? const ButtonSpinner()
                  : const Icon(Icons.task_alt_rounded),
              label: const Text('إنهاء الزيارة'),
            ),
          ],
        ),
      ),
    );
  }
}
