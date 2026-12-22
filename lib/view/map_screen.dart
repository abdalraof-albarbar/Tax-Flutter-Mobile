import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/map_controller.dart';
import '../controllers/session.dart';
import 'format.dart';
import 'navigation.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/status_badge.dart';

/// The inspector's reports on a Mapbox map, plus the current position.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.session});
  final Session session;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final MapPointsController _points = widget.session.mapController();

  @override
  void initState() {
    super.initState();
    // After the first frame: loading notifies listeners on other screens,
    // which must not happen while widgets are building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    _points.load(widget.session.visits.withReports);
    widget.session.location.locate();
  }

  @override
  void dispose() {
    _points.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.session.location;
    return Scaffold(
      appBar: AppBar(title: const Text('الخريطة')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_points, location]),
        builder: (context, _) {
          if (_points.loading) {
            return const Center(
              child: MessageView(
                icon: Icons.map_outlined,
                title: 'جارٍ تحميل مواقع المحاضر...',
              ),
            );
          }
          if (_points.error != null) {
            return Center(
              child: ErrorState(message: _points.error!, onRetry: _load),
            );
          }
          final fix = location.fix;
          final me = fix == null ? null : LatLng(fix.latitude, fix.longitude);
          final places = [
            for (final p in _points.points)
              LatLng(p.report.latitude, p.report.longitude),
          ];
          final center = me ?? (places.isEmpty ? null : places.first);
          if (center == null) {
            return Center(
              child: MessageView(
                icon: Icons.location_searching,
                title: location.locating
                    ? 'جارٍ تحديد موقعك...'
                    : 'لا توجد مواقع لعرضها',
                text: location.locating
                    ? null
                    : 'تظهر هنا مواقع المحاضر التي أنشأتها وموقعك الحالي.',
                actionLabel: location.locating ? null : 'إعادة المحاولة',
                onAction: _load,
              ),
            );
          }
          return Stack(
            children: [
              AppMap(
                center: center,
                zoom: 13,
                markers: [
                  for (final p in _points.points)
                    mapPin(
                      LatLng(p.report.latitude, p.report.longitude),
                      color: statusColor(p.report.status),
                      icon: Icons.storefront,
                      onTap: () => _showPoint(p),
                    ),
                  if (me != null)
                    mapPin(me, color: AppColors.secondary, icon: Icons.person),
                ],
              ),
              PositionedDirectional(
                bottom: AppSpacing.md,
                start: AppSpacing.md,
                end: AppSpacing.md,
                child: SafeArea(
                  top: false,
                  child: ContentWidth(
                    maxWidth: 520,
                    child: _Legend(
                      count: _points.points.length,
                      hasMe: me != null,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPoint(MapPoint point) => showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconTile(
                  icon: Icons.storefront_outlined,
                  color: statusColor(point.report.status),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(point.visit.title, style: AppTypography.titleMedium),
                      Text(
                        'محضر رقم ${point.report.id}  ·  '
                        '${formatDate(point.report.time)}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(point.report.status),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheet);
                openReport(context, widget.session, point.visit);
              },
              icon: const Icon(Icons.description_outlined),
              label: const Text('فتح المحضر'),
            ),
          ],
        ),
      ),
    ),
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
          child: Text('مواقع المحاضر: $count', style: AppTypography.titleSmall),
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
