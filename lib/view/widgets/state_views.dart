import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Grey placeholder cards shown while the first data loads.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.height = 92});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < count; i++)
        Container(
          height: height,
          margin: const EdgeInsets.only(bottom: AppSizes.gap),
          padding: const EdgeInsets.all(14),
          decoration: cardDecoration(),
          child: const Row(
            children: [
              SkeletonBox(width: 44, height: 44),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 160, height: 14),
                    SizedBox(height: 10),
                    SkeletonBox(width: 100, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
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
      color: const Color(0xFFEDF1F5),
      borderRadius: BorderRadius.circular(8),
    ),
  );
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
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? text;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.tint(color),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 34),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        if (text != null) ...[
          const SizedBox(height: 6),
          Text(
            text!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, height: 1.6),
          ),
        ],
        if (actionLabel != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.refresh, size: 20),
            label: Text(actionLabel!),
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
    icon: Icons.cloud_off_outlined,
    title: 'تعذر تحميل البيانات',
    text: message,
    color: AppColors.danger,
    actionLabel: 'إعادة المحاولة',
    onAction: onRetry,
  );
}

/// A colored note inside a page: warnings, errors, hints.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.color = AppColors.info,
    this.icon = Icons.info_outline,
  });
  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.tint(color),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, height: 1.5, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}
