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

/// A small colored label, such as "مجدولة" or "بانتظار المراجعة".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.color, this.icon});
  final String status;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color ?? statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tint(c),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 4),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            status,
            style: TextStyle(
              color: c,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
