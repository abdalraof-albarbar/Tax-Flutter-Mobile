import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../../controllers/visits_controller.dart';
import '../../models/user.dart';
import '../../models/visit.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'location_card.dart';
import 'status_badge.dart';
import 'visit_card.dart';

/// The dark header of the home screen: who is signed in, GPS state and the
/// three task numbers.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.user,
    required this.visits,
    required this.location,
  });
  final User user;
  final VisitsController visits;
  final LocationController location;

  String get _greeting =>
      DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              color: AppColors.accent,
              size: AppIconSize.md,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Expanded(
            child: Text(
              'منظومة التفتيش الضريبي',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.onDarkMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          LocationPill(location: location),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.accent.withValues(alpha: 0.16),
            child: Text(
              initialOf(user.name),
              style: AppTypography.titleLarge.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: AppTypography.body.copyWith(
                    color: AppColors.onDarkMuted,
                  ),
                ),
                Text(
                  user.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headline.copyWith(color: Colors.white),
                ),
                const Text(
                  'مفتش ميداني',
                  style: TextStyle(color: AppColors.accent, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      _stats(),
    ],
  );

  Widget _stats() {
    String show(int n) => visits.loaded ? '$n' : '—';
    final divider = VerticalDivider(
      width: 1,
      thickness: 1,
      color: Colors.white.withValues(alpha: 0.12),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: AppRadius.card,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Stat(show(visits.newCount), 'مهام جديدة'),
            divider,
            _Stat(show(visits.underReviewCount), 'بانتظار المراجعة'),
            divider,
            _Stat(show(visits.completedCount), 'مكتملة'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.headline.copyWith(color: Colors.white),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.onDarkMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The one visit to work on now, with its main action.
class NextTaskCard extends StatelessWidget {
  const NextTaskCard({super.key, required this.visit, required this.onOpen});
  final Visit visit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final stage = visitStage(visit);
    return AppCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusBadge(stage.label, color: stage.color),
              const Spacer(),
              const Icon(
                Icons.event_outlined,
                size: AppIconSize.sm,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(formatDay(visit.date), style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            visit.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleLarge,
          ),
          Text(
            'الرقم الضريبي ${visit.taxNumber}  ·  زيارة ${visit.id}',
            style: AppTypography.caption,
          ),
          if (visit.riskLevel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RiskTag(visit.riskLevel!),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onOpen,
            icon: Icon(
              visit.hasReport ? Icons.edit_document : Icons.play_arrow_rounded,
            ),
            label: Text(visit.hasReport ? 'متابعة المحضر' : 'بدء المعاينة'),
          ),
        ],
      ),
    );
  }
}

/// A shortcut to a screen that is not a tab (pending reports, the map).
class ShortcutTile extends StatelessWidget {
  const ShortcutTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.count,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: icon, color: color, size: 40),
              const Spacer(),
              if (count != null && count! > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 26),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded, // Mirrored in RTL: "forward".
                  color: AppColors.textMuted,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: AppTypography.titleSmall),
          Text(subtitle, style: AppTypography.caption),
        ],
      ),
    ),
  );
}
