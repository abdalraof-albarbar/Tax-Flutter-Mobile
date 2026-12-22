import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../theme.dart';

/// The color of a visit or report status. The first three are the values the
/// backend uses; the supervisor may write other words, matched loosely here.
Color statusColor(String status) {
  if (status == VisitStatus.scheduled) return AppColors.info;
  if (status == ReportStatus.pendingReview) return AppColors.warning;
  if (status == VisitStatus.completed) return AppColors.success;
  if (status.contains('رفض') || status.contains('مرفوض')) {
    return AppColors.danger;
  }
  if (status.contains('مقبول') || status.contains('معتمد')) {
    return AppColors.success;
  }
  return AppColors.textMuted;
}

/// Where a visit is in the inspector's work, for lists and cards. The same
/// words as the filters on the tasks tab.
({String label, Color color, IconData icon}) visitStage(Visit visit) {
  if (visit.isCompleted) {
    return (
      label: 'مكتملة',
      color: AppColors.success,
      icon: Icons.task_alt_rounded,
    );
  }
  if (visit.status == VisitStatus.scheduled && visit.hasReport) {
    return (
      label: 'قيد التنفيذ',
      color: AppColors.primary,
      icon: Icons.edit_document,
    );
  }
  if (visit.status == VisitStatus.scheduled) {
    return (
      label: 'جديدة',
      color: AppColors.info,
      icon: Icons.storefront_outlined,
    );
  }
  return (
    label: visit.status,
    color: statusColor(visit.status),
    icon: Icons.storefront_outlined,
  );
}

/// A small colored pill, such as "جديدة" or "بانتظار المراجعة".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.color, this.icon});
  final String status;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color ?? statusColor(status);
    return Semantics(
      label: 'الحالة: $status',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 10, 3),
        decoration: BoxDecoration(
          color: AppColors.tint(c),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 14, color: c)
            else
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(color: c),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
