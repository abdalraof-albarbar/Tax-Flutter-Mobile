import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../theme.dart';

/// The name and color of a visit status, for lists, cards and filters.
/// New visits stand out with a solid badge; finished ones have an icon.
({String label, Color color, IconData? icon, bool solid}) visitStage(
  String status,
) => switch (status) {
  VisitStatus.assigned => (
    label: 'جديدة',
    color: AppColors.primary,
    icon: null,
    solid: true,
  ),
  VisitStatus.started => (
    label: 'قيد التنفيذ',
    color: AppColors.info,
    icon: null,
    solid: false,
  ),
  VisitStatus.reviewRequested => (
    label: 'بانتظار المراجعة',
    color: AppColors.warning,
    icon: null,
    solid: false,
  ),
  VisitStatus.notCorrect => (
    label: 'تحتاج تصحيح',
    color: AppColors.danger,
    icon: Icons.priority_high_rounded,
    solid: false,
  ),
  VisitStatus.submitted => (
    label: 'مكتملة',
    color: AppColors.success,
    icon: Icons.check_rounded,
    solid: false,
  ),
  VisitStatus.cancelled => (
    label: 'ملغية',
    color: AppColors.textMuted,
    icon: Icons.close_rounded,
    solid: false,
  ),
  // A status this version of the app does not know: show it as it is.
  _ => (label: status, color: AppColors.textMuted, icon: null, solid: false),
};

/// A small colored pill, such as "جديدة" or "بانتظار المراجعة".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.onDark = false});

  /// A value of [VisitStatus].
  final String status;

  /// On a navy surface the pill is white, so its color still reads.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final (:label, color: base, :icon, :solid) = visitStage(status);
    // White text on the full color, or colored text on a light tint.
    final filled = solid && !onDark;
    final c = filled ? Colors.white : base;
    return Semantics(
      label: 'الحالة: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 10, 4),
        decoration: BoxDecoration(
          color: filled ? base : AppColors.tintOnWhite(base),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: 14, color: c)
            else
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(color: c),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
