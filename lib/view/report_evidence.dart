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
        SectionTitle(
          'الصور (${report.photos.length})',
          action: c.canEdit ? 'إضافة صورة' : null,
          onAction: () => _pickPhotos(context),
        ),
        if (report.photos.isEmpty)
          const _None('لا توجد صور مرفقة.')
        else
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final photo in report.photos)
                AuthImage(
                  key: ValueKey('photo-${photo.id}'),
                  load: () => c.fileBytes(photo),
                  onTap: () => _view(context, photo),
                ),
            ],
          ),
        const SizedBox(height: 16),
        SectionTitle(
          'المستندات (${report.documents.length})',
          action: c.canEdit ? 'إضافة مستند' : null,
          onAction: () => _pickDocuments(context),
        ),
        if (report.documents.isEmpty)
          const _None('لا توجد مستندات مرفقة.')
        else
          for (final doc in report.documents)
            FileTile(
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
        for (final upload in c.uploads)
          UploadTile(
            upload: upload,
            onRetry: () => c.retry(upload),
            onDiscard: () => c.discard(upload),
          ),
      ],
    );
  }

  Future<void> _pickPhotos(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('التقاط صورة بالكاميرا'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من المعرض'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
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
            title: Text(file.fileName, style: const TextStyle(fontSize: 14)),
          ),
          body: Center(
            child: InteractiveViewer(
              child: AuthImage(
                load: () => c.fileBytes(file),
                fit: BoxFit.contain,
              ),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
  );
}
