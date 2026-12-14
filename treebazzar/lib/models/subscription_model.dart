import 'package:cloud_firestore/cloud_firestore.dart';

enum SubscriptionStatus {
  trialActive,
  trialExpired,
  premiumActive,
  premiumExpired,
}

/// Global subscription plan configuration synced from Firestore `app_config/subscription`.
/// Defaults to ₹6,499 / 6 months / 3 trial days until updated from Web Admin.
class SubscriptionPlanConfig {
  static const double defaultPlanAmount = 6499.0;
  static const int defaultPlanDurationMonths = 6;
  static const int defaultTrialDays = 3;
  static const bool defaultShowDuration = true;

  final double planAmount;
  final int planDurationMonths;
  final int trialDays;
  final bool showDuration;

  const SubscriptionPlanConfig({
    this.planAmount = defaultPlanAmount,
    this.planDurationMonths = defaultPlanDurationMonths,
    this.trialDays = defaultTrialDays,
    this.showDuration = defaultShowDuration,
  });

  factory SubscriptionPlanConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SubscriptionPlanConfig();
    final rawAmount = (map['planAmount'] as num?)?.toDouble();
    final rawMonths = (map['planDurationMonths'] as num?)?.toInt();
    final rawTrial = (map['trialDays'] as num?)?.toInt();
    final rawShowDuration = map['showDuration'];

    return SubscriptionPlanConfig(
      planAmount: (rawAmount != null && rawAmount > 0) ? rawAmount : defaultPlanAmount,
      planDurationMonths:
          (rawMonths != null && rawMonths >= 1) ? rawMonths : defaultPlanDurationMonths,
      trialDays: (rawTrial != null && rawTrial >= 0) ? rawTrial : defaultTrialDays,
      showDuration: rawShowDuration is bool ? rawShowDuration : defaultShowDuration,
    );
  }

  /// Formats rupee amount with Indian comma grouping (e.g. 6499 -> "6,499").
  String get formattedAmount => formatRupees(planAmount.round());

  int get perMonthApprox => (planAmount / planDurationMonths).round();

  String get formattedPerMonth => formatRupees(perMonthApprox);

  String get monthsMr => toMarathiDigits(planDurationMonths);
  String get trialDaysMr => toMarathiDigits(trialDays);

  static String toMarathiDigits(dynamic value) {
    const devanagari = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
    return value.toString().replaceAllMapped(
      RegExp(r'\d'),
      (m) => devanagari[int.parse(m.group(0)!)],
    );
  }

  static String formatRupees(int value) {
    final str = value.abs().toString();
    final prefix = value < 0 ? '-' : '';
    if (str.length <= 3) return '$prefix$str';
    final last3 = str.substring(str.length - 3);
    var rest = str.substring(0, str.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '$prefix${groups.join(',')},$last3';
  }
}

class NurserySubscription {
  final String nurseryId;
  final String ownerName;
  final String ownerPhone;
  final DateTime createdAt;
  final int trialDays;
  final DateTime? trialEndDate;
  final int trialExtensionsCount;
  final bool isPremium;
  final DateTime? premiumStartDate;
  final DateTime? premiumExpiryDate;
  final bool isSuspended;
  final double planAmount;
  final int planDurationMonths;
  final String? lastPaymentId;
  final String? paymentMethod;
  final DateTime? paymentDate;
  final String paymentStatus; // 'none', 'pending', 'verified', 'rejected'
  final String? adminNotes;

  const NurserySubscription({
    required this.nurseryId,
    required this.ownerName,
    required this.ownerPhone,
    required this.createdAt,
    this.trialDays = 3,
    this.trialEndDate,
    this.trialExtensionsCount = 0,
    this.isPremium = false,
    this.premiumStartDate,
    this.premiumExpiryDate,
    this.isSuspended = false,
    this.planAmount = 6499.0,
    this.planDurationMonths = 6,
    this.lastPaymentId,
    this.paymentMethod,
    this.paymentDate,
    this.paymentStatus = 'none',
    this.adminNotes,
  });

  /// Calculate days elapsed since registration/trial start
  int get daysElapsed {
    final now = DateTime.now();
    return now.difference(createdAt).inDays;
  }

  /// Days remaining in the free trial (supports both trialDays and explicit trialEndDate from Web Admin)
  int get daysLeftInTrial {
    if (isSuspended) return 0;
    final now = DateTime.now();
    int byDays = trialDays - daysElapsed;
    if (byDays < 0) byDays = 0;

    int byEndDate = 0;
    if (trialEndDate != null) {
      final diff = trialEndDate!.difference(now);
      if (!diff.isNegative && diff.inSeconds > 0) {
        byEndDate = (diff.inSeconds / 86400).ceil();
      }
    }

    return byEndDate > byDays ? byEndDate : byDays;
  }

  /// Whether the free trial is currently active
  bool get isTrialActive {
    if (isSuspended || isPremiumActive) return false;
    final now = DateTime.now();
    if (trialEndDate != null && now.isBefore(trialEndDate!)) {
      return true;
    }
    return daysElapsed < trialDays;
  }

