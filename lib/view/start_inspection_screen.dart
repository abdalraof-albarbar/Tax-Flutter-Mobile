import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/location_controller.dart';
import '../controllers/visit_controller.dart';
import '../services/location_service.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/app_map.dart';
import 'widgets/common.dart';
import 'widgets/layout.dart';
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
    // After the first frame: locate() notifies listeners (the GPS pill on
    // the home screen), which must not happen while widgets are building.
    WidgetsBinding.instance.addPostFrameCallback((_) => loc.locate());
  }

  Future<void> _create(GpsFix fix) async {
    final ok = await confirmAction(
      context,
      title: 'إنشاء المحضر',
      message:
          'سيُنشأ محضر لـ "${c.visit.title}" بموقعك الحالي '
          '(بدقة ${fix.accuracy.round()} م).',
      confirmLabel: 'إنشاء المحضر',
      icon: Icons.note_add_outlined,
    );
    if (!ok || !mounted) return;
    // A reading may have aged while the dialog was open.
    final problem = loc.problemWith(fix);
    if (problem != null) {
      showMessage(context, problem, kind: MessageKind.error);
      return;
    }
    if (await c.startInspection(fix) && mounted) {
      showMessage(context, 'تم إنشاء المحضر بنجاح.', kind: MessageKind.success);
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([loc, c]),
    builder: (context, _) {
      final fix = loc.fix;
      final problem = fix == null ? null : loc.problemWith(fix);
      final canCreate =
          fix != null && problem == null && !loc.locating && !c.busy;
      return Scaffold(
        appBar: AppBar(title: const Text('بدء المعاينة')),
        body: ListView(
          padding: pagePadding(context, top: AppSpacing.xs),
          children: [
            Text(c.visit.title, style: AppTypography.titleLarge),
            const Text(
              'تحقق من موقعك قبل إنشاء المحضر.',
              style: AppTypography.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadius.card,
              child: SizedBox(
                height: 260,
                child: FadeSwitcher(
                  switchKey: loc.locating ? 'locating' : fix?.time ?? 'none',
                  child: _map(fix),
                ),
              ),
            ),
            if (fix != null && !loc.locating) ...[
              const SizedBox(height: AppSpacing.md),
              _checks(fix),
            ],
            if (loc.error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                text: loc.error!,
                color: AppColors.danger,
                icon: Icons.gps_off_rounded,
                actionLabel: !loc.isReady && loc.readiness != null
                    ? 'الإعدادات'
                    : null,
                onAction: loc.openSettings,
              ),
            ],
            if (problem != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                text: problem,
                color: AppColors.warning,
                icon: Icons.warning_amber_rounded,
              ),
            ],
            if (c.error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                text: c.error!,
                color: AppColors.danger,
                icon: Icons.error_outline_rounded,
              ),
            ],
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: loc.locating || c.busy ? null : loc.locate,
                  icon: loc.locating
                      ? const ButtonSpinner(color: AppColors.primary)
                      : const Icon(Icons.my_location_rounded),
                  label: const Text('تحديث الموقع'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: canCreate ? () => _create(fix) : null,
                  child: c.busy
                      ? const ButtonSpinner()
                      : const Text('إنشاء المحضر'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _map(GpsFix? fix) {
    if (loc.locating || fix == null) {
      return ColoredBox(
        color: AppColors.surface,
        child: Center(
          child: loc.locating
              ? const Pulse(
                  child: MessageView(
                    icon: Icons.satellite_alt_outlined,
                    title: 'جارٍ تحديد موقعك...',
                    text: 'قد يستغرق ذلك بضع ثوانٍ في الأماكن المغلقة.',
                    compact: true,
                  ),
                )
              : const MessageView(
                  icon: Icons.location_disabled_outlined,
                  title: 'لم يُحدد الموقع بعد',
                  color: AppColors.textMuted,
                  compact: true,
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

  /// The three rules a reading must pass, shown one by one.
  Widget _checks(GpsFix fix) {
    final max = LocationService.maxAccuracyMeters.round();
    final age = DateTime.now().difference(fix.time);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Check(
            ok: fix.accuracy <= LocationService.maxAccuracyMeters,
            title: 'دقة الموقع ${formatDistance(fix.accuracy)}',
            detail: 'المسموح $max م أو أقل',
          ),
          _Check(
            ok: age <= LocationController.maxFixAge,
            title: 'قراءة حديثة',
            detail: 'وقت القراءة ${formatTime(fix.time)}',
          ),
          _Check(
            ok: !fix.isMocked,
            title: 'موقع حقيقي',
            detail: fix.isMocked
                ? 'تم اكتشاف تطبيق موقع وهمي'
                : 'لم يُكتشف تطبيق موقع وهمي',
          ),
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Text(
              '${fix.latitude.toStringAsFixed(6)}, '
              '${fix.longitude.toStringAsFixed(6)}',
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.ok, required this.title, required this.detail});
  final bool ok;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.success : AppColors.warning;
    return Semantics(
      label: '$title: ${ok ? 'مقبول' : 'غير مقبول'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(
              ok ? Icons.check_circle_rounded : Icons.error_rounded,
              color: color,
              size: AppIconSize.lg,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSmall),
                  Text(detail, style: AppTypography.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
