import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_button.dart';

/// Section heading with an optional [count] and an optional action on the
/// other side ("عرض الكل").
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.count,
    this.action,
    this.onAction,
  });
  final String title;
  final int? count;
  final String? action;
  final VoidCallback? onAction;

  @override
  // The same height with or without an action, so titles side by side align.
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (count != null)
                    TextSpan(
                      text: '  $count',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                ],
              ),
              style: AppTypography.titleMedium,
            ),
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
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
    child: DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.card,
      ),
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
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}

/// The arrow at the end of a row that opens something.
class ForwardIcon extends StatelessWidget {
  const ForwardIcon({super.key});

  @override
  Widget build(BuildContext context) => const Icon(
    Icons.chevron_right_rounded, // Mirrored in RTL: "forward".
    color: AppColors.textMuted,
    size: AppIconSize.lg,
  );
}

/// Asks "are you sure?" before an action that changes data on the server.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  IconData icon = Icons.help_outline_rounded,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Center(
        heightFactor: 1,
        child: IconTile(
          icon: icon,
          color: danger ? AppColors.danger : AppColors.primary,
          size: 56,
        ),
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
              child: AppButton(
                label: 'إلغاء',
                kind: AppButtonKind.secondary,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(
                label: confirmLabel,
                kind: danger ? AppButtonKind.danger : AppButtonKind.primary,
                onPressed: () => Navigator.pop(context, true),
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
    MessageKind.success => (
      Icons.check_circle_rounded,
      const Color(0xFF7DD3B0),
    ),
    MessageKind.error => (Icons.error_rounded, const Color(0xFFFCA5A5)),
    MessageKind.info => (Icons.info_rounded, AppColors.onDarkMuted),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: AppIconSize.lg),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}
