import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/visit_controller.dart';
import '../models/report.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/evidence_tiles.dart';

/// Photos and documents of a report, with picking and uploading.
class EvidenceSection extends StatelessWidget {
  const EvidenceSection({super.key, required this.controller});
  final VisitController controller;

  VisitController get c => controller;

  @override
  Widget build(BuildContext context) {
    final report = c.report!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: AppMotion.of(context, AppMotion.normal),
          curve: AppMotion.curve,
          child: c.uploads.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('قيد الرفع'),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final upload in c.uploads)
                              UploadRow(
                                upload: upload,
                                onRetry: () => c.retry(upload),
                                onDiscard: () => c.discard(upload),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        SectionTitle('الصور (${report.photos.length})'),
        if (report.photos.isEmpty && !c.canEdit)
          const _None('لا توجد صور مرفقة.')
        else
          LayoutBuilder(
            builder: (context, box) => GridView.count(
              crossAxisCount: (box.maxWidth / 120).floor().clamp(3, 6),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
              children: [
                for (final photo in report.photos)
                  AuthImage(
                    key: ValueKey('photo-${photo.id}'),
                    thumbnail: true,
                    load: () => c.fileBytes(photo),
                    onTap: () => _view(context, photo),
                  ),
                if (c.canEdit)
                  AddTile(
                    icon: Icons.add_a_photo_outlined,
                    label: 'إضافة صورة',
                    onTap: () => _pickPhotos(context),
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        SectionTitle('المستندات (${report.documents.length})'),
        if (report.documents.isEmpty && !c.canEdit)
          const _None('لا توجد مستندات مرفقة.')
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, doc) in report.documents.indexed) ...[
                  if (i > 0) const Divider(indent: 72),
                  FileRow(
                    icon: doc.isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                    color: doc.isPdf ? AppColors.danger : AppColors.info,
                    name: doc.fileName,
                    detail: doc.createdAt == null
                        ? null
                        : formatDateTime(doc.createdAt!),
                    onTap: () => _view(context, doc),
                  ),
                ],
                if (c.canEdit) ...[
                  if (report.documents.isNotEmpty) const Divider(),
                  ListTile(
                    onTap: () => _pickDocuments(context),
                    leading: const Icon(
                      Icons.upload_file_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'إضافة مستند (PDF أو صورة)',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    subtitle: const Text('الحد الأقصى 5 ميغابايت للملف'),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _pickPhotos(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text('إضافة صورة', style: AppTypography.titleLarge),
              ),
              _SourceOption(
                icon: Icons.photo_camera_outlined,
                title: 'التقاط صورة بالكاميرا',
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              const SizedBox(height: AppSpacing.xs),
              _SourceOption(
                icon: Icons.photo_library_outlined,
                title: 'اختيار من المعرض',
                subtitle: 'يمكن اختيار أكثر من صورة',
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null) return;
    final picker = ImagePicker();
    // Smaller JPEG files upload faster and stay under the 5 MB limit.
    final List<XFile> files;
    if (source == ImageSource.camera) {
      final shot = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        imageQuality: 80,
      );
      files = shot == null ? const [] : [shot];
    } else {
      files = await picker.pickMultiImage(maxWidth: 2048, imageQuality: 80);
    }
    final uploads = <PendingUpload>[];
    for (final file in files) {
      final problem = VisitController.fileProblem(
        file.name,
        await file.length(),
        isPhoto: true,
      );
      if (problem != null) {
        if (context.mounted) showMessage(context, problem);
        continue;
      }
      uploads.add(
        PendingUpload(path: file.path, name: file.name, isPhoto: true),
      );
    }
    if (uploads.isNotEmpty) await c.addFiles(uploads);
  }

  Future<void> _pickDocuments(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final uploads = <PendingUpload>[];
    for (final file in files) {
      final size = await file.length();
      final problem = size == null
          ? null
          : VisitController.fileProblem(file.name, size, isPhoto: false);
      if (problem != null || size == null || file.path == null) {
        if (context.mounted) {
          showMessage(context, problem ?? 'تعذر قراءة الملف ${file.name}.');
        }
        continue;
      }
      uploads.add(
        PendingUpload(path: file.path!, name: file.name, isPhoto: false),
      );
    }
    if (uploads.isNotEmpty) await c.addFiles(uploads);
  }

  void _view(BuildContext context, ReportFile file) {
    if (file.isPdf) {
      showMessage(
        context,
        'معاينة ملفات PDF غير متاحة داخل التطبيق حاليًا. الملف محفوظ في الخادم.',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(
              file.fileName,
              textDirection: TextDirection.ltr,
              style: AppTypography.titleSmall.copyWith(color: Colors.white),
            ),
          ),
          body: InteractiveViewer(
            child: AuthImage(
              load: () => c.fileBytes(file),
              fit: BoxFit.contain,
              background: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

class _None extends StatelessWidget {
  const _None(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.bodyMuted);
}

/// One choice in the "add photo" sheet.
class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Row(
      children: [
        IconTile(icon: icon),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleSmall),
              if (subtitle != null)
                Text(subtitle!, style: AppTypography.caption),
            ],
          ),
        ),
      ],
    ),
  );
}
