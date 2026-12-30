import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../../models/user.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'location_card.dart';

/// The top of the home screen: who is signed in, the day and whether GPS is
/// ready.
class InspectorHeader extends StatelessWidget {
  const InspectorHeader({
    super.key,
    required this.user,
    required this.location,
  });
  final User user;
  final LocationController location;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'صباح الخير' : 'مساء الخير';
    final muted = AppTypography.caption.copyWith(color: AppColors.onDarkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            UserAvatar(user.name),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: muted),
                  Text(
                    user.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headline.copyWith(color: Colors.white),
                  ),
                  Text('مفتش ميداني  ·  رقم\u00A0${user.id}', style: muted),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            Text(
              formatLongDate(now),
              style: AppTypography.labelSmall.copyWith(color: Colors.white),
            ),
            LocationPill(location: location),
          ],
        ),
      ],
    );
  }
}

/// The first letter of the name in a circle, for navy backgrounds.
class UserAvatar extends StatelessWidget {
  const UserAvatar(this.name, {super.key, this.radius = 28});
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.accent, width: 1.5),
      ),
      child: Text(
        initialOf(name),
        textScaler: TextScaler.noScaling,
        style: AppTypography.headline.copyWith(
          color: Colors.white,
          fontSize: radius * 0.8,
          height: 1.2,
        ),
      ),
    ),
  );
}

/// The task numbers side by side on one card.
class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.tiles});
  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0)
              const VerticalDivider(
                width: 1,
                indent: AppSpacing.lg,
                endIndent: AppSpacing.lg,
              ),
            Expanded(child: tile),
          ],
        ],
      ),
    ),
  );
}

/// A big number with its label. Tapping it opens the list behind the number.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  /// Null until the visits are loaded.
  final int? value;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: ${value ?? 'غير متاح'}',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            IconTile(icon: icon, color: color, size: 36),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${value ?? '—'}',
              style: AppTypography.display.copyWith(height: 1.2),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(height: 1.4),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A full-width row that opens another screen (the map, the reports to
/// correct).
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.color = AppColors.primary,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: AppCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: icon, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleSmall),
                if (subtitle != null)
                  Text(subtitle!, style: AppTypography.caption),
              ],
            ),
          ),
          const ForwardIcon(),
        ],
      ),
    ),
  );
}
