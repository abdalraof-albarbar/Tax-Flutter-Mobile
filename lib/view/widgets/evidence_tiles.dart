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
  });
  final Future<Uint8List> Function() load;
  final VoidCallback? onTap;
  final BoxFit fit;

  @override
  State<AuthImage> createState() => _AuthImageState();
}

class _AuthImageState extends State<AuthImage> {
  late Future<Uint8List> _bytes = widget.load();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: GestureDetector(
      onTap: widget.onTap,
      child: FutureBuilder<Uint8List>(
        future: _bytes,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(snapshot.data!, fit: widget.fit);
          }
          return Container(
            color: const Color(0xFFEDF1F5),
            alignment: Alignment.center,
            child: snapshot.hasError
                ? IconButton(
                    tooltip: 'إعادة التحميل',
                    icon: const Icon(Icons.refresh, color: AppColors.danger),
                    onPressed: () => setState(() => _bytes = widget.load()),
                  )
                : const Icon(Icons.image_outlined, color: AppColors.textMuted),
          );
        },
      ),
    ),
  );
}

/// A saved document in the report.
class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.icon,
    required this.color,
    required this.name,
    this.detail,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final Color color;
  final String name;
  final String? detail;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: cardDecoration(),
    child: ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.tint(color),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.end,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: detail == null
          ? null
          : Text(
              detail!,
              style: TextStyle(
                fontSize: 12,
                color: color == AppColors.danger && trailing != null
                    ? AppColors.danger
                    : AppColors.textMuted,
              ),
            ),
      trailing: trailing,
    ),
  );
}

/// A file being uploaded, or one that failed with retry and remove actions.
class UploadTile extends StatelessWidget {
  const UploadTile({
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
      return FileTile(
        icon: Icons.cloud_upload_outlined,
        color: AppColors.info,
        name: upload.name,
        detail: 'جارٍ الرفع...',
        trailing: const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return FileTile(
      icon: Icons.error_outline,
      color: AppColors.danger,
      name: upload.name,
      detail: upload.error ?? 'فشل الرفع',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'إعادة المحاولة',
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: onRetry,
          ),
          IconButton(
            tooltip: 'إزالة',
            icon: const Icon(Icons.close, color: AppColors.textMuted),
            onPressed: onDiscard,
          ),
        ],
      ),
    );
  }
}
