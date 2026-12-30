import 'package:material_ui/material_ui.dart';

import '../../controllers/route_controller.dart';
import '../format.dart';
import '../theme.dart';
import 'app_button.dart';
import 'common.dart';
import 'layout.dart';
import 'state_views.dart';

/// Under the map: how far the business is, what is wrong, and the start
/// button once the inspector is near.
class RoutePanel extends StatelessWidget {
  const RoutePanel({
    super.key,
    required this.route,
    required this.starting,
    required this.startError,
    required this.onStart,
  });
  final RouteController route;
  final bool starting;
  final String? startError;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => BottomActionBar(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _distance(),
        ..._problems(),
        const SizedBox(height: AppSpacing.md),
        _action(),
        // Why there is no start button yet, when nothing else says it.
        if (route.fix != null &&
            route.fix!.problem == null &&
            route.startProblem != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            route.startProblem!,
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ],
    ),
  );

  Widget _distance() {
    final (title, detail) = _distanceText();
    return Row(
      children: [
        IconTile(
          icon: route.isNear
              ? Icons.where_to_vote_outlined
              : Icons.directions_car_outlined,
          color: route.isNear ? AppColors.success : AppColors.primary,
          size: 52,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleLarge),
              Text(detail, style: AppTypography.caption),
            ],
          ),
        ),
      ],
    );
  }

  (String, String) _distanceText() {
    final fix = route.fix;
    final meters = route.metersLeft;
    final way = route.route;
    if (fix == null) {
      return (
        'جارٍ تحديد موقعك...',
        'قد يستغرق ذلك بضع ثوانٍ في الأماكن المغلقة.',
      );
    }
    if (meters == null) {
      return ('موقعك محدد', 'دقة الموقع ${formatDistance(fix.accuracy)}');
    }
    if (route.isNear) {
      return ('وصلت إلى المحل', 'أنت على بعد ${formatDistance(meters)} منه.');
    }
    final title = 'المحل على بعد ${formatDistance(meters)}';
    if (way == null) return (title, 'المسافة المباشرة');
    return (
      title,
      'الطريق ${formatDistance(way.meters)}  ·  ${formatDuration(way.duration)}',
    );
  }

  List<Widget> _problems() => [
    if (route.business == null)
      const _Problem(
        text:
            'موقع هذا المحل غير مسجل، فلا يوجد طريق ولا فحص للمسافة. '
            'تأكد أنك أمام المحل.',
        color: AppColors.warning,
        icon: Icons.wrong_location_outlined,
      ),
    if (route.locationError != null)
      _Problem(
        text: route.locationError!,
        color: AppColors.danger,
        icon: Icons.gps_off_rounded,
        actionLabel: route.location.isReady ? null : 'تفعيل',
        onAction: route.location.openSettings,
      )
    else if (route.fix?.problem != null)
      _Problem(
        text: route.fix!.problem!,
        color: AppColors.warning,
        icon: Icons.warning_amber_rounded,
      ),
    if (route.routeError != null && !route.isNear)
      _Problem(
        text: route.routeError!,
        color: AppColors.warning,
        icon: Icons.route_outlined,
        actionLabel: 'إعادة',
        onAction: route.loadRoute,
      ),
    if (startError != null)
      _Problem(
        text: startError!,
        color: AppColors.danger,
        icon: Icons.error_outline_rounded,
      ),
  ];

  Widget _action() {
    if (route.startProblem == null) {
      return AppButton(
        label: 'ابدأ الزيارة',
        icon: Icons.play_arrow_rounded,
        loading: starting,
        onPressed: onStart,
      );
    }
    return AppButton(
      label: 'تحديث الموقع',
      icon: Icons.my_location_rounded,
      kind: AppButtonKind.secondary,
      onPressed: route.watch,
    );
  }
}

/// A banner with space above it.
class _Problem extends StatelessWidget {
  const _Problem({
    required this.text,
    required this.color,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });
  final String text;
  final Color color;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: InfoBanner(
      text: text,
      color: color,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}
