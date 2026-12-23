/// A photo or a document attached to a report. The file itself is private:
/// it is downloaded with the token, never by a public link.
class ReportFile {
  const ReportFile({
    required this.id,
    required this.isPhoto,
    required this.storedPath,
    this.createdAt,
  });

  final int id;
  final bool isPhoto;

  /// Server path such as `report_documents/abc.pdf` (not a link).
  final String storedPath;
  final DateTime? createdAt;

  String get fileName => storedPath.split('/').last;
  bool get isPdf => fileName.toLowerCase().endsWith('.pdf');

  factory ReportFile.photo(Map<String, dynamic> json) =>
      _parse(json, 'photo_id', 'photo_url', true);

  factory ReportFile.document(Map<String, dynamic> json) =>
      _parse(json, 'document_id', 'document_url', false);

  static ReportFile _parse(
    Map<String, dynamic> json,
    String idKey,
    String pathKey,
    bool isPhoto,
  ) {
    if (json[idKey] is! int || json[pathKey] is! String) {
      throw const FormatException('بيانات المرفق الواردة من الخادم غير صالحة.');
    }
    return ReportFile(
      id: json[idKey] as int,
      isPhoto: isPhoto,
      storedPath: json[pathKey] as String,
      createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
    );
  }
}

/// The full report of a visit, from `GET /visits/{visit}/report`.
class Report {
  const Report({
    required this.id,
    required this.visitId,
    required this.qrCode,
    required this.time,
    this.photos = const [],
    this.documents = const [],
  });

  final int id;
  final int visitId;
  final String qrCode;
  final DateTime time;
  final List<ReportFile> photos;
  final List<ReportFile> documents;

  factory Report.fromJson(Map<String, dynamic> json) {
    final time = DateTime.tryParse('${json['report_time']}');
    if (json['report_id'] is! int ||
        json['visit_id'] is! int ||
        json['qr_code'] is! String ||
        time == null) {
      throw const FormatException('بيانات المحضر الواردة من الخادم غير صالحة.');
    }
    return Report(
      id: json['report_id'] as int,
      visitId: json['visit_id'] as int,
      qrCode: json['qr_code'] as String,
      time: time.toLocal(),
      photos: _list(json['photos'], ReportFile.photo),
      documents: _list(json['documents'], ReportFile.document),
    );
  }

  static List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) f) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) f(Map<String, dynamic>.from(item)),
    ];
  }
}
