import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

void showInspectorProfile(BuildContext context, User user) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'حساب المفتش',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          _ProfileRow(label: 'الاسم', value: user.name),
          _ProfileRow(label: 'البريد الإلكتروني', value: user.email, ltr: true),
          _ProfileRow(
            label: 'رقم المستخدم',
            value: user.id.toString(),
            ltr: true,
          ),
          _ProfileRow(
            label: 'الحالة',
            value: user.isActive ? 'مفعّل' : 'غير مفعّل',
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF5A6B63)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
