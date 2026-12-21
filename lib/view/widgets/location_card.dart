import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../theme.dart';

/// Shows whether GPS and the location permission are ready. A report can
/// only be created with the inspector's location.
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
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.tint(color),
                shape: BoxShape.circle,
              ),
              child: Icon(
                ready ? Icons.gps_fixed : Icons.gps_off,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'جاهزية الموقع',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location.readinessText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: unknown ? AppColors.text : color,
                    ),
                  ),
                  if (!ready && !unknown)
                    const Text(
                      'الموقع مطلوب لبدء المعاينة وإنشاء المحضر.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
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
