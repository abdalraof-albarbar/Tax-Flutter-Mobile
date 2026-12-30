import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'status_badge.dart';

/// One visit (task) in a list: its status and day, then the business. With
/// [showReport] it shows the report number instead of the visit number (used
/// on the reports tab).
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

  /// A button under the visit. With it the card is the main one of the page
  /// (the next task on the home screen), so its title is larger.
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Semantics(
      button: true,
      child: AppCard(
        onTap: onTap,
        borderColor: action == null
            ? null
            : AppColors.primary.withValues(alpha: 0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The day moves under the status when the text is very large.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [StatusBadge(visit.status), DayLabel(visit.date)],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(child: _business()),
                if (action == null) const ForwardIcon(),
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

  Widget _business() {
    final number = showReport ? 'محضر ${visit.reportId}' : 'زيارة ${visit.id}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          visit.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: action == null
              ? AppTypography.titleMedium
              : AppTypography.titleLarge,
        ),
        Text(
          '$number  ·  رقم ضريبي ${visit.taxNumber}',
          style: AppTypography.caption,
        ),
        if (visit.riskLevel != null) ...[
          const SizedBox(height: AppSpacing.xs),
          RiskTag(visit.riskLevel!),
        ],
      ],
    );
  }
}

/// The day of a visit. Today is in the main color, so the inspector finds
/// today's work first.
class DayLabel extends StatelessWidget {
  const DayLabel(this.date, {super.key, this.onDark = false});
  final DateTime date;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final day = formatDay(date);
    final today = day == 'اليوم';
    final color = onDark
        ? AppColors.onDarkMuted
        : today
        ? AppColors.primary
        : AppColors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          today ? Icons.today_rounded : Icons.event_outlined,
          size: AppIconSize.sm,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          day,
          style: AppTypography.labelSmall.copyWith(
            color: color,
            fontWeight: today ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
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
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          'مستوى الخطورة: $level',
          style: AppTypography.labelSmall.copyWith(color: color),
        ),
      ),
    ],
  );
}
