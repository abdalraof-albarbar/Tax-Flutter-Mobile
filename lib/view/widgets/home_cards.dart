import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../../models/user.dart';
import '../format.dart';
import '../theme.dart';
import 'common.dart';
import 'location_card.dart';

/// The inspector's card at the top of the home screen: who is signed in and
/// whether GPS is ready.
class InspectorCard extends StatelessWidget {
  const InspectorCard({super.key, required this.user, required this.location});
  final User user;
  final LocationController location;

  String get _greeting =>
      DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

  @override
  Widget build(BuildContext context) {
    final muted = AppTypography.body.copyWith(color: AppColors.onDarkMuted);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            user.name,
            radius: 32,
            color: AppColors.surface,
            textColor: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting, style: muted),
                Text(
                  user.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headline.copyWith(color: Colors.white),
                ),
                Text('مفتش ميداني  ·  رقم\u00A0${user.id}', style: muted),
                const SizedBox(height: AppSpacing.xxs),
                LocationPill(location: location),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The first letter of the name in a circle.
class UserAvatar extends StatelessWidget {
  const UserAvatar(
    this.name, {
    super.key,
    this.radius = 26,
    this.color = AppColors.primary,
    this.textColor = Colors.white,
  });
  final String name;
  final double radius;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        initialOf(name),
        style: AppTypography.headline.copyWith(color: textColor),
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
    required this.onTap,
  });

  /// Null until the visits are loaded.
  final int? value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: ${value ?? 'غير متاح'}',
    excludeSemantics: true,
    onTap: onTap,
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${value ?? '—'}',
            textAlign: TextAlign.center,
            style: AppTypography.headline.copyWith(
              color: AppColors.primary,
              fontSize: 28,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    ),
  );
}

/// A full-width row that opens another screen (the map).
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          IconTile(icon: icon, size: 48),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleSmall),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded, // Mirrored in RTL: "forward".
            color: AppColors.textMuted,
          ),
        ],
      ),
    ),
  );
}
