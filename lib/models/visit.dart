/// Status values the backend uses (InspectorVisitController).
class VisitStatus {
  static const scheduled = 'مجدولة';
  static const completed = 'مكتملة';
}

class ReportStatus {
  /// The server gives every new report this status.
  static const pendingReview = 'بانتظار المراجعة';
}

/// A business (المحل/الشركة) as `GET /visits` returns it.
class Business {
  const Business({
    required this.taxNumber,
    required this.name,
    required this.status,
  });

  final String taxNumber;
  final String name;
  final String status;

  factory Business.fromJson(Map<String, dynamic> json) {
    if (json['tax_number'] is! String || json['name'] is! String) {
      throw const FormatException('بيانات المحل الواردة من الخادم غير صالحة.');
    }
    return Business(
      taxNumber: json['tax_number'] as String,
      name: json['name'] as String,
      status: json['status'] is String ? json['status'] as String : '',
    );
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
    this.reportStatus,
  });

  final int id;
  final DateTime date;
  final String status;
  final String taxNumber;
  final String? riskLevel;
  final Business? business;

  /// Set when the visit already has a report (one report per visit at most).
  final int? reportId;
  final String? reportStatus;

  bool get hasReport => reportId != null;
  bool get isCompleted => status == VisitStatus.completed;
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
      reportStatus: report is Map && report['status'] is String
          ? report['status'] as String
          : null,
    );
  }
}
