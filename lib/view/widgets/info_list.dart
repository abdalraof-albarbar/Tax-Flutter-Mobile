import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';

/// A white card of [InfoRow]s with lines between them, and an optional
/// [header] that fills the top of the card.
class InfoList extends StatelessWidget {
  const InfoList(this.rows, {super.key, this.header});
  final List<InfoRow> rows;
  final Widget? header;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    borderColor: header == null ? null : AppColors.primary,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        for (final (i, row) in rows.indexed) ...[
          if (i > 0)
            const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
          row,
        ],
      ],
    ),
  );
}

/// Label on one side and value on the other, with an optional icon.
class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    super.key,
    this.icon,
    this.ltr = false,
  });
  final String label;
  final String value;
  final IconData? icon;

  /// Numbers and codes read left to right.
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppIconSize.lg, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(label, style: AppTypography.bodyMuted),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            value,
            // The far side of the row, whichever way the value reads.
            textAlign: ltr ? TextAlign.start : TextAlign.end,
            textDirection: ltr ? TextDirection.ltr : null,
            // The line height of the label, so both sit on one line.
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
