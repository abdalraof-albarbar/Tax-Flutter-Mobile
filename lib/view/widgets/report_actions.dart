import 'package:material_ui/material_ui.dart';

import '../../controllers/visit_controller.dart';
import '../../models/visit.dart';
import '../theme.dart';
import 'common.dart';
import 'layout.dart';
import 'state_views.dart';

/// The last step of a report: send it to the supervisor, or open it again
/// after the supervisor returned it.
class ReportActions extends StatelessWidget {
  const ReportActions({super.key, required this.controller});
  final VisitController controller;

  static bool isNeeded(VisitController c) =>
      c.canEdit || (c.report != null && c.visit.isReturned);

  VisitController get c => controller;

  @override
  Widget build(BuildContext context) {
    if (c.visit.isReturned) {
      return BottomActionBar(child: _reopenButton(context));
    }
    return BottomActionBar(
      note: c.sendProblem == null ? null : Text(c.sendProblem!),
      child: _sendButton(context),
    );
  }

  Widget _sendButton(BuildContext context) => FilledButton.icon(
    onPressed: _isWaiting || c.sendProblem != null
        ? null
        : () => _confirmAndSend(context),
    icon: c.busy ? const ButtonSpinner() : const Icon(Icons.send_rounded),
    label: const Text('إرسال للمراجعة'),
  );

  Widget _reopenButton(BuildContext context) => FilledButton.icon(
    onPressed: _isWaiting ? null : () => _reopen(context),
    icon: c.busy ? const ButtonSpinner() : const Icon(Icons.edit_document),
    label: const Text('تصحيح المحضر'),
  );

  bool get _isWaiting => c.busy || c.loading;

  Future<void> _confirmAndSend(BuildContext context) async {
    final hasPhotos = c.report!.photos.isNotEmpty;
    final confirmed = await confirmAction(
      context,
      title: 'إرسال للمراجعة',
      message: hasPhotos
          ? 'بعد الإرسال لا يمكنك إضافة صور أو مستندات.'
          : 'لا توجد صور في هذا المحضر. '
                'بعد الإرسال لا يمكنك إضافة صور أو مستندات.',
      confirmLabel: 'إرسال',
      icon: Icons.send_rounded,
      color: hasPhotos ? AppColors.primary : AppColors.warning,
    );
    if (!confirmed) return;
    final sent = await c.sendForReview();
    if (context.mounted) _tell(context, sent, 'أُرسل المحضر للمراجعة.');
  }

  Future<void> _reopen(BuildContext context) async {
    final opened = await c.reopen();
    if (context.mounted) _tell(context, opened, 'يمكنك الآن تصحيح المحضر.');
  }

  void _tell(BuildContext context, bool isDone, String success) {
    // Files added while the question was open also stop the sending.
    final text = isDone ? success : c.sendProblem ?? c.error;
    if (text == null) return;
    showMessage(
      context,
      text,
      kind: isDone ? MessageKind.success : MessageKind.error,
    );
  }
}

/// What the supervisor asked to fix. It stays while the report is being fixed.
class RejectionBanner extends StatelessWidget {
  const RejectionBanner({super.key, required this.visit});
  final Visit visit;

  static bool isNeeded(Visit visit) =>
      visit.rejectionReason != null && (visit.isReturned || visit.isStarted);

  @override
  Widget build(BuildContext context) => InfoBanner(
    title: 'سبب إرجاع المحضر',
    text: visit.rejectionReason!,
    color: AppColors.danger,
    icon: Icons.assignment_return_outlined,
  );
}
