import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum AppButtonKind { primary, secondary, danger }

/// The one button of the app: a filled main action, a white second choice or
/// a red action. While [loading] it keeps its color and shows a spinner.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = AppButtonKind.primary,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonKind kind;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final action = loading ? null : onPressed;
    final text = Text(label, textAlign: TextAlign.center);
    if (kind == AppButtonKind.secondary) {
      return OutlinedButton.icon(
        onPressed: action,
        icon: _icon(AppColors.primary),
        label: text,
      );
    }
    final color = kind == AppButtonKind.danger
        ? AppColors.danger
        : AppColors.primary;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: loading ? color : null,
        disabledForegroundColor: loading ? Colors.white : null,
      ),
      onPressed: action,
      icon: _icon(Colors.white),
      label: text,
    );
  }

  Widget? _icon(Color spinner) {
    if (loading) return ButtonSpinner(color: spinner);
    return icon == null ? null : Icon(icon, size: 22);
  }
}

/// Spinner inside a button while the request runs.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key, this.color = Colors.white});
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
  );
}
