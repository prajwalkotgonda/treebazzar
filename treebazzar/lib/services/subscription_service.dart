import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/subscription_model.dart';

class SubscriptionService {
  static final SubscriptionService _instance = SubscriptionService._internal();
  factory SubscriptionService() => _instance;
  SubscriptionService._internal();

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? get _firestore {
    if (!_isFirebaseAvailable) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  CollectionReference? get _subsRef => _firestore?.collection('nursery_subscriptions');
  DocumentReference? get _configDoc => _firestore?.collection('app_config').doc('subscription');

  SubscriptionPlanConfig _currentPlanConfig = const SubscriptionPlanConfig();
  SubscriptionPlanConfig get currentPlanConfig => _currentPlanConfig;

  /// Live stream of global subscription plan pricing & trial settings from `app_config/subscription`.
  Stream<SubscriptionPlanConfig> streamPlanConfig() {
    final docRef = _configDoc;
    if (docRef == null) return Stream.value(_currentPlanConfig);

    return docRef.snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return _currentPlanConfig;
      }
      final parsed = SubscriptionPlanConfig.fromMap(doc.data() as Map<String, dynamic>);
      _currentPlanConfig = parsed;
      return parsed;
    }).handleError((e) {
      debugPrint("SubscriptionService streamPlanConfig error: $e");
      return _currentPlanConfig;
    });
  }

  /// Fetch global subscription plan config once (falling back to ₹6,499 / 6 months / 3 days).
  Future<SubscriptionPlanConfig> getPlanConfig() async {
    final docRef = _configDoc;
    if (docRef == null) return _currentPlanConfig;
    try {
      final doc = await docRef.get();
      if (doc.exists && doc.data() != null) {
        final parsed = SubscriptionPlanConfig.fromMap(doc.data() as Map<String, dynamic>);
        _currentPlanConfig = parsed;
        return parsed;
      }
    } catch (e) {
      debugPrint("SubscriptionService getPlanConfig error: $e");
    }
    return _currentPlanConfig;
  }

  /// Stream of a specific nursery's subscription record in realtime,
  /// merging updates from both `nursery_subscriptions/{nurseryId}` and `nurseries/{nurseryId}`
  /// so Web Admin trial extensions (`+3 Days`), `Approve Plan`, `Revoke`, and `Suspend` always sync.
  Stream<NurserySubscription?> streamNurserySubscription(String nurseryId) {
    final ref = _subsRef;
    final nurseryRef = _firestore?.collection('nurseries');
    if (ref == null || nurseryId.isEmpty) return Stream.value(null);

    late final StreamController<NurserySubscription?> controller;
    StreamSubscription<DocumentSnapshot>? subListener;
    StreamSubscription<DocumentSnapshot>? nurseryListener;

    NurserySubscription? latestSub;
    Map<String, dynamic>? latestNurseryMap;
    bool hasSubSnapshot = false;

    void emitMerged() {
      if (controller.isClosed) return;
      if (latestSub != null) {
        controller.add(latestSub!.mergeWithNurseryDoc(latestNurseryMap));
      } else if (latestNurseryMap != null) {
        controller.add(NurserySubscription.fromMap(latestNurseryMap!, nurseryId));
      } else if (hasSubSnapshot) {
        controller.add(null);
      }
    }

    controller = StreamController<NurserySubscription?>.broadcast(
      onListen: () {
        subListener = ref.doc(nurseryId).snapshots().listen(
          (doc) {
            hasSubSnapshot = true;
            latestSub = (doc.exists && doc.data() != null)
                ? NurserySubscription.fromMap(doc.data() as Map<String, dynamic>, doc.id)
                : null;
            emitMerged();
          },
          onError: (e) {
            debugPrint("SubscriptionService stream error: $e");
            if (!controller.isClosed) controller.add(null);
          },
        );

        if (nurseryRef != null) {
          nurseryListener = nurseryRef.doc(nurseryId).snapshots().listen(
            (doc) {
              latestNurseryMap =
                  (doc.exists && doc.data() != null) ? doc.data() as Map<String, dynamic> : null;
              emitMerged();
            },
            onError: (e) {
              debugPrint("SubscriptionService nursery stream error: $e");
            },
          );
        }
      },
      onCancel: () async {
        await subListener?.cancel();
        await nurseryListener?.cancel();
      },
    );

    return controller.stream;
  }

  /// Stream of all nursery subscriptions for the Admin panel
  Stream<List<NurserySubscription>> streamAllSubscriptions() {
    final ref = _subsRef;
    if (ref == null) return Stream.value([]);

    return ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return NurserySubscription.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    }).handleError((e) {
      debugPrint("SubscriptionService streamAll error: $e");
      return <NurserySubscription>[];
    });
  }

  /// Get or initialize 6-day free trial for a nursery
  Future<NurserySubscription> getOrInitSubscription({
    required String nurseryId,
    required String ownerName,
    required String ownerPhone,
    DateTime? registrationDate,
  }) async {
    final ref = _subsRef;
    final now = registrationDate ?? DateTime.now();
    final config = await getPlanConfig();

    final defaultSub = NurserySubscription(
      nurseryId: nurseryId,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      createdAt: now,
      trialDays: config.trialDays,
      trialExtensionsCount: 0,
      isPremium: false,
      planAmount: config.planAmount,
      planDurationMonths: config.planDurationMonths,
    );

    if (ref == null || nurseryId.isEmpty) return defaultSub;

    try {
      Map<String, dynamic>? nurseryData;
      try {
        final nDoc = await _firestore?.collection('nurseries').doc(nurseryId).get();
        if (nDoc != null && nDoc.exists && nDoc.data() != null) {
          nurseryData = nDoc.data() as Map<String, dynamic>;
        }
      } catch (_) {}

      final doc = await ref.doc(nurseryId).get();
      if (doc.exists && doc.data() != null) {
        return NurserySubscription.fromMap(doc.data() as Map<String, dynamic>, doc.id)
            .mergeWithNurseryDoc(nurseryData);
      }

      // Inherit any existing trial/createdAt/premium settings already set on `nurseries/{nurseryId}` by Web Admin
      final initialSub = nurseryData != null
          ? defaultSub.mergeWithNurseryDoc(nurseryData).copyWith(
                createdAt: NurserySubscription.parseNullableDate(nurseryData['createdAt']) ?? now,
              )
          : defaultSub;

      // Initialize new trial record in Firestore
      await ref.doc(nurseryId).set(initialSub.toMap(), SetOptions(merge: true));
      return initialSub;
    } catch (e) {
      debugPrint("getOrInitSubscription error: $e");
      return defaultSub;
    }
  }

  /// Submit payment verification request (after user pays via Razorpay or UPI)
  Future<bool> submitPaymentRequest({
    required String nurseryId,
    required String ownerName,
    required String ownerPhone,
    required String transactionId,
    required String paymentMethod,
    double? amount,
    int? durationMonths,
    String? razorpayOrderId,
    String? razorpaySignature,
    bool autoVerified = false,
  }) async {
    final ref = _subsRef;
    if (ref == null || nurseryId.isEmpty) return false;

    try {
      final now = DateTime.now();
      final config = await getPlanConfig();
      final effectiveAmount = amount ?? config.planAmount;
      final effectiveMonths = durationMonths ?? config.planDurationMonths;

      // If auto-verified (e.g. Razorpay), immediately activate configured duration premium
      if (autoVerified) {
        final expiry = DateTime(now.year, now.month + effectiveMonths, now.day);
        await ref.doc(nurseryId).set({
          'nurseryId': nurseryId,
          'ownerName': ownerName,
          'ownerPhone': ownerPhone,
          'lastPaymentId': transactionId,
          'paymentMethod': paymentMethod,
          'paymentDate': Timestamp.fromDate(now),
          'paymentStatus': 'verified',
          'planAmount': effectiveAmount,
          'planDurationMonths': effectiveMonths,
          'razorpayOrderId': razorpayOrderId ?? '',
          'razorpaySignature': razorpaySignature ?? '',
          'isPremium': true,
          'premiumStartDate': Timestamp.fromDate(now),
          'premiumExpiryDate': Timestamp.fromDate(expiry),
          'adminNotes': 'Auto-verified via $paymentMethod',
        }, SetOptions(merge: true));

        // Sync with nurseries collection so customer app reflects premium status
        try {
          await _firestore?.collection('nurseries').doc(nurseryId).set({
            'isPremium': true,
            'isApproved': true,
            'status': 'approved',
            'isExpired': false,
            'isSuspended': false,
            'premiumExpiryDate': Timestamp.fromDate(expiry),
          }, SetOptions(merge: true));
        } catch (_) {}
      } else {
        // Manual UPI — pending admin verification
        await ref.doc(nurseryId).set({
          'nurseryId': nurseryId,
          'ownerName': ownerName,
          'ownerPhone': ownerPhone,
          'lastPaymentId': transactionId,
          'paymentMethod': paymentMethod,
          'paymentDate': Timestamp.fromDate(now),
          'paymentStatus': 'pending',
          'planAmount': effectiveAmount,
          'planDurationMonths': effectiveMonths,
        }, SetOptions(merge: true));
      }
      return true;
    } catch (e) {
      debugPrint('submitPaymentRequest error: $e');
      return false;
    }
  }

  /// Activate premium subscription (can be called by Gateway or Admin)
  Future<bool> activateSixMonthsPremium({
    required String nurseryId,
    String? transactionId,
    String? method,
    String? notes,
  }) async {
    final ref = _subsRef;
    if (ref == null || nurseryId.isEmpty) return false;

    try {
      final now = DateTime.now();
      final config = await getPlanConfig();
      final expiry = DateTime(now.year, now.month + config.planDurationMonths, now.day);

      await ref.doc(nurseryId).set({
        'isPremium': true,
        'premiumStartDate': Timestamp.fromDate(now),
        'premiumExpiryDate': Timestamp.fromDate(expiry),
        'paymentStatus': 'verified',
        'planAmount': config.planAmount,
        'planDurationMonths': config.planDurationMonths,
        'lastPaymentId': transactionId ?? 'ADMIN_MANUAL_VERIFY',
        'paymentMethod': method ?? 'Online/UPI',
        'paymentDate': Timestamp.fromDate(now),
        'adminNotes': notes ?? 'Activated for ${config.planDurationMonths} months',
      }, SetOptions(merge: true));

      // Sync with nurseries collection so customer app reflects premium status
      try {
        await _firestore?.collection('nurseries').doc(nurseryId).set({
          'isPremium': true,
          'isApproved': true,
          'status': 'approved',
          'isExpired': false,
          'isSuspended': false,
          'premiumExpiryDate': Timestamp.fromDate(expiry),
        }, SetOptions(merge: true));
      } catch (_) {}
      return true;
    } catch (e) {
      debugPrint("activateSixMonthsPremium error: $e");
      return false;
    }
  }

  /// Admin extension of free trial (+3 days per extension, max 3 times).
  /// Extends from current time if already expired, and syncs to both `nursery_subscriptions` and `nurseries`.
  Future<bool> extendFreeTrial({
    required String nurseryId,
    int additionalDays = 3,
  }) async {
    final ref = _subsRef;
    if (ref == null || nurseryId.isEmpty) return false;

    try {
      final doc = await ref.doc(nurseryId).get();
      final now = DateTime.now();
      DateTime createdAt = now;
      int currentTrial = 3;
      int currentExtensions = 0;
      DateTime? existingEndDate;

      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        createdAt = NurserySubscription.parseNullableDate(data['createdAt']) ?? now;
        currentTrial = (data['trialDays'] as num?)?.toInt() ?? 3;
        currentExtensions = (data['trialExtensionsCount'] as num?)?.toInt() ?? 0;
        existingEndDate = NurserySubscription.parseNullableDate(
          data['trialEndDate'] ?? data['trialExpiryDate'] ?? data['trialEndsAt'],
        );
      }

      if (currentExtensions >= 3) {
        debugPrint("extendFreeTrial: Max 3 extensions reached for $nurseryId");
        return false;
      }

      final elapsedDays = now.difference(createdAt).inDays;
      final effectiveBaseDays = currentTrial > elapsedDays ? currentTrial : elapsedDays;
      final newTrialDays = effectiveBaseDays + additionalDays;

      final trialAnchor = (existingEndDate != null && existingEndDate.isAfter(now))
          ? existingEndDate
          : (createdAt.add(Duration(days: currentTrial)).isAfter(now)
              ? createdAt.add(Duration(days: currentTrial))
              : now);
      final newTrialEnd = trialAnchor.add(Duration(days: additionalDays));

      await ref.doc(nurseryId).set({
        'trialDays': newTrialDays,
        'trialEndDate': Timestamp.fromDate(newTrialEnd),
        'trialExtensionsCount': currentExtensions + 1,
      }, SetOptions(merge: true));

      try {
        await _firestore?.collection('nurseries').doc(nurseryId).set({
          'trialDays': newTrialDays,
          'trialEndDate': Timestamp.fromDate(newTrialEnd),
          'trialExtensionsCount': currentExtensions + 1,
          'isExpired': false,
          'status': 'approved',
        }, SetOptions(merge: true));
      } catch (_) {}

      return true;
    } catch (e) {
      debugPrint("extendFreeTrial error: $e");
      return false;
    }
  }
}
