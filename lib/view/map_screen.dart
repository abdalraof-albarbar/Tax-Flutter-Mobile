import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'navigation.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';

/// The businesses of the open visits on a Mapbox map, plus the inspector.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.session});
  final Session session;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: locate() notifies listeners on other screens,
    // which must not happen while widgets are building.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.session.location.locate(),
    );
  }

  /// Open visits whose business has a place on the server.
  List<Visit> get _visits => [
    for (final visit in widget.session.visits.visits)
      if (!visit.isCompleted &&
          visit.status != VisitStatus.cancelled &&
          visit.business?.location != null)
        visit,
  ];

  @override
  Widget build(BuildContext context) {
    final location = widget.session.location;
    return Scaffold(
      appBar: AppBar(title: const Text('الخريطة')),
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.session.visits, location]),
        builder: (context, _) {
          final visits = _visits;
          final me = location.fix?.point;
          final center =
              me ?? (visits.isEmpty ? null : visits.first.business!.location);
          if (center == null) return _empty();
          return Stack(
            children: [
              _map(center, visits, me),
              PositionedDirectional(
                bottom: AppSpacing.md,
                start: AppSpacing.md,
                end: AppSpacing.md,
                child: SafeArea(
                  top: false,
                  child: ContentWidth(
                    maxWidth: 520,
                    child: _Legend(count: visits.length, hasMe: me != null),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _empty() {
    final location = widget.session.location;
    return Center(
      child: MessageView(
        icon: Icons.location_searching,
        title: location.locating
            ? 'جارٍ تحديد موقعك...'
            : 'لا توجد مواقع لعرضها',
        text: location.locating
            ? null
            : location.error ?? 'تظهر هنا مواقع محلات زياراتك وموقعك الحالي.',
        actionLabel: location.locating ? null : 'إعادة المحاولة',
        onAction: location.locate,
      ),
    );
  }

  Widget _map(LatLng center, List<Visit> visits, LatLng? me) => AppMap(
    center: center,
    zoom: 13,
    markers: [
      for (final visit in visits)
        mapPin(
          visit.business!.location!,
          color: visitStage(visit.status).color,
          icon: Icons.storefront,
          onTap: () => openVisit(context, widget.session, visit),
        ),
      if (me != null)
        mapPin(me, color: AppColors.secondary, icon: Icons.person),
    ],
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.count, required this.hasMe});
  final int count;
  final bool hasMe;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.card,
      boxShadow: AppShadows.floating,
    ),
    child: Row(
      children: [
        const Icon(
          Icons.storefront_rounded,
          size: AppIconSize.md,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'محلات الزيارات: $count',
            style: AppTypography.titleSmall,
          ),
        ),
        if (hasMe) ...[
          const Icon(
            Icons.person_pin_circle_rounded,
            size: AppIconSize.md,
            color: AppColors.secondary,
          ),
          const SizedBox(width: AppSpacing.xxs),
          const Text('موقعي', style: AppTypography.caption),
        ],
      ],
    ),
  );
}
