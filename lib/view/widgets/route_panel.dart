import 'package:material_ui/material_ui.dart';

import '../../controllers/route_controller.dart';
import '../format.dart';
import '../theme.dart';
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
        const SizedBox(height: AppSpacing.sm),
        _action(),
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
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleMedium),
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
    if (way == null) {
      return ('المحل على بعد ${formatDistance(meters)}', 'المسافة المباشرة');
    }
    final timeLeft = way.timeLeft(route.metersDone);
    final metersLeft = way.metersLeft(route.metersDone);
    final arrival = formatTime(DateTime.now().add(timeLeft));
    return (
      'باقي ${formatDuration(timeLeft)}',
      '${formatDistance(metersLeft)}  ·  الوصول $arrival',
    );
  }

  List<Widget> _problems() => [
    if (route.business == null)
      const _Problem(
        text:
            'لم يرسل الخادم موقع هذا المحل، فلا يوجد طريق. '
            'سيتحقق الخادم من قربك عند البدء.',
        color: AppColors.warning,
        icon: Icons.wrong_location_outlined,
      )
    else if (route.startMeters == null)
      const _Problem(
        text:
            'لم يرسل الخادم مسافة البدء المسموحة. '
            'سيتحقق الخادم من قربك عند البدء.',
        color: AppColors.warning,
        icon: Icons.social_distance_outlined,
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
      return FilledButton.icon(
        onPressed: starting ? null : onStart,
        icon: starting
            ? const ButtonSpinner()
            : const Icon(Icons.play_arrow_rounded),
        label: const Text('ابدأ الزيارة'),
      );
    }
    return OutlinedButton.icon(
      onPressed: route.watch,
      icon: const Icon(Icons.my_location_rounded),
      label: const Text('تحديث الموقع'),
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
