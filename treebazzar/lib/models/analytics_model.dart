class NurseryAnalytics {
  final String nurseryId;
  final int profileViews;
  final int plantDetailViews;
  final int whatsappClicks;
  final int callClicks;
  final int bulkEnquiries;
  final DateTime lastUpdated;

  NurseryAnalytics({
    required this.nurseryId,
    this.profileViews = 0,
    this.plantDetailViews = 0,
    this.whatsappClicks = 0,
    this.callClicks = 0,
    this.bulkEnquiries = 0,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  int get totalInteractions => whatsappClicks + callClicks + bulkEnquiries;

  Map<String, dynamic> toMap() {
    return {
      'nurseryId': nurseryId,
      'profileViews': profileViews,
      'plantDetailViews': plantDetailViews,
      'whatsappClicks': whatsappClicks,
      'callClicks': callClicks,
      'bulkEnquiries': bulkEnquiries,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory NurseryAnalytics.fromMap(Map<String, dynamic> map, [String? docId]) {
    return NurseryAnalytics(
      nurseryId: docId ?? map['nurseryId'] ?? '',
      profileViews: (map['profileViews'] is num) ? (map['profileViews'] as num).toInt() : 0,
      plantDetailViews: (map['plantDetailViews'] is num) ? (map['plantDetailViews'] as num).toInt() : 0,
      whatsappClicks: (map['whatsappClicks'] is num) ? (map['whatsappClicks'] as num).toInt() : 0,
      callClicks: (map['callClicks'] is num) ? (map['callClicks'] as num).toInt() : 0,
      bulkEnquiries: (map['bulkEnquiries'] is num) ? (map['bulkEnquiries'] as num).toInt() : 0,
      lastUpdated: map['lastUpdated'] != null ? DateTime.tryParse(map['lastUpdated'].toString()) ?? DateTime.now() : DateTime.now(),
    );
  }

  NurseryAnalytics copyWith({
    int? profileViews,
    int? plantDetailViews,
    int? whatsappClicks,
    int? callClicks,
    int? bulkEnquiries,
    DateTime? lastUpdated,
  }) {
    return NurseryAnalytics(
      nurseryId: nurseryId,
      profileViews: profileViews ?? this.profileViews,
      plantDetailViews: plantDetailViews ?? this.plantDetailViews,
      whatsappClicks: whatsappClicks ?? this.whatsappClicks,
      callClicks: callClicks ?? this.callClicks,
      bulkEnquiries: bulkEnquiries ?? this.bulkEnquiries,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }
}
