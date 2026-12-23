import 'package:material_ui/material_ui.dart';

import '../../models/visit.dart';
import '../theme.dart';

/// The steps of a visit, so the inspector sees where it stands:
/// start the visit, fill the report, the supervisor's review.
class WorkflowSteps extends StatelessWidget {
  const WorkflowSteps({super.key, required this.visit});
  final Visit visit;

  static const _labels = ['بدء الزيارة', 'تعبئة المحضر', 'المراجعة'];

  /// Index of the current step; 3 when every step is done.
  int get _current => switch (visit.status) {
    VisitStatus.submitted => 3,
    VisitStatus.reviewRequested => 2,
    VisitStatus.started || VisitStatus.notCorrect => 1,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return Semantics(
      label: current == 3
          ? 'اكتملت جميع خطوات الزيارة'
          : 'الخطوة الحالية: ${_labels[current]}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _labels.length; i++)
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _line(i <= current, hidden: i == 0)),
                      _dot(context, i, current),
                      Expanded(
                        child: _line(
                          i < current,
                          hidden: i == _labels.length - 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _labels[i],
                    textAlign: TextAlign.center,
                    style: AppTypography.labelSmall.copyWith(
                      color: i <= current
                          ? AppColors.text
                          : AppColors.textMuted,
                      fontWeight: i == current
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _line(bool done, {bool hidden = false}) => Container(
    height: 2,
    color: hidden
        ? Colors.transparent
        : done
        ? AppColors.primary
        : AppColors.border,
  );

  Widget _dot(BuildContext context, int i, int current) {
    final done = i < current;
    final active = i == current;
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.normal),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? AppColors.primary
            : active
            ? AppColors.tint(AppColors.primary)
            : AppColors.surface,
        border: Border.all(
          color: done || active ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
          : Text(
              '${i + 1}',
              style: AppTypography.labelSmall.copyWith(
                color: active ? AppColors.primary : AppColors.textMuted,
              ),
            ),
    );
  }
}
