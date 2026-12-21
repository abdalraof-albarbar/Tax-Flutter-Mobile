import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/location_controller.dart';
import '../controllers/visit_controller.dart';
import '../services/location_service.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/state_views.dart';

/// Reads a fresh GPS position and creates the report of the visit with it.
/// Returns true to the previous screen when the report was created.
class StartInspectionScreen extends StatefulWidget {
  const StartInspectionScreen({
    super.key,
    required this.controller,
    required this.location,
  });
  final VisitController controller;
  final LocationController location;

  @override
  State<StartInspectionScreen> createState() => _StartInspectionScreenState();
}

class _StartInspectionScreenState extends State<StartInspectionScreen> {
  LocationController get loc => widget.location;
  VisitController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    loc.locate();
  }

  Future<void> _create(GpsFix fix) async {
    final ok = await confirmAction(
      context,
      title: 'بدء المعاينة',
      message:
          'سيُنشأ محضر لـ "${c.visit.title}" بموقعك الحالي '
          '(بدقة ${fix.accuracy.round()} م). هل تريد المتابعة؟',
      confirmLabel: 'إنشاء المحضر',
    );
    if (!ok || !mounted) return;
    // A reading may have aged while the dialog was open.
    final problem = loc.problemWith(fix);
    if (problem != null) {
      showMessage(context, problem);
      return;
    }
    if (await c.startInspection(fix) && mounted) {
      showMessage(context, 'تم إنشاء المحضر بنجاح.');
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([loc, c]),
    builder: (context, _) {
      final fix = loc.fix;
      final problem = fix == null ? null : loc.problemWith(fix);
      return Scaffold(
        appBar: AppBar(title: const Text('بدء المعاينة')),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.page),
          children: [
            Text(
              c.visit.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'تحقق من موقعك قبل إنشاء المحضر.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSizes.gap),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radius),
              child: SizedBox(height: 240, child: _map(fix)),
            ),
            const SizedBox(height: AppSizes.gap),
            if (fix != null) _fixCard(fix),
            if (loc.error != null) ...[
              const SizedBox(height: AppSizes.gap),
              InfoBanner(
                text: loc.error!,
                color: AppColors.danger,
                icon: Icons.gps_off,
              ),
              if (!loc.isReady && loc.readiness != null)
                TextButton(
                  onPressed: loc.openSettings,
                  child: const Text('فتح إعدادات الموقع'),
                ),
            ],
            if (problem != null) ...[
              const SizedBox(height: AppSizes.gap),
              InfoBanner(
                text: problem,
                color: AppColors.warning,
                icon: Icons.warning_amber_rounded,
              ),
            ],
            if (c.error != null) ...[
              const SizedBox(height: AppSizes.gap),
              InfoBanner(
                text: c.error!,
                color: AppColors.danger,
                icon: Icons.error_outline,
              ),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: loc.locating || c.busy ? null : loc.locate,
                    icon: const Icon(Icons.my_location),
                    label: const Text('تحديث الموقع'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed:
                        fix != null &&
                            problem == null &&
                            !loc.locating &&
                            !c.busy
                        ? () => _create(fix)
                        : null,
                    child: c.busy
                        ? const ButtonSpinner()
                        : const Text('إنشاء المحضر'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _map(GpsFix? fix) {
    if (loc.locating) {
      return const ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: MessageView(
            icon: Icons.satellite_alt_outlined,
            title: 'جارٍ تحديد موقعك...',
          ),
        ),
      );
    }
    if (fix == null) {
      return const ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: MessageView(
            icon: Icons.location_disabled,
            title: 'لم يُحدد الموقع بعد',
            color: AppColors.textMuted,
          ),
        ),
      );
    }
    final point = LatLng(fix.latitude, fix.longitude);
    return AppMap(
      key: ValueKey(fix.time),
      center: point,
      markers: [mapPin(point, color: AppColors.primary, icon: Icons.person)],
      circles: [meterCircle(point, fix.accuracy, AppColors.primary)],
    );
  }

  Widget _fixCard(GpsFix fix) {
    final good = fix.accuracy <= LocationService.maxAccuracyMeters;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          InfoRow(
            icon: Icons.gps_fixed,
            label: 'دقة الموقع',
            value:
                '${formatDistance(fix.accuracy)} '
                '(المسموح ${LocationService.maxAccuracyMeters.round()} م)',
          ),
          InfoRow(
            icon: Icons.schedule,
            label: 'وقت القراءة',
            value: formatDateTime(fix.time),
          ),
          InfoRow(
            icon: Icons.pin_drop_outlined,
            label: 'الإحداثيات',
            value:
                '${fix.latitude.toStringAsFixed(6)}, '
                '${fix.longitude.toStringAsFixed(6)}',
            ltr: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  good ? Icons.check_circle : Icons.error_outline,
                  size: 18,
                  color: good ? AppColors.success : AppColors.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  good ? 'الدقة مقبولة' : 'الدقة غير كافية',
                  style: TextStyle(
                    color: good ? AppColors.success : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
