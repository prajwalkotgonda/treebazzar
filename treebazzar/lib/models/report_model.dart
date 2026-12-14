import '../l10n/app_strings.dart';

enum ReportReason {
  incorrectListing,
  outOfStockOrUnavailable,
  suspiciousOrFraudulent,
  wrongPricing,
  inaccurateLocation,
  other,
}

enum ReportStatus {
  pending,
  reviewed,
  resolved,
  dismissed,
}

class CustomerReport {
  final String id;
  final String reporterUid;
  final String reporterName;
  final String reporterPhone;
  final String targetType; // 'nursery' or 'plant'
  final String targetId;
  final String targetTitle;
  final String nurseryId;
  final String nurseryName;
  final ReportReason reason;
  final String description;
  final ReportStatus status;
  final DateTime createdAt;
  final String? adminNotes;

  CustomerReport({
    required this.id,
    required this.reporterUid,
    required this.reporterName,
    required this.reporterPhone,
    required this.targetType,
    required this.targetId,
    required this.targetTitle,
    required this.nurseryId,
    required this.nurseryName,
    required this.reason,
    required this.description,
    this.status = ReportStatus.pending,
    required this.createdAt,
    this.adminNotes,
  });

  String getReasonLabel([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    final s = S(lang);
    switch (reason) {
      case ReportReason.incorrectListing:
        return s.t("माहिती चुकीची आहे", "Incorrect Information");
      case ReportReason.outOfStockOrUnavailable:
        return s.t("स्टॉक उपलब्ध नाही / संपला आहे", "Out of Stock / Unavailable");
      case ReportReason.suspiciousOrFraudulent:
        return s.t("संशयास्पद / फसवी माहिती", "Suspicious / Fraudulent");
      case ReportReason.wrongPricing:
        return s.t("किंमत जास्त किंवा चुकीची आहे", "Wrong / Overpriced Rates");
      case ReportReason.inaccurateLocation:
        return s.t("नकाशा / पत्ता चुकीचा आहे", "Wrong Address / Location");
      case ReportReason.other:
        return s.t("इतर कारण", "Other Issue");
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporterUid': reporterUid,
      'reporterName': reporterName,
      'reporterPhone': reporterPhone,
      'targetType': targetType,
      'targetId': targetId,
      'targetTitle': targetTitle,
      'nurseryId': nurseryId,
      'nurseryName': nurseryName,
      'reason': reason.name,
      'description': description,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'adminNotes': adminNotes,
    };
  }

  factory CustomerReport.fromMap(Map<String, dynamic> map, [String? docId]) {
    ReportReason parsedReason = ReportReason.other;
    for (final r in ReportReason.values) {
      if (r.name == map['reason']) {
        parsedReason = r;
        break;
      }
    }

    ReportStatus parsedStatus = ReportStatus.pending;
    for (final s in ReportStatus.values) {
      if (s.name == map['status']) {
        parsedStatus = s;
        break;
      }
    }

    return CustomerReport(
      id: docId ?? map['id'] ?? '',
      reporterUid: map['reporterUid'] ?? '',
      reporterName: map['reporterName'] ?? '',
      reporterPhone: map['reporterPhone'] ?? '',
      targetType: map['targetType'] ?? 'nursery',
      targetId: map['targetId'] ?? '',
      targetTitle: map['targetTitle'] ?? '',
      nurseryId: map['nurseryId'] ?? '',
      nurseryName: map['nurseryName'] ?? '',
      reason: parsedReason,
      description: map['description'] ?? '',
      status: parsedStatus,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      adminNotes: map['adminNotes'],
    );
  }

  CustomerReport copyWith({
    ReportStatus? status,
    String? adminNotes,
  }) {
    return CustomerReport(
      id: id,
      reporterUid: reporterUid,
      reporterName: reporterName,
      reporterPhone: reporterPhone,
      targetType: targetType,
      targetId: targetId,
      targetTitle: targetTitle,
      nurseryId: nurseryId,
      nurseryName: nurseryName,
      reason: reason,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      adminNotes: adminNotes ?? this.adminNotes,
    );
  }
}
