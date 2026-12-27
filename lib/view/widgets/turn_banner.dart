import 'package:material_ui/material_ui.dart';

import '../../controllers/route_controller.dart';
import '../../models/visit_route.dart';
import '../format.dart';
import '../theme.dart';

/// The next turn and how far it is, on top of the map.
class TurnBanner extends StatelessWidget {
  const TurnBanner({super.key, required this.route});
  final RouteController route;

  @override
  Widget build(BuildContext context) {
    if (route.loadingRoute) {
      return const _Banner(
        icon: Icons.route_outlined,
        title: 'جارٍ حساب الطريق...',
      );
    }
    final step = route.nextStep;
    if (step == null || route.fix == null || route.isNear) {
      return const SizedBox.shrink();
    }
    return _Banner(
      icon: turnIcon(step),
      title: 'بعد ${formatDistance(step.start - route.metersDone)}',
      text: step.text,
    );
  }
}

/// The arrow of a turn. Mapbox lists the names in its Directions API docs.
IconData turnIcon(RouteStep step) {
  if (step.type == 'arrive') return Icons.sports_score;
  if (step.type == 'roundabout' || step.type == 'rotary') {
    return Icons.roundabout_right;
  }
  return switch (step.direction) {
    'uturn' => Icons.u_turn_left,
    'sharp left' => Icons.turn_sharp_left,
    'left' => Icons.turn_left,
    'slight left' => Icons.turn_slight_left,
    'sharp right' => Icons.turn_sharp_right,
    'right' => Icons.turn_right,
    'slight right' => Icons.turn_slight_right,
    _ => Icons.straight,
  };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.title, this.text});
  final IconData icon;
  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(
      color: AppColors.primary,
      borderRadius: AppRadius.card,
      boxShadow: AppShadows.floating,
    ),
    child: Row(
      children: [
        // Never mirrored: a left turn stays left in Arabic.
        Icon(
          icon,
          size: 40,
          color: Colors.white,
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(color: Colors.white),
              ),
              if (text != null)
                Text(
                  text!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.onDarkMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
