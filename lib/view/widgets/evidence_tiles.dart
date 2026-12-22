import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../controllers/visit_controller.dart';
import '../theme.dart';

/// An image that is downloaded with the inspector's token (the files are
/// private on the server, so a plain network image cannot open them).
class AuthImage extends StatefulWidget {
  const AuthImage({
    super.key,
    required this.load,
    this.onTap,
    this.fit = BoxFit.cover,
    this.thumbnail = false,
    this.background = AppColors.surfaceMuted,
  });
  final Future<Uint8List> Function() load;
  final VoidCallback? onTap;
  final BoxFit fit;
  final Color background;

  /// Decodes a small copy: a grid of full-size photos would use a lot of
  /// memory on mid-range phones.
  final bool thumbnail;

  @override
  State<AuthImage> createState() => _AuthImageState();
}

class _AuthImageState extends State<AuthImage> {
  late Future<Uint8List> _bytes = widget.load();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.card,
    child: Material(
      color: widget.background,
      child: InkWell(
        onTap: widget.onTap,
        child: FutureBuilder<Uint8List>(
          future: _bytes,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Image.memory(
                snapshot.data!,
                fit: widget.fit,
                cacheWidth: widget.thumbnail ? 360 : null,
                width: double.infinity,
                height: double.infinity,
                semanticLabel: 'صورة مرفقة',
                frameBuilder: (context, child, frame, sync) => sync
                    ? child
                    : AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: AppMotion.of(context, AppMotion.normal),
                        child: child,
                      ),
              );
            }
            return Center(
              child: snapshot.hasError
                  ? IconButton(
                      tooltip: 'إعادة التحميل',
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.danger,
                      ),
                      onPressed: () => setState(() => _bytes = widget.load()),
                    )
                  : const Icon(
                      Icons.image_outlined,
                      color: AppColors.textMuted,
                    ),
            );
          },
        ),
      ),
    ),
  );
}

/// The "add photo" square at the end of the photo grid.
class AddTile extends StatelessWidget {
  const AddTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: AppColors.tint(AppColors.primary),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A row in a list of files (inside a card).
class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.icon,
    required this.color,
    required this.name,
    this.detail,
    this.detailColor,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final Color color;
  final String name;
  final String? detail;
  final Color? detailColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    shape: const RoundedRectangleBorder(),
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.tint(color),
        borderRadius: BorderRadius.circular(AppRadius.sm + 2),
      ),
      child: Icon(icon, color: color, size: AppIconSize.md + 2),
    ),
    title: Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.end,
    ),
    subtitle: detail == null
        ? null
        : Text(detail!, style: TextStyle(color: detailColor)),
    trailing: trailing,
  );
}

/// A file being uploaded, or one that failed with retry and remove actions.
class UploadRow extends StatelessWidget {
  const UploadRow({
    super.key,
    required this.upload,
    required this.onRetry,
    required this.onDiscard,
  });
  final PendingUpload upload;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    if (!upload.failed) {
      return FileRow(
        icon: upload.isPhoto
            ? Icons.image_outlined
            : Icons.cloud_upload_outlined,
        color: AppColors.info,
        name: upload.name,
        detail: 'جارٍ الرفع...',
        trailing: const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return FileRow(
      icon: Icons.error_outline_rounded,
      color: AppColors.danger,
      name: upload.name,
      detail: upload.error ?? 'فشل الرفع',
      detailColor: AppColors.danger,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'إعادة المحاولة',
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: onRetry,
          ),
          IconButton(
            tooltip: 'إزالة',
            icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
            onPressed: onDiscard,
          ),
        ],
      ),
    );
  }
}
