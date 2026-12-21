import 'package:material_ui/material_ui.dart';

import '../controllers/visit_controller.dart';
import '../models/report.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/state_views.dart';

/// Bottom sheet to choose the violations found in the report.
Future<void> showViolationsSheet(
  BuildContext context,
  VisitController controller,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.85,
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

  Future<void> _save() async {
    if (await widget.controller.saveViolations(_selected.toList()) && mounted) {
      showMessage(context, 'تم حفظ المخالفات.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'المخالفات المرصودة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              'المحدد: ${_selected.length}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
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
                padding: EdgeInsets.all(16),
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
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final type in types)
                  CheckboxListTile(
                    value: _selected.contains(type.id),
                    title: Text(type.name),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onChanged: (on) => setState(
                      () => on == true
                          ? _selected.add(type.id)
                          : _selected.remove(type.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.controller.error != null) ...[
                  InfoBanner(
                    text: widget.controller.error!,
                    color: AppColors.danger,
                    icon: Icons.error_outline,
                  ),
                  const SizedBox(height: 8),
                ],
                FilledButton(
                  onPressed: widget.controller.busy ? null : _save,
                  child: widget.controller.busy
                      ? const ButtonSpinner()
                      : const Text('حفظ المخالفات'),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
