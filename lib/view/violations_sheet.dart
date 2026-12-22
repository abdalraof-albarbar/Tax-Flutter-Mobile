import 'package:material_ui/material_ui.dart';

import '../controllers/visit_controller.dart';
import '../models/report.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';

/// Bottom sheet to choose the violations found in the report.
Future<void> showViolationsSheet(
  BuildContext context,
  VisitController controller,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.88,
    child: _ViolationsSheet(controller: controller),
  ),
);

class _ViolationsSheet extends StatefulWidget {
  const _ViolationsSheet({required this.controller});
  final VisitController controller;

  @override
  State<_ViolationsSheet> createState() => _ViolationsSheetState();
}

class _ViolationsSheetState extends State<_ViolationsSheet> {
  late Future<List<ViolationType>> _types = widget.controller.violationTypes();
  late final Set<int> _selected = {
    for (final v in widget.controller.report!.violations) v.id,
  };
  String _query = '';

  Future<void> _save() async {
    if (await widget.controller.saveViolations(_selected.toList()) && mounted) {
      showMessage(context, 'تم حفظ المخالفات.', kind: MessageKind.success);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'المخالفات المرصودة',
                style: AppTypography.titleLarge,
              ),
            ),
            AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.fast),
              child: Text(
                'المحدد: ${_selected.length}',
                key: ValueKey(_selected.length),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Expanded(
        child: FutureBuilder<List<ViolationType>>(
          future: _types,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ErrorState(
                message: '${snapshot.error}',
                onRetry: () =>
                    setState(() => _types = widget.controller.violationTypes()),
              );
            }
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: SkeletonList(count: 5, height: 56),
              );
            }
            final types = snapshot.data!;
            if (types.isEmpty) {
              return const EmptyState(
                title: 'لا توجد أنواع مخالفات معرّفة',
                text: 'تضيفها الإدارة من لوحة التحكم.',
              );
            }
            return _list(types);
          },
        ),
      ),
      ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => BottomActionBar(
          note: widget.controller.error == null
              ? null
              : InfoBanner(
                  text: widget.controller.error!,
                  color: AppColors.danger,
                  icon: Icons.error_outline_rounded,
                ),
          child: FilledButton(
            onPressed: widget.controller.busy ? null : _save,
            child: widget.controller.busy
                ? const ButtonSpinner()
                : const Text('حفظ المخالفات'),
          ),
        ),
      ),
    ],
  );

  Widget _list(List<ViolationType> types) {
    final shown = _query.isEmpty
        ? types
        : types.where((t) => t.name.contains(_query)).toList();
    return Column(
      children: [
        if (types.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration: const InputDecoration(
                hintText: 'ابحث في أنواع المخالفات',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
        Expanded(
          child: shown.isEmpty
              ? const EmptyState(
                  title: 'لا توجد نتائج',
                  icon: Icons.search_off_rounded,
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: shown.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, i) => _row(shown[i]),
                ),
        ),
      ],
    );
  }

  Widget _row(ViolationType type) {
    final on = _selected.contains(type.id);
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      decoration: BoxDecoration(
        color: on ? AppColors.tint(AppColors.primary) : AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: on
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: CheckboxListTile(
          value: on,
          title: Text(type.name, style: AppTypography.body),
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.primary,
          onChanged: (value) => setState(
            () => value == true
                ? _selected.add(type.id)
                : _selected.remove(type.id),
          ),
        ),
      ),
    );
  }
}
