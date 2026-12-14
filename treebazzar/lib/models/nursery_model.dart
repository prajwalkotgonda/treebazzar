import '../l10n/app_strings.dart';
import '../l10n/app_catalog.dart';
import '../services/location_helper.dart';

enum NurseryStatus { pending, approved, rejected, suspended }

class Nursery {
  final String id;
  final String ownerUid;
  final String nurseryName;
  final String? nurseryNameEn;
  final String ownerName;
  final String? ownerNameEn;
  final String phone;
  final String whatsapp;
  final List<String> additionalPhones;
  final String address;
  final String? addressEn;
  final String city;
  final String? cityEn;
  final String district;
  final String state;
  final String? stateEn;
  final String country;
  final String? countryEn;
  final double latitude;
  final double longitude;
  final List<String> nurseryImages;
  final NurseryStatus status;
  final String? rejectionReason;
  final double rating;
  final int reviewCount;
  final String openingHours;
  final String? openingHoursEn;
  final bool _isVerified;
  final String bio;
  final String? bioEn;
  final String establishedYear;
  final List<String> specialties;
  final List<String> sellerCategoryIds;
  final bool deliveryAvailable;

  Nursery({
    required this.id,
    required this.ownerUid,
    required this.nurseryName,
    this.nurseryNameEn,
    required this.ownerName,
    this.ownerNameEn,
    required this.phone,
    required this.whatsapp,
    this.additionalPhones = const [],
    required this.address,
    this.addressEn,
    required this.city,
    this.cityEn,
    required this.district,
    this.state = "महाराष्ट्र",
    this.stateEn = "Maharashtra",
    this.country = "भारत",
    this.countryEn = "India",
    required this.latitude,
    required this.longitude,
    required this.nurseryImages,
    this.status = NurseryStatus.pending,
    this.rejectionReason,
    this.rating = 4.5,
    this.reviewCount = 12,
    this.openingHours = "सकाळी ८:०० ते संध्याकाळी ७:००",
    this.openingHoursEn,
    bool isVerified = false,
    this.bio = "आमच्याकडे सर्व प्रकारची दर्जेदार, खात्रीशीर रोपे व कलमे मिळतील.",
    this.bioEn,
    this.establishedYear = "2018",
    this.specialties = const ["कलमी रोपे", "फुलझाडे", "शेती सल्ला"],
    this.sellerCategoryIds = const [],
    this.deliveryAvailable = true,
  }) : _isVerified = isVerified;

  bool get isApproved => status == NurseryStatus.approved;
  bool get isSuspended => status == NurseryStatus.suspended;
  bool get isPending => status == NurseryStatus.pending;
  bool get isRejected => status == NurseryStatus.rejected;
  bool get isVerified => _isVerified && isApproved;

  /// All distinct call numbers for this nursery (primary phone first, then additional numbers).
  List<String> get allCallNumbers => _dedupeNumbers([phone, ...additionalPhones]);

  /// All distinct WhatsApp numbers for this nursery (primary WhatsApp/phone first, then additional numbers).
  List<String> get allWhatsAppNumbers => _dedupeNumbers([
        whatsapp.trim().isNotEmpty ? whatsapp : phone,
        ...additionalPhones,
      ]);

