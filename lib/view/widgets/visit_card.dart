import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'status_badge.dart';

/// One visit (task) in a list: its day, the business and the status. With
/// [showReport] it shows the report number and status instead of the visit
/// stage (used on the reports tab).
class VisitCard extends StatelessWidget {
  const VisitCard({
    super.key,
    required this.visit,
    required this.onTap,
    this.showReport = false,
    this.action,
  });
  final Visit visit;
  final VoidCallback onTap;
  final bool showReport;

  /// A button under the visit (the next task on the home screen).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final stage = visitStage(visit);
    final number = showReport ? 'محضر ${visit.reportId}' : 'زيارة ${visit.id}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  DateTile(visit.date),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall,
                        ),
                        Text(
                          '$number  ·  رقم ضريبي ${visit.taxNumber}',
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (showReport)
                              StatusBadge(visit.reportStatus ?? '')
                            else
                              StatusBadge(
                                stage.label,
                                color: stage.color,
                                icon: stage.icon,
                                solid: stage.solid,
                              ),
                            if (visit.riskLevel != null)
                              RiskTag(visit.riskLevel!),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (action == null)
                    const Icon(
                      Icons
                          .chevron_right_rounded, // Mirrored in RTL: "forward".
                      color: AppColors.textMuted,
                    ),
                ],
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.md),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The day of a visit as a small calendar page. Today is filled, so the
/// inspector finds today's work first.
class DateTile extends StatelessWidget {
  const DateTile(this.date, {super.key});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final day = formatDay(date);
    final today = day == 'اليوم';
    final near = day != formatDate(date);
    final color = today ? Colors.white : AppColors.primary;
    return Semantics(
      label: day,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 64),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: today ? AppColors.primary : AppColors.background,
          borderRadius: AppRadius.control,
        ),
        child: Column(
          children: [
            Text(
              '${date.day}',
              style: AppTypography.headline.copyWith(color: color, height: 1.2),
            ),
            Text(
              near ? day : formatMonth(date),
              style: AppTypography.labelSmall.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// "مستوى الخطورة: مرتفع" in warning colors.
class RiskTag extends StatelessWidget {
  const RiskTag(this.level, {super.key, this.color = AppColors.warning});
  final String level;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.warning_amber_rounded, size: AppIconSize.sm, color: color),
      const SizedBox(width: AppSpacing.xxs),
      Flexible(
        child: Text(
          'مستوى الخطورة: $level',
          style: AppTypography.labelSmall.copyWith(color: color),
        ),
      ),
    ],
  );
}
