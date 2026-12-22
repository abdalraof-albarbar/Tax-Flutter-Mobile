import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'status_badge.dart';

/// One visit (task) in a list. With [showReport] it shows the report number
/// and status instead of the visit stage (used on the reports tab).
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
    final stage = visitStage(visit);
    final badge = showReport ? visit.reportStatus ?? '' : stage.label;
    final color = showReport ? statusColor(badge) : stage.color;
    final meta = [
      showReport ? 'محضر ${visit.reportId}' : 'زيارة ${visit.id}',
      'ض ${visit.taxNumber}',
      formatDay(visit.date),
    ].join('  ·  ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: showReport ? Icons.description_outlined : stage.icon,
                color: color,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            visit.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        StatusBadge(badge, color: color),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(meta, style: AppTypography.caption),
                    if (visit.riskLevel != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      RiskTag(visit.riskLevel!),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "خطورة: مرتفع" in warning colors.
class RiskTag extends StatelessWidget {
  const RiskTag(this.level, {super.key});
  final String level;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.warning_amber_rounded,
        size: AppIconSize.sm,
        color: AppColors.warning,
      ),
      const SizedBox(width: AppSpacing.xxs),
      Text(
        'مستوى الخطورة: $level',
        style: AppTypography.labelSmall.copyWith(color: AppColors.warning),
      ),
    ],
  );
}
