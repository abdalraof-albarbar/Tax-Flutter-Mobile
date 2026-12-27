import 'package:latlong2/latlong.dart';

/// The visit statuses in the database (the PostgreSQL type visit_status).
class VisitStatus {
  static const scheduled = 'scheduled';
  static const assigned = 'assigned';
  static const started = 'started';
  static const reviewRequested = 'review_requested';
  static const notCorrect = 'not_correct';
  static const submitted = 'submitted';
  static const cancelled = 'cancelled';
}

/// A business (المحل/الشركة) as `GET /visits` returns it.
class Business {
  const Business({
    required this.taxNumber,
    required this.name,
    required this.status,
    this.location,
  });

  final String taxNumber;
  final String name;
  final String status;

  /// Where the business is. Null when the server sends no place for it.
  final LatLng? location;

  factory Business.fromJson(Map<String, dynamic> json) {
    if (json['tax_number'] is! String || json['name'] is! String) {
      throw const FormatException('بيانات المحل الواردة من الخادم غير صالحة.');
    }
    return Business(
      taxNumber: json['tax_number'] as String,
      name: json['name'] as String,
      status: json['status'] is String ? json['status'] as String : '',
      location: _location(json['latitude'], json['longitude']),
    );
  }

  static LatLng? _location(dynamic latitude, dynamic longitude) {
    if (latitude == null && longitude == null) return null;
    if (latitude is! num || longitude is! num) {
      throw const FormatException('موقع المحل الوارد من الخادم غير صالح.');
    }
    return LatLng(latitude.toDouble(), longitude.toDouble());
  }
}

/// One inspection visit (the inspector's task).
class Visit {
  const Visit({
    required this.id,
    required this.date,
    required this.status,
    required this.taxNumber,
    this.riskLevel,
    this.business,
    this.reportId,
    this.startMeters,
  });

  final int id;
  final DateTime date;
  final String status;
  final String taxNumber;
  final String? riskLevel;
  final Business? business;

  /// Set when the visit already has a report (one report per visit at most).
  final int? reportId;

  /// How near the business the server wants the inspector to start the visit.
  /// Null when the server does not send it.
  final double? startMeters;

  bool get hasReport => reportId != null;
  bool get isStarted => status == VisitStatus.started;
  bool get isCompleted => status == VisitStatus.submitted;
  String get title => business?.name ?? 'محل رقم $taxNumber';

  factory Visit.fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse('${json['visit_date']}');
    if (json['visit_id'] is! int ||
        date == null ||
        json['status'] is! String ||
        json['tax_number'] is! String) {
      throw const FormatException(
        'بيانات الزيارة الواردة من الخادم غير صالحة.',
      );
    }
    final business = json['business'];
    final report = json['report'];
    final startMeters = json['start_radius_meters'];
    if (startMeters is! num?) {
      throw const FormatException('مسافة البدء الواردة من الخادم غير صالحة.');
    }
    return Visit(
      id: json['visit_id'] as int,
      date: date,
      status: json['status'] as String,
      taxNumber: json['tax_number'] as String,
      riskLevel: json['risk_level'] is String
          ? json['risk_level'] as String
          : null,
      business: business is Map
          ? Business.fromJson(Map<String, dynamic>.from(business))
          : null,
      reportId: report is Map && report['report_id'] is int
          ? report['report_id'] as int
          : null,
      startMeters: startMeters?.toDouble(),
    );
  }
}
