import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../../services/location_service.dart';
import '../theme.dart';

/// Whether GPS and the location permission are ready, as a card row.
/// A report can only be created with the inspector's location.
class LocationCard extends StatelessWidget {
  const LocationCard({super.key, required this.location});
  final LocationController location;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: location,
    builder: (context, _) {
      final ready = location.isReady;
      final unknown = location.readiness == null;
      final color = unknown
          ? AppColors.textMuted
          : ready
          ? AppColors.success
          : AppColors.warning;
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.tint(color),
                shape: BoxShape.circle,
              ),
              child: Icon(
                ready ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                color: color,
                size: AppIconSize.md,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الموقع (GPS)', style: AppTypography.titleSmall),
                  Text(
                    unknown && location.error != null
                        ? location.error!
                        : location.readinessText,
                    style: AppTypography.caption.copyWith(
                      color: unknown ? null : color,
                    ),
                  ),
                ],
              ),
            ),
            if (!ready && !unknown)
              TextButton(
                onPressed: location.checking ? null : location.openSettings,
                child: const Text('تفعيل'),
              ),
          ],
        ),
      );
    },
  );
}

/// GPS state in a small pill. Tapping it fixes the problem when it can.
class LocationPill extends StatelessWidget {
  const LocationPill({super.key, required this.location});
  final LocationController location;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: location,
    builder: (context, _) {
      final r = location.readiness;
      final (text, color) = switch (r) {
        LocationReadiness.ready => ('الموقع جاهز', AppColors.accent),
        null when location.error != null => (
          'تعذر فحص الموقع',
          AppColors.warning,
        ),
        null => ('جارٍ فحص الموقع', AppColors.onDarkMuted),
        _ => ('الموقع غير مفعّل', AppColors.warning),
      };
      final fixable = r != null && r != LocationReadiness.ready;
      return Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: fixable ? location.openSettings : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  r == LocationReadiness.ready
                      ? Icons.gps_fixed
                      : Icons.gps_not_fixed,
                  size: 14,
                  color: color,
                ),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: AppTypography.labelSmall.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
