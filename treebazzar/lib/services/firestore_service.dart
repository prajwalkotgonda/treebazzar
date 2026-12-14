import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/analytics_model.dart';
import '../models/advertisement_model.dart';
import '../models/enquiry_model.dart';
import '../models/nursery_model.dart';
import '../models/plant_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';

/// Result of looking up a seller/nursery account directly from Firestore server.
class SellerLoginLookupResult {
  final Map<String, dynamic>? userMap;
  final Nursery? nursery;
  final String? nurseryRawPassword;

  const SellerLoginLookupResult({
    this.userMap,
    this.nursery,
    this.nurseryRawPassword,
  });

  bool get hasAnyMatch => userMap != null || nursery != null;
}

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  /// Normalizes any phone string (e.g. "+91 98220 12345", "09822012345") to last 10 digits.
  static String normalizePhone10(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  /// Parses role strings flexibly across app and external web admin panels.
  static UserRole parseUserRole(dynamic rawRole, {bool isAdmin = false}) {
    if (isAdmin) return UserRole.superAdmin;
    final clean = (rawRole ?? '').toString().toLowerCase().trim();
    if (clean == 'superadmin' || clean == 'super_admin' || clean == 'admin') {
      return UserRole.superAdmin;
    }
    if (clean == 'nurseryadmin' ||
        clean == 'nursery_admin' ||
        clean == 'nursery' ||
        clean == 'seller' ||
        clean == 'producer' ||
        clean == 'owner' ||
        clean == 'vendor') {
      return UserRole.nurseryAdmin;
    }
    return UserRole.customer;
  }

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? get _firestoreInstance {
    if (!_isFirebaseAvailable) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  CollectionReference? get _plantsRef => _firestoreInstance?.collection('plants');
  CollectionReference? get _nurseriesRef => _firestoreInstance?.collection('nurseries');
  CollectionReference? get nurseriesRef => _nurseriesRef;
  CollectionReference? get plantsRef => _plantsRef;
  CollectionReference? get usersRef => _firestoreInstance?.collection('users');
  CollectionReference? get _enquiriesRef => _firestoreInstance?.collection('enquiries');
  CollectionReference? get _analyticsRef => _firestoreInstance?.collection('analytics');
  CollectionReference? get _reportsRef => _firestoreInstance?.collection('reports');
  CollectionReference? get _favoritesRef => _firestoreInstance?.collection('favorites');
  CollectionReference? get _advertisementsRef => _firestoreInstance?.collection('advertisements');
  CollectionReference? get advertisementsRef => _advertisementsRef;

  /// Stream of all active plants from Firestore (realtime sync)
  Stream<List<Plant>> streamPlants() {
    final ref = _plantsRef;
    if (ref == null) return const Stream.empty();

    return ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Plant.fromMap(data, doc.id);
      }).toList();
    }).handleError((error) {
      debugPrint('Firestore streamPlants error: $error');
      return <Plant>[];
    });
  }

  /// Stream of all nurseries from Firestore (realtime sync)
  Stream<List<Nursery>> streamNurseries() {
    final ref = _nurseriesRef;
    if (ref == null) return const Stream.empty();

    return ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Nursery.fromMap(data, doc.id);
      }).toList();
    }).handleError((error) {
      debugPrint('Firestore streamNurseries error: $error');
      return <Nursery>[];
    });
  }

  /// Fetch plants once
  Future<List<Plant>> getPlantsOnce() async {
    final ref = _plantsRef;
    if (ref == null) return [];
    try {
      final snapshot = await ref.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Plant.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error getting plants: $e');
      return [];
    }
  }

  /// Fetch nurseries once (supports forcing fresh server fetch to bypass stale cache)
  Future<List<Nursery>> getNurseriesOnce({bool forceServer = true}) async {
    final ref = _nurseriesRef;
    if (ref == null) return [];
    try {
      final snapshot = forceServer
          ? await ref
              .get(const GetOptions(source: Source.server))
              .catchError((_) => ref.get())
          : await ref.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Nursery.fromMap(data, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error getting nurseries: $e');
      return [];
    }
  }

  /// Direct single-nursery status fetch from Firestore server
  Future<Nursery?> checkNurseryStatusDirect({
    String? nurseryId,
    String? phone,
    String? ownerUid,
  }) async {
    final ref = _nurseriesRef;
    if (ref == null) return null;
    try {
      // 1. Try document ID directly
      if (nurseryId != null && nurseryId.isNotEmpty) {
        final doc = await ref
            .doc(nurseryId)
            .get(const GetOptions(source: Source.server))
            .catchError((_) => ref.doc(nurseryId).get());
        if (doc.exists && doc.data() != null) {
          final data = doc.data() as Map<String, dynamic>;
          return Nursery.fromMap(data, doc.id);
        }
      }

      // 2. Query by phone from server
      if (phone != null && phone.trim().isNotEmpty) {
        final rawPhone = phone.trim();
        final cleanPhone = rawPhone.replaceAll(RegExp(r'\D'), '');

        var querySnap = await ref
            .where('phone', isEqualTo: rawPhone)
            .get(const GetOptions(source: Source.server))
            .catchError((_) => ref.where('phone', isEqualTo: rawPhone).get());
        if (querySnap.docs.isNotEmpty) {
          final doc = querySnap.docs.first;
          return Nursery.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }

        if (cleanPhone.isNotEmpty && cleanPhone != rawPhone) {
          querySnap = await ref
              .where('phone', isEqualTo: cleanPhone)
              .get(const GetOptions(source: Source.server))
              .catchError((_) => ref.where('phone', isEqualTo: cleanPhone).get());
          if (querySnap.docs.isNotEmpty) {
            final doc = querySnap.docs.first;
            return Nursery.fromMap(doc.data() as Map<String, dynamic>, doc.id);
          }
        }
      }

      // 3. Query by ownerUid
      if (ownerUid != null && ownerUid.isNotEmpty) {
        final querySnap = await ref
            .where('ownerUid', isEqualTo: ownerUid)
            .get(const GetOptions(source: Source.server))
            .catchError((_) => ref.where('ownerUid', isEqualTo: ownerUid).get());
        if (querySnap.docs.isNotEmpty) {
          final doc = querySnap.docs.first;
          return Nursery.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }
      }
    } catch (e) {
      debugPrint("Error checking nursery status direct: $e");
    }
    return null;
  }

  /// Add a new plant to Firestore
  Future<void> addPlant(Plant plant) async {
    final ref = _plantsRef;
    if (ref == null) return;
    try {
      final docRef = plant.id.isNotEmpty ? ref.doc(plant.id) : ref.doc();
      final data = plant.toMap();
      data['id'] = docRef.id;
      data['updatedAt'] = DateTime.now().toIso8601String();
      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding plant to Firestore: $e');
    }
  }

  /// Update existing plant in Firestore
  Future<void> updatePlant(Plant plant) async {
    final ref = _plantsRef;
    if (ref == null) return;
    try {
      final data = plant.toMap();
      data['updatedAt'] = DateTime.now().toIso8601String();
      await ref.doc(plant.id).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating plant in Firestore: $e');
    }
  }

  /// Delete plant from Firestore
  Future<void> deletePlant(String plantId) async {
    final ref = _plantsRef;
    if (ref == null) return;
    try {
      await ref.doc(plantId).delete();
    } catch (e) {
      debugPrint('Error deleting plant from Firestore: $e');
    }
  }

  /// Add a new nursery
  Future<void> addNursery(Nursery nursery) async {
    final ref = _nurseriesRef;
    if (ref == null) return;
    try {
      final docRef = nursery.id.isNotEmpty ? ref.doc(nursery.id) : ref.doc();
      final data = nursery.toMap();
      final now = DateTime.now().toIso8601String();
      data['id'] = docRef.id;
      data['createdAt'] = now;
      data['lastLoginAt'] = now;
      data['lastActiveAt'] = now;
      data['isOnline'] = true;
      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding nursery to Firestore: $e');
    }
  }

  /// Update existing nursery
  Future<void> updateNursery(Nursery nursery) async {
    final ref = _nurseriesRef;
    if (ref == null) return;
    try {
      final data = nursery.toMap();
      data['updatedAt'] = DateTime.now().toIso8601String();
      await ref.doc(nursery.id).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating nursery in Firestore: $e');
    }
  }

  // ================= USERS & LOGIN TRACKING =================

  /// Record user login/registration across Firestore:
  /// 1. In 'users' collection (user details, phone, role, lastLoginAt)
  /// 2. In 'nurseries' collection (updates lastLoginAt, ownerName, phone)
  /// 3. In 'analytics' collection (tracks owner login, nurseryName, lastLoginAt so it appears in analytics too!)
  Future<void> recordUserLogin({
    required AppUser user,
    String? nurseryName,
    String? nurseryId,
  }) async {
    final now = DateTime.now().toIso8601String();
    final effectiveNurseryId = nurseryId ?? user.assignedNurseryId ?? '';

    // 1. Write/Update 'users' collection
    final uRef = usersRef;
    if (uRef != null && user.uid.isNotEmpty) {
      try {
        final userData = <String, dynamic>{
          'uid': user.uid,
          'name': user.name,
          'phone': user.phone,
          'password': user.password,
          'role': user.role.name,
          'roleDisplay': user.role == UserRole.nurseryAdmin
              ? 'उत्पादक / रोपवाटिका चालक (Producer)'
              : (user.role == UserRole.superAdmin ? 'Super Admin' : 'ग्राहक (Customer)'),
          'assignedNurseryId': effectiveNurseryId,
          'nurseryName': nurseryName ?? '',
          'city': user.city ?? '',
          'district': user.district ?? '',
          'lastLoginAt': now,
          'lastActiveAt': now,
          'updatedAt': now,
          'isOnline': true,
        };
        await uRef.doc(user.uid).set(userData, SetOptions(merge: true));
        // Also index by normalized 10-digit phone number document for fast lookup across app & web
        final cleanPhone = normalizePhone10(user.phone);
        if (cleanPhone.length >= 10) {
          await uRef.doc("phone_$cleanPhone").set(userData, SetOptions(merge: true));
        }
      } catch (e) {
        debugPrint('Error writing to users collection in Firestore: $e');
      }
    }

    // 2. Update 'nurseries' collection with lastLoginAt
    if (effectiveNurseryId.isNotEmpty) {
      try {
        await _nurseriesRef?.doc(effectiveNurseryId).set({
          'lastLoginAt': now,
          'lastActiveAt': now,
          'ownerName': user.name,
          'phone': user.phone,
          'isOnline': true,
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Error updating nursery login in Firestore: $e');
      }

      // 3. Update 'analytics' collection with login info
      // (Since user checked analytics in Firebase Console!)
      try {
        await _analyticsRef?.doc(effectiveNurseryId).set({
          'nurseryId': effectiveNurseryId,
          'nurseryName': nurseryName ?? '',
          'ownerName': user.name,
          'ownerPhone': user.phone,
          'lastLoginAt': now,
          'lastUpdated': now,
          'loginCount': FieldValue.increment(1),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Error updating analytics with login info: $e');
      }
    }
  }

  /// Fetch all users once
  Future<List<Map<String, dynamic>>> getUsersOnce() async {
    final ref = usersRef;
    if (ref == null) return [];
    try {
      final snapshot = await ref.orderBy('lastLoginAt', descending: true).get();
      return snapshot.docs
          .where((doc) => !doc.id.startsWith("phone_"))
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      debugPrint('Error getting users: $e');
      return [];
    }
  }

  /// Fetches seller credentials and nursery record directly from Firestore server
  /// across phone format variants (+91, 0, spaces) and web-created documents.
  Future<SellerLoginLookupResult> fetchSellerAccountForLogin(String phone) async {
    final last10 = normalizePhone10(phone);
    if (last10.isEmpty) return const SellerLoginLookupResult();

    final uRef = usersRef;
    final nRef = _nurseriesRef;
    if (uRef == null && nRef == null) return const SellerLoginLookupResult();

    final phoneCandidates = <String>{
      last10,
      '+91$last10',
      '91$last10',
      '+91 $last10',
      '0$last10',
    }.toList();

    Map<String, dynamic>? matchedUserMap;
    Nursery? matchedNursery;
    String? nurseryRawPassword;

    int rolePriority(Map<String, dynamic> map) {
      final role = parseUserRole(
        map['role'] ?? map['userRole'] ?? map['type'],
        isAdmin: map['isAdmin'] == true,
      );
      if (role == UserRole.superAdmin) return 3;
      if (role == UserRole.nurseryAdmin) return 2;
      if ((map['assignedNurseryId'] ?? map['nurseryId'] ?? '').toString().trim().isNotEmpty) {
        return 1;
      }
      return 0;
    }

    void considerUserMap(Map<String, dynamic> raw, String docId) {
      final candidate = Map<String, dynamic>.from(raw);
      candidate['uid'] ??= docId;
      final prio = rolePriority(candidate);
      if (prio == 0) return; // Ignore pure customer docs when logging in as nursery/admin
      if (matchedUserMap == null || prio > rolePriority(matchedUserMap!)) {
        matchedUserMap = candidate;
      }
    }

    String extractPassword(Map<String, dynamic> map) {
      return (map['password'] ??
              map['ownerPassword'] ??
              map['loginPassword'] ??
              map['pass'] ??
              '')
          .toString()
          .trim();
    }

    // 1. Lookup in 'users' collection from server
    if (uRef != null) {
      try {
        final phoneDoc = await uRef
            .doc('phone_$last10')
            .get(const GetOptions(source: Source.server))
            .catchError((_) => uRef.doc('phone_$last10').get());
        if (phoneDoc.exists && phoneDoc.data() != null) {
          considerUserMap(phoneDoc.data() as Map<String, dynamic>, phoneDoc.id);
        }

        final userSnap = await uRef
            .where('phone', whereIn: phoneCandidates)
            .get(const GetOptions(source: Source.server))
            .catchError((_) => uRef.where('phone', whereIn: phoneCandidates).get());
        for (final doc in userSnap.docs) {
          considerUserMap(doc.data() as Map<String, dynamic>, doc.id);
        }

        // Fallback scan if web saved phone under phoneNumber/mobile or formatted differently
        if (matchedUserMap == null) {
          final allUsersSnap = await uRef
              .get(const GetOptions(source: Source.server))
              .catchError((_) => uRef.get());
          for (final doc in allUsersSnap.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final docPhone = (data['phone'] ??
                    data['phoneNumber'] ??
                    data['mobile'] ??
                    data['contactPhone'] ??
                    '')
                .toString();
            if (normalizePhone10(docPhone) == last10) {
              considerUserMap(data, doc.id);
            }
          }
        }
      } catch (e) {
        debugPrint('Error looking up seller in users collection: $e');
      }
    }

    // 2. Lookup in 'nurseries' collection from server
    if (nRef != null) {
      try {
        final linkedNurseryId =
            (matchedUserMap?['assignedNurseryId'] ?? matchedUserMap?['nurseryId'] ?? '')
                .toString()
                .trim();

        if (linkedNurseryId.isNotEmpty) {
          final nDoc = await nRef
              .doc(linkedNurseryId)
              .get(const GetOptions(source: Source.server))
              .catchError((_) => nRef.doc(linkedNurseryId).get());
          if (nDoc.exists && nDoc.data() != null) {
            final data = nDoc.data() as Map<String, dynamic>;
            matchedNursery = Nursery.fromMap(data, nDoc.id);
            nurseryRawPassword = extractPassword(data);
          }
        }

        if (matchedNursery == null) {
          final nSnap = await nRef
              .where('phone', whereIn: phoneCandidates)
              .get(const GetOptions(source: Source.server))
              .catchError((_) => nRef.where('phone', whereIn: phoneCandidates).get());
          if (nSnap.docs.isNotEmpty) {
            final doc = nSnap.docs.first;
            final data = doc.data() as Map<String, dynamic>;
            matchedNursery = Nursery.fromMap(data, doc.id);
            nurseryRawPassword = extractPassword(data);
          }
        }

        // Fallback scan across phone/phoneNumber/mobile/whatsapp/additionalPhones
        if (matchedNursery == null) {
          final allNurseriesSnap = await nRef
              .get(const GetOptions(source: Source.server))
              .catchError((_) => nRef.get());
          final linkedUid = (matchedUserMap?['uid'] ?? '').toString().trim();
          for (final doc in allNurseriesSnap.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final parsed = Nursery.fromMap(data, doc.id);
            final matchesPhone = normalizePhone10(parsed.phone) == last10 ||
                normalizePhone10(parsed.whatsapp) == last10 ||
                parsed.additionalPhones.any((p) => normalizePhone10(p) == last10);
            final matchesUid = linkedUid.isNotEmpty && parsed.ownerUid == linkedUid;
            if (matchesPhone || matchesUid) {
              matchedNursery = parsed;
              nurseryRawPassword = extractPassword(data);
              break;
            }
          }
        }
      } catch (e) {
        debugPrint('Error looking up seller in nurseries collection: $e');
      }
    }

    return SellerLoginLookupResult(
      userMap: matchedUserMap,
      nursery: matchedNursery,
      nurseryRawPassword: nurseryRawPassword,
    );
  }

  /// Stream of registered users
  Stream<List<Map<String, dynamic>>> streamUsers() {
    final ref = usersRef;
    if (ref == null) return const Stream.empty();
    return ref.snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => !doc.id.startsWith("phone_"))
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    }).handleError((error) {
      debugPrint('Firestore streamUsers error: $error');
      return <Map<String, dynamic>>[];
    });
  }

  // ================= ENQUIRIES =================

  Future<void> saveEnquiry(FarmerEnquiry enquiry) async {
    final ref = _enquiriesRef;
    if (ref == null) return;
    try {
      await ref.doc(enquiry.id).set(enquiry.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving enquiry to Firestore: $e');
    }
  }

  Stream<List<FarmerEnquiry>> streamEnquiries() {
    final ref = _enquiriesRef;
    if (ref == null) return const Stream.empty();
    return ref.orderBy('timestamp', descending: true).limit(50).snapshots().map((snap) {
      return snap.docs
          .map((doc) => FarmerEnquiry.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<List<FarmerEnquiry>> fetchEnquiries() async {
    final ref = _enquiriesRef;
    if (ref == null) return [];
    try {
      final snap = await ref.orderBy('timestamp', descending: true).limit(50).get();
      return snap.docs
          .map((doc) => FarmerEnquiry.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      debugPrint('Error fetching enquiries from Firestore: $e');
      return [];
    }
  }

  // ================= ANALYTICS =================

  /// Increment analytics counter atomically using FieldValue.increment
  Future<void> trackEvent({
    required String nurseryId,
    bool isProfileView = false,
    bool isPlantDetailView = false,
    bool isWhatsappClick = false,
    bool isCallClick = false,
    bool isBulkEnquiry = false,
  }) async {
    final ref = _analyticsRef;
    if (ref == null || nurseryId.isEmpty) return;

    try {
      final Map<String, dynamic> updateData = {
        'nurseryId': nurseryId,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      if (isProfileView) updateData['profileViews'] = FieldValue.increment(1);
      if (isPlantDetailView) updateData['plantDetailViews'] = FieldValue.increment(1);
      if (isWhatsappClick) updateData['whatsappClicks'] = FieldValue.increment(1);
      if (isCallClick) updateData['callClicks'] = FieldValue.increment(1);
      if (isBulkEnquiry) updateData['bulkEnquiries'] = FieldValue.increment(1);

      await ref.doc(nurseryId).set(updateData, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error recording analytics in Firestore: $e');
    }
  }

  Future<NurseryAnalytics?> getNurseryAnalytics(String nurseryId) async {
    final ref = _analyticsRef;
    if (ref == null || nurseryId.isEmpty) return null;
    try {
      final doc = await ref.doc(nurseryId).get();
      if (doc.exists && doc.data() != null) {
        return NurseryAnalytics.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      debugPrint('Error fetching analytics from Firestore: $e');
    }
    return null;
  }

  Stream<NurseryAnalytics?> streamNurseryAnalytics(String nurseryId) {
    final ref = _analyticsRef;
    if (ref == null || nurseryId.isEmpty) return Stream.value(null);
    return ref.doc(nurseryId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return NurseryAnalytics.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  // ================= REPORTS =================

  Future<void> submitReport(CustomerReport report) async {
    final ref = _reportsRef;
    if (ref == null) return;
    try {
      await ref.doc(report.id).set(report.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error submitting report to Firestore: $e');
    }
  }

  Future<List<CustomerReport>> getReportsOnce() async {
    final ref = _reportsRef;
    if (ref == null) return [];
    try {
      final snapshot = await ref.orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) {
        return CustomerReport.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching reports from Firestore: $e');
      return [];
    }
  }

  Future<void> updateReportStatus(String reportId, ReportStatus status, [String? notes]) async {
    final ref = _reportsRef;
    if (ref == null) return;
    try {
      final data = <String, dynamic>{
        'status': status.name,
      };
      if (notes != null) data['adminNotes'] = notes;
      await ref.doc(reportId).update(data);
    } catch (e) {
      debugPrint('Error updating report status in Firestore: $e');
    }
  }

  // ================= FAVORITES =================

  Future<void> saveUserFavorites(String userUid, List<String> plantIds, List<String> nurseryIds) async {
    final ref = _favoritesRef;
    if (ref == null || userUid.isEmpty) return;
    try {
      await ref.doc(userUid).set({
        'userUid': userUid,
        'favoritePlantIds': plantIds,
        'favoriteNurseryIds': nurseryIds,
        'updatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving favorites to Firestore: $e');
    }
  }

  Future<Map<String, List<String>>> getUserFavorites(String userUid) async {
    final ref = _favoritesRef;
    if (ref == null || userUid.isEmpty) return {'plants': [], 'nurseries': []};
    try {
      final doc = await ref.doc(userUid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'plants': List<String>.from(data['favoritePlantIds'] ?? []),
          'nurseries': List<String>.from(data['favoriteNurseryIds'] ?? []),
        };
      }
    } catch (e) {
      debugPrint('Error getting favorites from Firestore: $e');
    }
    return {'plants': [], 'nurseries': []};
  }

  // ==================== ADVERTISEMENT METHODS ====================

  /// Real-time stream of all advertisements from Firestore
  Stream<List<Advertisement>> streamAdvertisements() {
    final ref = _advertisementsRef;
    if (ref == null) return const Stream.empty();

    return ref.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Advertisement.fromMap(data, doc.id);
      }).toList();
      // Sort by priority (ascending) and creation date (newest first)
      list.sort((a, b) {
        final prio = a.priority.compareTo(b.priority);
        if (prio != 0) return prio;
        return b.createdAt.compareTo(a.createdAt);
      });
      return list;
    }).handleError((error) {
      debugPrint('Firestore streamAdvertisements error: $error');
      return <Advertisement>[];
    });
  }

  /// Fetch advertisements once
  Future<List<Advertisement>> getAdvertisementsOnce() async {
    final ref = _advertisementsRef;
    if (ref == null) return [];
    try {
      final snapshot = await ref.get();
      final list = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Advertisement.fromMap(data, doc.id);
      }).toList();
      list.sort((a, b) {
        final prio = a.priority.compareTo(b.priority);
        if (prio != 0) return prio;
        return b.createdAt.compareTo(a.createdAt);
      });
      return list;
    } catch (e) {
      debugPrint('Error getting advertisements: $e');
      return [];
    }
  }

  /// Create or update an advertisement
  Future<bool> saveAdvertisement(Advertisement ad) async {
    final ref = _advertisementsRef;
    if (ref == null) return false;
    try {
      if (ad.id.isEmpty) {
        await ref.add(ad.toMap());
      } else {
        await ref.doc(ad.id).set(ad.toMap(), SetOptions(merge: true));
      }
      return true;
    } catch (e) {
      debugPrint('Error saving advertisement: $e');
      return false;
    }
  }

  /// Toggle advertisement active status
  Future<bool> toggleAdvertisementStatus(String adId, bool isActive) async {
    final ref = _advertisementsRef;
    if (ref == null || adId.isEmpty) return false;
    try {
      await ref.doc(adId).update({'isActive': isActive});
      return true;
    } catch (e) {
      debugPrint('Error toggling advertisement status: $e');
      return false;
    }
  }

  /// Delete an advertisement
  Future<bool> deleteAdvertisement(String adId) async {
    final ref = _advertisementsRef;
    if (ref == null || adId.isEmpty) return false;
    try {
      await ref.doc(adId).delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting advertisement: $e');
      return false;
    }
  }
}
