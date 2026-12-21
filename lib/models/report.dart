/// A violation type from `GET /violation-types`.
class ViolationType {
  const ViolationType({required this.id, required this.name});
  final int id;
  final String name;

  factory ViolationType.fromJson(Map<String, dynamic> json) {
    if (json['violation_type_id'] is! int || json['name'] is! String) {
      throw const FormatException(
        'بيانات المخالفة الواردة من الخادم غير صالحة.',
      );
    }
    return ViolationType(
      id: json['violation_type_id'] as int,
      name: json['name'] as String,
    );
  }
}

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
    required this.status,
    required this.qrCode,
    required this.time,
    required this.latitude,
    required this.longitude,
    this.photos = const [],
    this.documents = const [],
    this.violations = const [],
  });

  final int id;
  final int visitId;
  final String status;
  final String qrCode;
  final DateTime time;
  final double latitude;
  final double longitude;
  final List<ReportFile> photos;
  final List<ReportFile> documents;
  final List<ViolationType> violations;

  factory Report.fromJson(Map<String, dynamic> json) {
    final time = DateTime.tryParse('${json['report_time']}');
    final lat = _number(json['latitude']);
    final lng = _number(json['longitude']);
    if (json['report_id'] is! int ||
        json['visit_id'] is! int ||
        json['status'] is! String ||
        json['qr_code'] is! String ||
        time == null ||
        lat == null ||
        lng == null) {
      throw const FormatException('بيانات المحضر الواردة من الخادم غير صالحة.');
    }
    return Report(
      id: json['report_id'] as int,
      visitId: json['visit_id'] as int,
      status: json['status'] as String,
      qrCode: json['qr_code'] as String,
      time: time.toLocal(),
      latitude: lat,
      longitude: lng,
      photos: _list(json['photos'], ReportFile.photo),
      documents: _list(json['documents'], ReportFile.document),
      violations: _list(json['violation_types'], ViolationType.fromJson),
    );
  }

  /// PostgreSQL may send coordinates as numbers or as numeric strings.
  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) f) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) f(Map<String, dynamic>.from(item)),
    ];
  }
}
