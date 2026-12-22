import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'status_badge.dart';
import 'visit_card.dart';

/// The visit in focus on a solid blue card: the next task on the home screen
/// (with its action) and the top of the visit details.
class VisitHero extends StatelessWidget {
  const VisitHero({super.key, required this.visit, this.onOpen});
  final Visit visit;

  /// Shows the main action when set.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.primary,
    borderRadius: AppRadius.card,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [_stage(), _date()],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              visit.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headline.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'زيارة ${visit.id}  ·  رقم ضريبي ${visit.taxNumber}',
              style: AppTypography.body.copyWith(color: AppColors.onDarkMuted),
            ),
            if (visit.riskLevel != null) ...[
              const SizedBox(height: AppSpacing.xs),
              RiskTag(visit.riskLevel!, color: AppColors.onDarkWarning),
            ],
            if (onOpen != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                ),
                onPressed: onOpen,
                icon: Icon(
                  visit.hasReport
                      ? Icons.edit_document
                      : Icons.play_arrow_rounded,
                ),
                label: Text(visit.hasReport ? 'متابعة المحضر' : 'بدء المعاينة'),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _stage() {
    final label = visitStage(visit).label;
    return Semantics(
      label: 'الحالة: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: AppColors.onDarkMuted,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _date() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.event_outlined,
        size: AppIconSize.md,
        color: AppColors.onDarkMuted,
      ),
      const SizedBox(width: AppSpacing.xxs),
      Text(
        formatDay(visit.date),
        style: AppTypography.label.copyWith(color: Colors.white),
      ),
    ],
  );
}
