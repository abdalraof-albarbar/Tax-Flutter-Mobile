import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Section heading with an optional action on the other side ("عرض الكل").
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.actionIcon,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      top: AppSpacing.xs,
      bottom: AppSpacing.xs,
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTypography.titleMedium),
          ),
        ),
        if (action != null && actionIcon == null)
          TextButton(onPressed: onAction, child: Text(action!)),
        if (action != null && actionIcon != null)
          TextButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon, size: AppIconSize.md),
            label: Text(action!),
          ),
      ],
    ),
  );
}

/// White card for every content block. When tappable it shrinks slightly
/// while pressed, so the tap is felt.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed ? 0.985 : 1,
    duration: AppMotion.of(context, AppMotion.fast),
    curve: AppMotion.curve,
    child: Material(
      color: widget.color ?? AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: widget.borderColor ?? AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: widget.onTap == null
            ? null
            : (on) => setState(() => _pressed = on),
        child: Padding(
          padding: widget.padding ?? const EdgeInsets.all(AppSpacing.md),
          child: widget.child,
        ),
      ),
    ),
  );
}

/// One label and value in a [FieldGrid].
class Field {
  const Field(this.label, this.value, {this.ltr = false, this.wide = false});
  final String label;
  final String value;

  /// Numbers and codes read left to right.
  final bool ltr;

  /// Takes the full row instead of half.
  final bool wide;
}

/// Label-over-value pairs in two columns: compact and easy to scan.
class FieldGrid extends StatelessWidget {
  const FieldGrid(this.fields, {super.key});
  final List<Field> fields;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpacing.md;
      final half = (box.maxWidth - gap) / 2;
      return Wrap(
        spacing: gap,
        runSpacing: AppSpacing.md,
        children: [
          for (final f in fields)
            SizedBox(
              width: f.wide ? box.maxWidth : half,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.label, style: AppTypography.caption),
                  const SizedBox(height: 2),
                  Text(
                    f.value,
                    textDirection: f.ltr ? TextDirection.ltr : null,
                    textAlign: TextAlign.start,
                    style: AppTypography.titleSmall,
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Icon, label and value on one line: for settings-style lists.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: Row(
      children: [
        Icon(icon, size: AppIconSize.md, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Text(label, style: AppTypography.bodyMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            textDirection: ltr ? TextDirection.ltr : null,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Rounded square with an icon on a light tint.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.color = AppColors.primary,
    this.size = 44,
  });
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.tint(color),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}

/// Asks "are you sure?" before an action that changes data on the server.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  IconData icon = Icons.help_outline_rounded,
  Color color = AppColors.primary,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: IconTile(icon: icon, color: color, size: 52),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: color),
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}

enum MessageKind { info, success, error }

/// A short message at the bottom of the screen.
void showMessage(
  BuildContext context,
  String text, {
  MessageKind kind = MessageKind.info,
}) {
  final (icon, color) = switch (kind) {
    MessageKind.success => (Icons.check_circle_rounded, AppColors.accent),
    MessageKind.error => (Icons.error_rounded, const Color(0xFFFCA5A5)),
    MessageKind.info => (Icons.info_rounded, AppColors.onDarkMuted),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: AppIconSize.md),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}

/// Spinner inside a button while the request runs.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key, this.color = Colors.white});
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
  );
}
