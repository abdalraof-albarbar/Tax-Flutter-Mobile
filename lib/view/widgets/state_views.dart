import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_button.dart';
import 'common.dart';

/// Placeholder cards shown while the first data loads, shaped like the
/// visit cards that replace them.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.height = 124});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'جارٍ التحميل',
    child: Pulse(
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Container(
              height: height,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 88, height: 24),
                      SkeletonBox(width: 56, height: 12),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const SkeletonBox(width: 190, height: 14),
                  const SizedBox(height: AppSpacing.xs),
                  const SkeletonBox(width: 130, height: 10),
                  // The button of the next task.
                  if (height > 180) ...[
                    const Spacer(),
                    const SkeletonBox(width: double.infinity, height: 52),
                  ],
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, required this.width, required this.height});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
  );
}

/// Slowly fades its child in and out (loading placeholders). Still when
/// the phone asks for reduced motion.
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _c, child: widget.child);
}

/// Centered icon, title and text, with an optional button.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.color = AppColors.primary,
    this.actionLabel,
    this.actionIcon = Icons.refresh_rounded,
    this.onAction,
    this.compact = false,
  });
  final IconData icon;
  final String title;
  final String? text;
  final Color color;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  /// Smaller version for tight boxes (a map placeholder, a sheet).
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: compact ? AppSpacing.sm : AppSpacing.xxxl,
      horizontal: AppSpacing.xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconTile(icon: icon, color: color, size: compact ? 44 : 72),
        SizedBox(height: compact ? AppSpacing.xs : AppSpacing.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: compact ? AppTypography.titleSmall : AppTypography.titleLarge,
        ),
        if (text != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            text!,
            textAlign: TextAlign.center,
            maxLines: compact ? 2 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
            style: compact ? AppTypography.caption : AppTypography.bodyMuted,
          ),
        ],
        if (actionLabel != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: actionLabel!,
            icon: actionIcon,
            kind: AppButtonKind.secondary,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.text, this.icon});
  final String title;
  final String? text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: icon ?? Icons.inbox_outlined,
    title: title,
    text: text,
    color: AppColors.textMuted,
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.cloud_off_rounded,
    title: 'تعذر تحميل البيانات',
    text: message,
    color: AppColors.danger,
    actionLabel: 'إعادة المحاولة',
    onAction: onRetry,
  );
}

/// A colored note inside a page (warning, error, hint), with an optional
/// action such as "تفعيل".
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.color = AppColors.info,
    this.icon = Icons.info_outline_rounded,
    this.title,
    this.actionLabel,
    this.onAction,
  });
  final String text;
  final Color color;
  final IconData icon;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    // The button brings its own space above and under it.
    padding: EdgeInsetsDirectional.fromSTEB(
      AppSpacing.sm,
      actionLabel == null ? AppSpacing.sm : AppSpacing.xxs,
      AppSpacing.xs,
      actionLabel == null ? AppSpacing.sm : AppSpacing.xxs,
    ),
    decoration: BoxDecoration(
      color: AppColors.tintOnWhite(color),
      borderRadius: AppRadius.control,
      border: Border.all(color: color.withValues(alpha: 0.18)),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: actionLabel == null ? 0 : AppSpacing.xs,
              end: AppSpacing.xs,
              bottom: actionLabel == null ? 0 : AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: AppTypography.titleSmall.copyWith(color: color),
                  ),
                Text(
                  text,
                  style: AppTypography.body.copyWith(
                    color: title == null ? color : AppColors.text,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: color,
              minimumSize: const Size(44, 36),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),
            child: Text(actionLabel!),
          ),
      ],
    ),
  );
}
