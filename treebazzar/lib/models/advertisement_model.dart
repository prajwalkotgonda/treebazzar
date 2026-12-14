import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Represents a dynamic promotional advertisement banner stored in Firestore `advertisements` collection.
/// Admins can manage advertisements via the Web Dashboard or in-app Admin panel.
@immutable
class Advertisement {
  final String id;
  final String title;
  final String badge;
  final String description;
  final String imageUrl;
  final String? nurseryId;
  final String? nurseryName;
  final String? phone;
  final String ctaText;
  final String actionType; // 'nursery', 'whatsapp', 'call', 'search', 'url'
  final String actionValue; // e.g. nurseryId, phone number, search query, or web link
  final bool isActive;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final String placement; // 'all', 'home', 'category'
  final int priority;
  final DateTime createdAt;

  const Advertisement({
    required this.id,
    required this.title,
    this.badge = "📢 विशेष ऑफर • प्रायोजित",
    required this.description,
    required this.imageUrl,
    this.nurseryId,
    this.nurseryName,
    this.phone,
    this.ctaText = "माहिती घ्या ➔",
    this.actionType = "nursery",
    this.actionValue = "",
    this.isActive = true,
    this.startDate,
    this.expiryDate,
    this.placement = "all",
    this.priority = 1,
    required this.createdAt,
  });

  /// Check whether this advertisement is currently valid and within date limits
  bool get isCurrentlyActive {
    if (!isActive) return false;
    final now = DateTime.now();
    if (startDate != null && startDate!.isAfter(now)) return false;
    if (expiryDate != null && expiryDate!.isBefore(now)) return false;
    return true;
  }

  /// Check how many days remain before this ad expires
  int? get daysRemaining {
    if (expiryDate == null) return null;
    final diff = expiryDate!.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'badge': badge,
      'description': description,
      'imageUrl': imageUrl,
      'nurseryId': nurseryId,
      'nurseryName': nurseryName,
      'phone': phone,
      'ctaText': ctaText,
      'actionType': actionType,
      'actionValue': actionValue,
      'isActive': isActive,
      'startDate': startDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'placement': placement,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Advertisement.fromMap(Map<String, dynamic> map, String docId) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is Timestamp) return val.toDate();
      if (val is DateTime) return val;
      if (val is String && val.trim().isNotEmpty) {
        return DateTime.tryParse(val.trim());
      }
      return null;
    }

    final rawTitle = (map['title'] ?? map['adTitle'] ?? map['heading'] ?? map['name'] ?? '').toString().trim();
    final rawDesc = (map['description'] ?? map['subtitle'] ?? map['adDescription'] ?? map['desc'] ?? '').toString().trim();
    final rawImage = (map['imageUrl'] ?? map['image'] ?? map['bannerUrl'] ?? map['banner'] ?? map['photoUrl'] ?? '').toString().trim();
    final rawBadge = (map['badge'] ?? map['tag'] ?? map['label'] ?? '📢 विशेष ऑफर • प्रायोजित').toString().trim();
    final rawCta = (map['ctaText'] ?? map['cta'] ?? map['buttonText'] ?? map['actionText'] ?? 'माहिती घ्या ➔').toString().trim();
    final rawActionType = (map['actionType'] ?? map['action'] ?? map['type'] ?? 'nursery').toString().trim().toLowerCase();
    final rawActionValue = (map['actionValue'] ?? map['value'] ?? map['targetId'] ?? map['target'] ?? map['url'] ?? map['link'] ?? '').toString().trim();

    final rawStatus = map['status']?.toString().toLowerCase().trim();
    bool activeFlag = true;
    if (map['isActive'] is bool) {
      activeFlag = map['isActive'] as bool;
    } else if (map['active'] is bool) {
      activeFlag = map['active'] as bool;
    } else if (rawStatus != null && rawStatus.isNotEmpty) {
      activeFlag = rawStatus != 'inactive' && rawStatus != 'disabled' && rawStatus != 'false';
    }

    final rawPlacement = (map['placement'] ?? map['target'] ?? map['position'] ?? 'all').toString().trim().toLowerCase();
    final effectivePlacement = (rawPlacement.isEmpty || rawPlacement == 'both') ? 'all' : rawPlacement;

    return Advertisement(
      id: docId,
      title: rawTitle,
      badge: rawBadge.isNotEmpty ? rawBadge : '📢 विशेष ऑफर • प्रायोजित',
      description: rawDesc,
      imageUrl: rawImage,
      nurseryId: map['nurseryId']?.toString() ?? (rawActionType == 'nursery' ? rawActionValue : null),
      nurseryName: map['nurseryName']?.toString(),
      phone: (map['phone'] ?? map['phoneNumber'] ?? map['mobile'] ?? map['whatsapp'])?.toString(),
      ctaText: rawCta.isNotEmpty ? rawCta : 'माहिती घ्या ➔',
      actionType: rawActionType.isNotEmpty ? rawActionType : 'nursery',
      actionValue: rawActionValue,
      isActive: activeFlag,
      startDate: parseDate(map['startDate'] ?? map['startAt']),
      expiryDate: parseDate(map['expiryDate'] ?? map['expiresAt'] ?? map['endDate']),
      placement: effectivePlacement,
      priority: (map['priority'] is num) ? (map['priority'] as num).toInt() : 1,
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Advertisement copyWith({
    String? id,
    String? title,
    String? badge,
    String? description,
    String? imageUrl,
    String? nurseryId,
    String? nurseryName,
    String? phone,
    String? ctaText,
    String? actionType,
    String? actionValue,
    bool? isActive,
    DateTime? startDate,
    DateTime? expiryDate,
    String? placement,
    int? priority,
    DateTime? createdAt,
  }) {
    return Advertisement(
      id: id ?? this.id,
      title: title ?? this.title,
      badge: badge ?? this.badge,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      nurseryId: nurseryId ?? this.nurseryId,
      nurseryName: nurseryName ?? this.nurseryName,
      phone: phone ?? this.phone,
      ctaText: ctaText ?? this.ctaText,
      actionType: actionType ?? this.actionType,
      actionValue: actionValue ?? this.actionValue,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      placement: placement ?? this.placement,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