  static List<String> _dedupeNumbers(List<String> raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final entry in raw) {
      final trimmed = entry.trim();
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) continue;
      final key = digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
      if (seen.add(key)) {
        result.add(trimmed);
      }
    }
    return result;
  }

  String getName([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return nurseryName;
    if (lang == AppLanguage.en) {
      return (nurseryNameEn != null && nurseryNameEn!.isNotEmpty) ? nurseryNameEn! : nurseryName;
    }
    final tr = AppCatalog.get(lang, mr: nurseryName, en: nurseryNameEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (nurseryNameEn != null && nurseryNameEn!.isNotEmpty) ? nurseryNameEn! : nurseryName;
  }

  String getOwnerName([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return ownerName;
    if (lang == AppLanguage.en) {
      return (ownerNameEn != null && ownerNameEn!.isNotEmpty) ? ownerNameEn! : ownerName;
    }
    final tr = AppCatalog.get(lang, mr: ownerName, en: ownerNameEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (ownerNameEn != null && ownerNameEn!.isNotEmpty) ? ownerNameEn! : ownerName;
  }

  String getAddress([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return address;
    if (lang == AppLanguage.en) {
      return (addressEn != null && addressEn!.isNotEmpty) ? addressEn! : address;
    }
    final tr = AppCatalog.get(lang, mr: address, en: addressEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (addressEn != null && addressEn!.isNotEmpty) ? addressEn! : address;
  }

  String getCity([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return city;
    if (lang == AppLanguage.en) {
      return (cityEn != null && cityEn!.isNotEmpty) ? cityEn! : city;
    }
    final tr = AppCatalog.get(lang, mr: city, en: cityEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (cityEn != null && cityEn!.isNotEmpty) ? cityEn! : city;
  }

  String getState([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return state;
    if (lang == AppLanguage.en) {
      return (stateEn != null && stateEn!.isNotEmpty) ? stateEn! : state;
    }
    final tr = AppCatalog.get(lang, mr: state, en: stateEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (stateEn != null && stateEn!.isNotEmpty) ? stateEn! : state;
  }

  String getCountry([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return country;
    if (lang == AppLanguage.en) {
      return (countryEn != null && countryEn!.isNotEmpty) ? countryEn! : country;
    }
    final tr = AppCatalog.get(lang, mr: country, en: countryEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (countryEn != null && countryEn!.isNotEmpty) ? countryEn! : country;
  }

  String getBio([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return bio;
    if (lang == AppLanguage.en) {
      return (bioEn != null && bioEn!.isNotEmpty) ? bioEn! : bio;
    }
    final tr = AppCatalog.get(lang, mr: bio, en: bioEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return (bioEn != null && bioEn!.isNotEmpty) ? bioEn! : bio;
  }

  String getOpeningHours([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return openingHours;
    if (lang == AppLanguage.en && openingHoursEn != null && openingHoursEn!.isNotEmpty) {
      return openingHoursEn!;
    }
    final tr = AppCatalog.get(lang, mr: openingHours, en: openingHoursEn ?? "8:00 AM - 7:00 PM");
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateOpeningHours(openingHours, lang);
  }

  /// Returns the primary banner/cover image.
  /// If the nursery has an uploaded photo, returns it.
  /// Otherwise generates a distinct natural nursery cover based on the nursery id so no two nurseries look identical.
  String get primaryBannerImage {
    if (nurseryImages.isNotEmpty) {
      final img = nurseryImages.first.trim();
      if (img.isNotEmpty && !img.contains("photo-1585320806297-9794b3e4eeae")) {
        return img;
      }
    }
    const defaultCovers = [
      "https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=800",
      "https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=800",
      "https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=800",
      "https://images.unsplash.com/photo-1463936575829-25148e1db1b8?w=800",
      "https://images.unsplash.com/photo-1592150621744-aca64f48394a?w=800",
      "https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=800",
      "https://images.unsplash.com/photo-1508873696983-2df5293cb32f?w=800",
      "https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800",
      "https://images.unsplash.com/photo-1501004318641-b39e6451bec6?w=800",
      "https://images.unsplash.com/photo-1470058869958-2a77ade41c02?w=800",
      "https://images.unsplash.com/photo-1530836369250-ef72a3f5cda8?w=800",
      "https://images.unsplash.com/photo-1466692476868-aef1dfb1e735?w=800",
      "https://images.unsplash.com/photo-1523348837708-15d4a09cfac2?w=800",
      "https://images.unsplash.com/photo-1512428559087-560fa5ceab42?w=800",
      "https://images.unsplash.com/photo-1500651230702-0e2d8a49d4ad?w=800",
    ];
    int hash = 5381;
    final seed = "$id-$nurseryName-$phone";
    for (int i = 0; i < seed.length; i++) {
      hash = ((hash << 5) + hash) + seed.codeUnitAt(i);
    }
    final idx = hash.abs() % defaultCovers.length;
    return defaultCovers[idx];
  }

  Nursery copyWith({
    String? id,
    String? ownerUid,
    String? nurseryName,
    String? nurseryNameEn,
    String? ownerName,
    String? ownerNameEn,
    String? phone,
    String? whatsapp,
    List<String>? additionalPhones,
    String? address,
    String? addressEn,
    String? city,
    String? cityEn,
    String? district,
    String? state,
    String? stateEn,
    String? country,
    String? countryEn,
    double? latitude,
    double? longitude,
    List<String>? nurseryImages,
    NurseryStatus? status,
    String? rejectionReason,
    double? rating,
    int? reviewCount,
    String? openingHours,
    String? openingHoursEn,
    bool? isVerified,
    String? bio,
    String? bioEn,
    String? establishedYear,
    List<String>? specialties,
    List<String>? sellerCategoryIds,
    bool? deliveryAvailable,
  }) {
    return Nursery(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      nurseryName: nurseryName ?? this.nurseryName,
      nurseryNameEn: nurseryNameEn ?? this.nurseryNameEn,
      ownerName: ownerName ?? this.ownerName,
      ownerNameEn: ownerNameEn ?? this.ownerNameEn,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      additionalPhones: additionalPhones ?? this.additionalPhones,
      address: address ?? this.address,
      addressEn: addressEn ?? this.addressEn,
      city: city ?? this.city,
      cityEn: cityEn ?? this.cityEn,
      district: district ?? this.district,
      state: state ?? this.state,
      stateEn: stateEn ?? this.stateEn,
      country: country ?? this.country,
      countryEn: countryEn ?? this.countryEn,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      nurseryImages: nurseryImages ?? this.nurseryImages,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      openingHours: openingHours ?? this.openingHours,
      openingHoursEn: openingHoursEn ?? this.openingHoursEn,
      isVerified: isVerified ?? this.isVerified,
      bio: bio ?? this.bio,
      bioEn: bioEn ?? this.bioEn,
      establishedYear: establishedYear ?? this.establishedYear,
      specialties: specialties ?? this.specialties,
      sellerCategoryIds: sellerCategoryIds ?? this.sellerCategoryIds,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerUid': ownerUid,
      'nurseryName': nurseryName,
      'nurseryNameEn': nurseryNameEn,
      'ownerName': ownerName,
      'ownerNameEn': ownerNameEn,
      'phone': phone,
      'whatsapp': whatsapp,
      'additionalPhones': additionalPhones,
      'address': address,
      'addressEn': addressEn,
      'city': city,
      'cityEn': cityEn,
      'district': district,
      'state': state,
      'stateName': state,
      'stateEn': stateEn,
      'country': country,
      'countryEn': countryEn,
      'latitude': latitude,
      'longitude': longitude,
      'nurseryImages': nurseryImages,
      'status': status.name,
      'rejectionReason': rejectionReason,
      'rating': rating,
      'reviewCount': reviewCount,
      'openingHours': openingHours,
      'openingHoursEn': openingHoursEn,
      'isVerified': isVerified,
      'bio': bio,
      'bioEn': bioEn,
      'establishedYear': establishedYear,
      'specialties': specialties,
      'sellerCategoryIds': sellerCategoryIds,
      'deliveryAvailable': deliveryAvailable,
    };
  }

  factory Nursery.fromMap(Map<String, dynamic> map, [String? docId]) {
    NurseryStatus st = NurseryStatus.pending;
    final rawStatus = map['status'] ?? map['verificationStatus'] ?? map['approvalStatus'] ?? map['state'];
    final statusStr = rawStatus?.toString().toLowerCase().trim();

    final bool isRejectedExplicitly =
        map['isRejected'] == true ||
        map['rejected'] == true ||
        statusStr == 'rejected' ||
        statusStr == 'reject' ||
        statusStr == 'declined';

    final bool isSuspendedExplicitly =
        map['isSuspended'] == true ||
        map['suspended'] == true ||
        statusStr == 'suspended' ||
        statusStr == 'suspend' ||
        statusStr == 'blocked';

    final bool isExpiredExplicitly =
        (map['isExpired'] == true ||
            map['expired'] == true ||
            statusStr == 'expired' ||
            statusStr == 'trial_expired' ||
            statusStr == 'trialexpired') &&
        (map['isPremium'] != true && map['premium'] != true && map['planApproved'] != true);

    final bool isApprovedExplicitly =
        map['isApproved'] == true ||
        map['approved'] == true ||
        map['isVerified'] == true ||
        map['verified'] == true ||
        map['autoApproved'] == true ||
        map['autoApproval'] == true ||
        map['auto_approval'] == true ||
        map['isAutoApproved'] == true ||
        statusStr == 'approved' ||
        statusStr == 'approve' ||
        statusStr == 'accepted' ||
        statusStr == 'accept' ||
        statusStr == 'verified' ||
        statusStr == 'active' ||
        statusStr == 'success' ||
        statusStr == 'auto_approved' ||
        statusStr == 'autoapproved';

    // Business rule: Every newly registered nursery is in active free trial (or approved/auto-approved)
    // and MUST be visible to customers in the app until trial expires or admin suspends/rejects it.
    final bool isFreeTrialOrActive =
        statusStr == null ||
        statusStr.isEmpty ||
        statusStr == 'free_trial' ||
        statusStr == 'trial' ||
        statusStr == 'free trial' ||
        statusStr == 'trialactive' ||
        statusStr == 'trial_active' ||
        statusStr == 'pending' ||
        map['isTrialActive'] == true ||
        map['trialActive'] == true ||
        map['autoApproved'] == true ||
        map['autoApproval'] == true ||
        map['auto_approval'] == true ||
        map['isAutoApproved'] == true ||
        isApprovedExplicitly;

    if (!isRejectedExplicitly && !isSuspendedExplicitly && !isExpiredExplicitly && isFreeTrialOrActive) {
      st = NurseryStatus.approved;
    } else if (isRejectedExplicitly) {
      st = NurseryStatus.rejected;
    } else if (isSuspendedExplicitly || isExpiredExplicitly) {
      st = NurseryStatus.suspended;
    }

    final bool verifiedFlag = (map['isVerified'] == true || map['verified'] == true || st == NurseryStatus.approved);

    final rawNurseryName = (map['nurseryName'] ?? map['name'] ?? map['businessName'] ?? map['nursery_name'] ?? '').toString().trim();
    final effectiveNurseryName = rawNurseryName.isNotEmpty
        ? rawNurseryName
        : ((map['ownerName'] ?? map['owner'] ?? '').toString().trim().isNotEmpty
            ? '${(map['ownerName'] ?? map['owner'])} रोपवाटिका'
            : 'रोपवाटिका');

    final rawOwnerName = (map['ownerName'] ?? map['owner'] ?? map['userName'] ?? '').toString().trim();
    final rawPhone = (map['phone'] ?? map['phoneNumber'] ?? map['mobile'] ?? map['contactPhone'] ?? '').toString().trim();
    final rawWhatsapp = (map['whatsapp'] ?? map['whatsappNumber'] ?? rawPhone).toString().trim();
    final rawCity = (map['city'] ?? map['town'] ?? map['location'] ?? '').toString().trim();
    final rawDistrict = (map['district'] ?? '').toString().trim();
    final rawAddress = (map['address'] ?? map['fullAddress'] ?? '').toString().trim();

    List<String> imagesList = [];
    if (map['nurseryImages'] is List && (map['nurseryImages'] as List).isNotEmpty) {
      imagesList = List<String>.from(map['nurseryImages']);
    } else if (map['images'] is List && (map['images'] as List).isNotEmpty) {
      imagesList = List<String>.from(map['images']);
    } else if (map['image'] != null && map['image'].toString().trim().isNotEmpty) {
      imagesList = [map['image'].toString().trim()];
    } else if (map['photoUrl'] != null && map['photoUrl'].toString().trim().isNotEmpty) {
      imagesList = [map['photoUrl'].toString().trim()];
    }

    List<String> parseStringList(dynamic val) {
      if (val is List) {
        return val
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
      if (val is String && val.trim().isNotEmpty) {
        return val
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    List<String> rawSpecialties = parseStringList(map['specialties']);
    if (rawSpecialties.isEmpty) {
      rawSpecialties = parseStringList(map['facilities']);
    }
    if (rawSpecialties.isEmpty) {
      rawSpecialties = parseStringList(map['categories']);
    }
    if (rawSpecialties.isEmpty) {
      rawSpecialties = parseStringList(map['categoryNames']);
    }
    if (rawSpecialties.isEmpty) {
      rawSpecialties = parseStringList(map['category']);
    }
    if (rawSpecialties.isEmpty) {
      rawSpecialties = const ["कलमी रोपे"];
    }

    List<String> rawCategoryIds = parseStringList(map['sellerCategoryIds']);
    if (rawCategoryIds.isEmpty) {
      rawCategoryIds = parseStringList(map['categoryIds']);
    }
    if (rawCategoryIds.isEmpty) {
      rawCategoryIds = parseStringList(map['categoryId']);
    }

    List<String> rawAdditionalPhones = parseStringList(map['additionalPhones']);
    if (rawAdditionalPhones.isEmpty) {
      rawAdditionalPhones = parseStringList(map['extraPhones']);
    }
    if (rawAdditionalPhones.isEmpty) {
      rawAdditionalPhones = parseStringList(map['salesPhones']);
    }

    return Nursery(
      id: docId ?? map['id'] ?? '',
      ownerUid: (map['ownerUid'] ?? map['uid'] ?? '').toString(),
      nurseryName: effectiveNurseryName,
      nurseryNameEn: map['nurseryNameEn'],
      ownerName: rawOwnerName,
      ownerNameEn: map['ownerNameEn'],
      phone: rawPhone,
      whatsapp: rawWhatsapp.isNotEmpty ? rawWhatsapp : rawPhone,
      additionalPhones: rawAdditionalPhones,
      address: rawAddress,
      addressEn: map['addressEn'],
      city: rawCity,
      cityEn: map['cityEn'],
      district: rawDistrict,
      state: (map['stateName'] ?? map['stateRegion'] ?? ((map['state'] is String && map['state'] != 'approved' && map['state'] != 'pending' && map['state'] != 'rejected' && map['state'] != 'suspended') ? map['state'] : null) ?? 'महाराष्ट्र').toString(),
      stateEn: map['stateEn']?.toString() ?? 'Maharashtra',
      country: (map['country'] ?? 'भारत').toString(),
      countryEn: (map['countryEn'] ?? 'India').toString(),
      latitude: LocationHelper.getEffectiveCoordinates(
        latitude: (map['latitude'] is num) ? (map['latitude'] as num).toDouble() : 0.0,
        longitude: (map['longitude'] is num) ? (map['longitude'] as num).toDouble() : 0.0,
        city: rawCity,
        district: rawDistrict,
        address: rawAddress,
      ).latitude,
      longitude: LocationHelper.getEffectiveCoordinates(
        latitude: (map['latitude'] is num) ? (map['latitude'] as num).toDouble() : 0.0,
        longitude: (map['longitude'] is num) ? (map['longitude'] as num).toDouble() : 0.0,
        city: rawCity,
        district: rawDistrict,
        address: rawAddress,
      ).longitude,
      nurseryImages: imagesList,
      status: st,
      rejectionReason: map['rejectionReason'],
      rating: (map['rating'] is num) ? (map['rating'] as num).toDouble() : 4.5,
      reviewCount: (map['reviewCount'] is num) ? (map['reviewCount'] as num).toInt() : 0,
      openingHours: map['openingHours'] ?? 'सकाळी ८:०० ते संध्याकाळी ७:००',
      openingHoursEn: map['openingHoursEn'],
      isVerified: verifiedFlag && st == NurseryStatus.approved,
      bio: map['bio'] ?? '',
      bioEn: map['bioEn'],
      establishedYear: map['establishedYear']?.toString() ?? '2018',
      specialties: rawSpecialties,
      sellerCategoryIds: rawCategoryIds,
      deliveryAvailable: map['deliveryAvailable'] ?? true,
    );
  }
}
