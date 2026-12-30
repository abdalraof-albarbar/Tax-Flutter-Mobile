import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../theme.dart';
import 'brand.dart';
import 'common.dart';
import 'status_badge.dart';
import 'visit_card.dart';
import 'workflow_steps.dart';

/// The top of the visit details: the business on navy, then where the visit
/// stands.
class VisitHero extends StatelessWidget {
  const VisitHero({super.key, required this.visit});
  final Visit visit;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrandSurface(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  StatusBadge(visit.status, onDark: true),
                  DayLabel(visit.date, onDark: true),
                ],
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
                'رقم ضريبي ${visit.taxNumber}',
                style: AppTypography.body.copyWith(
                  color: AppColors.onDarkMuted,
                ),
              ),
              if (visit.riskLevel != null) ...[
                const SizedBox(height: AppSpacing.xs),
                RiskTag(visit.riskLevel!, color: AppColors.onDarkWarning),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: WorkflowSteps(visit: visit),
        ),
      ],
    ),
  );
}