  /// Check whether admin can still extend trial (max 3 times)
  bool get canExtendTrial => trialExtensionsCount < 3;

  /// Remaining extensions available for admin (out of 3)
  int get extensionsLeft => (3 - trialExtensionsCount).clamp(0, 3);

  /// Whether the premium subscription is active
  bool get isPremiumActive {
    if (isSuspended || !isPremium) return false;
    if (premiumExpiryDate == null) return true;
    return DateTime.now().isBefore(premiumExpiryDate!);
  }

  /// Days remaining in the 6-month premium subscription
  int get daysLeftInPremium {
    if (premiumExpiryDate == null) return 0;
    final diff = premiumExpiryDate!.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Check if the nursery owner has active dashboard access (either via trial or premium)
  bool get hasActiveAccess {
    return isTrialActive || isPremiumActive;
  }

  /// Current human-readable status
  SubscriptionStatus get status {
    if (isPremiumActive) return SubscriptionStatus.premiumActive;
    if (isPremium && !isPremiumActive) return SubscriptionStatus.premiumExpired;
    if (isTrialActive) return SubscriptionStatus.trialActive;
    return SubscriptionStatus.trialExpired;
  }

  String get statusDisplayMr {
    switch (status) {
      case SubscriptionStatus.trialActive:
        return "मोफत ट्रायल सुरू (उरले: $daysLeftInTrial दिवस)";
      case SubscriptionStatus.trialExpired:
        return "ट्रायल संपले (प्रीमियम आवश्यक)";
      case SubscriptionStatus.premiumActive:
        return "प्रीमियम सक्रिय (उरले: $daysLeftInPremium दिवस)";
      case SubscriptionStatus.premiumExpired:
        return "प्रीमियम मुदत संपली";
    }
  }

  String get statusDisplayEn {
    switch (status) {
      case SubscriptionStatus.trialActive:
        return "Free Trial Active ($daysLeftInTrial days left)";
      case SubscriptionStatus.trialExpired:
        return "Trial Expired (Premium Required)";
      case SubscriptionStatus.premiumActive:
        return "Premium Active ($daysLeftInPremium days left)";
      case SubscriptionStatus.premiumExpired:
        return "Premium Expired";
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'nurseryId': nurseryId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'createdAt': Timestamp.fromDate(createdAt),
      'trialDays': trialDays,
      if (trialEndDate != null) 'trialEndDate': Timestamp.fromDate(trialEndDate!),
      'trialExtensionsCount': trialExtensionsCount,
      'isPremium': isPremium,
      'premiumStartDate': premiumStartDate != null ? Timestamp.fromDate(premiumStartDate!) : null,
      'premiumExpiryDate': premiumExpiryDate != null ? Timestamp.fromDate(premiumExpiryDate!) : null,
      'planAmount': planAmount,
      'planDurationMonths': planDurationMonths,
      'lastPaymentId': lastPaymentId,
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate != null ? Timestamp.fromDate(paymentDate!) : null,
      'paymentStatus': paymentStatus,
      'adminNotes': adminNotes,
    };
  }

  static DateTime? parseNullableDate(dynamic val) {
    if (val == null) return null;
    if (val is Timestamp) return val.toDate();
    if (val is DateTime) return val;
    if (val is num) {
      return DateTime.fromMillisecondsSinceEpoch(val.toInt());
    }
    if (val is String && val.trim().isNotEmpty) return DateTime.tryParse(val.trim());
    return null;
  }

  factory NurserySubscription.fromMap(Map<String, dynamic> map, String docId) {
    final parsedCreated = parseNullableDate(map['createdAt']) ?? DateTime.now();
    final parsedTrialEnd = parseNullableDate(
      map['trialEndDate'] ?? map['trialExpiryDate'] ?? map['trialEndsAt'] ?? map['trialExpiry'],
    );
    final statusStr = (map['status'] ?? '').toString().toLowerCase().trim();
    final suspended = map['isSuspended'] == true ||
        map['suspended'] == true ||
        statusStr == 'suspended' ||
        statusStr == 'rejected';

    return NurserySubscription(
      nurseryId: map['nurseryId'] as String? ?? docId,
      ownerName: map['ownerName'] as String? ?? '',
      ownerPhone: map['ownerPhone'] as String? ?? '',
      createdAt: parsedCreated,
      trialDays: (map['trialDays'] as num?)?.toInt() ?? 3,
      trialEndDate: parsedTrialEnd,
      trialExtensionsCount:
          (map['trialExtensionsCount'] ?? map['trialExtensions'] as num?)?.toInt() ?? 0,
      isPremium: map['isPremium'] == true || map['premium'] == true || map['planApproved'] == true,
      premiumStartDate: parseNullableDate(map['premiumStartDate']),
      premiumExpiryDate: parseNullableDate(map['premiumExpiryDate'] ?? map['expiryDate']),
      isSuspended: suspended,
      planAmount: (map['planAmount'] as num?)?.toDouble() ?? SubscriptionPlanConfig.defaultPlanAmount,
      planDurationMonths: (map['planDurationMonths'] as num?)?.toInt() ?? 6,
      lastPaymentId: map['lastPaymentId'] as String?,
      paymentMethod: map['paymentMethod'] as String?,
      paymentDate: parseNullableDate(map['paymentDate']),
      paymentStatus: map['paymentStatus'] as String? ?? 'none',
      adminNotes: map['adminNotes'] as String?,
    );
  }

  /// Merges Web Admin fields written to `nurseries/{nurseryId}` into this subscription
  /// so `+3 Days`, `Approve Plan`, `Revoke`, and `Suspend` always sync in real time.
  NurserySubscription mergeWithNurseryDoc(Map<String, dynamic>? nurseryMap) {
    if (nurseryMap == null) return this;

    final statusStr = (nurseryMap['status'] ?? '').toString().toLowerCase().trim();
    final docSuspended = nurseryMap['isSuspended'] == true ||
        nurseryMap['suspended'] == true ||
        statusStr == 'suspended' ||
        statusStr == 'rejected';

    final docTrialDays = (nurseryMap['trialDays'] as num?)?.toInt();
    final mergedTrialDays =
        (docTrialDays != null && docTrialDays > trialDays) ? docTrialDays : trialDays;

    final docTrialEnd = parseNullableDate(
      nurseryMap['trialEndDate'] ??
          nurseryMap['trialExpiryDate'] ??
          nurseryMap['trialEndsAt'] ??
          nurseryMap['trialExpiry'],
    );
    DateTime? mergedTrialEnd = trialEndDate;
    if (docTrialEnd != null &&
        (mergedTrialEnd == null || docTrialEnd.isAfter(mergedTrialEnd))) {
      mergedTrialEnd = docTrialEnd;
    }

    final docExtCount =
        (nurseryMap['trialExtensionsCount'] ?? nurseryMap['trialExtensions'] as num?)?.toInt();
    final mergedExtCount =
        (docExtCount != null && docExtCount > trialExtensionsCount) ? docExtCount : trialExtensionsCount;

    final docHasPremiumKey =
        nurseryMap.containsKey('isPremium') || nurseryMap.containsKey('premium') || nurseryMap.containsKey('planApproved');
    final docIsPremium =
        nurseryMap['isPremium'] == true || nurseryMap['premium'] == true || nurseryMap['planApproved'] == true;
    final docPremExpiry =
        parseNullableDate(nurseryMap['premiumExpiryDate'] ?? nurseryMap['expiryDate']);

    bool mergedIsPremium = isPremium;
    DateTime? mergedPremExpiry = premiumExpiryDate;
    if (docIsPremium) {
      mergedIsPremium = true;
      if (docPremExpiry != null &&
          (mergedPremExpiry == null || docPremExpiry.isAfter(mergedPremExpiry))) {
        mergedPremExpiry = docPremExpiry;
      }
    } else if (docHasPremiumKey && nurseryMap['isPremium'] == false && paymentStatus != 'verified') {
      mergedIsPremium = false;
    }

    return copyWith(
      trialDays: mergedTrialDays,
      trialEndDate: mergedTrialEnd,
      trialExtensionsCount: mergedExtCount,
      isPremium: mergedIsPremium,
      premiumExpiryDate: mergedPremExpiry,
      isSuspended: isSuspended || docSuspended,
    );
  }

  NurserySubscription copyWith({
    String? nurseryId,
    String? ownerName,
    String? ownerPhone,
    DateTime? createdAt,
    int? trialDays,
    DateTime? trialEndDate,
    int? trialExtensionsCount,
    bool? isPremium,
    DateTime? premiumStartDate,
    DateTime? premiumExpiryDate,
    bool? isSuspended,
    double? planAmount,
    int? planDurationMonths,
    String? lastPaymentId,
    String? paymentMethod,
    DateTime? paymentDate,
    String? paymentStatus,
    String? adminNotes,
  }) {
    return NurserySubscription(
      nurseryId: nurseryId ?? this.nurseryId,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      createdAt: createdAt ?? this.createdAt,
      trialDays: trialDays ?? this.trialDays,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      trialExtensionsCount: trialExtensionsCount ?? this.trialExtensionsCount,
      isPremium: isPremium ?? this.isPremium,
      premiumStartDate: premiumStartDate ?? this.premiumStartDate,
      premiumExpiryDate: premiumExpiryDate ?? this.premiumExpiryDate,
      isSuspended: isSuspended ?? this.isSuspended,
      planAmount: planAmount ?? this.planAmount,
      planDurationMonths: planDurationMonths ?? this.planDurationMonths,
      lastPaymentId: lastPaymentId ?? this.lastPaymentId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      adminNotes: adminNotes ?? this.adminNotes,
    );
  }
}
