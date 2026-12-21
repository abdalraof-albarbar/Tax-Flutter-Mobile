import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'status_badge.dart';

/// One visit (task) in a list. With [showReport] it shows the report number
/// and status instead of the visit status (used on the reports tab).
class VisitCard extends StatelessWidget {
  const VisitCard({
    super.key,
    required this.visit,
    required this.onTap,
    this.showReport = false,
  });
  final Visit visit;
  final VoidCallback onTap;
  final bool showReport;

  @override
  Widget build(BuildContext context) {
    final status = showReport ? visit.reportStatus ?? '' : visit.status;
    final color = statusColor(status);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.gap),
      decoration: cardDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Thin status color strip on the start side.
                Container(
                  width: 4,
                  margin: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                    child: _content(status),
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 10),
                  child: Icon(Icons.chevron_left, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(String status) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              visit.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 14,
        runSpacing: 4,
        children: [
          _Meta(
            icon: showReport ? Icons.description_outlined : Icons.tag,
            text: showReport
                ? 'محضر رقم ${visit.reportId}'
                : 'زيارة رقم ${visit.id}',
          ),
          _Meta(icon: Icons.numbers, text: 'ض: ${visit.taxNumber}'),
          _Meta(icon: Icons.event_outlined, text: formatDate(visit.date)),
          if (visit.riskLevel != null)
            _Meta(
              icon: Icons.warning_amber_rounded,
              text: 'الخطورة: ${visit.riskLevel}',
              color: AppColors.warning,
            ),
        ],
      ),
    ],
  );
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: color ?? AppColors.textMuted),
      const SizedBox(width: 4),
      Text(
        text,
        style: TextStyle(fontSize: 12, color: color ?? AppColors.textMuted),
      ),
    ],
  );
}
