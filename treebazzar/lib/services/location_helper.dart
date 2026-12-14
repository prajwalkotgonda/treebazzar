import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../l10n/app_strings.dart';

class UserLocation {
  final String cityNameMr;
  final String cityNameEn;
  final String subAreaMr;
  final String subAreaEn;
  final double latitude;
  final double longitude;
  final bool isLiveGps;

  const UserLocation({
    required this.cityNameMr,
    required this.cityNameEn,
    required this.subAreaMr,
    required this.subAreaEn,
    required this.latitude,
    required this.longitude,
    this.isLiveGps = false,
  });

  // Backward compatibility getters
  String get cityName => cityNameMr;
  String get subArea => subAreaMr;

  String getCityName([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == false ? AppLanguage.en : AppLanguage.mr);
    return LocationHelper.getLocalizedCityName(cityNameEn, lang, fallbackMr: cityNameMr);
  }
  String getSubArea([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == false ? AppLanguage.en : AppLanguage.mr);
    final isMr = lang == AppLanguage.mr || lang == AppLanguage.hi;
    final res = isMr ? subAreaMr : subAreaEn;
    if (res.contains("GPS")) return "";
    return res;
  }

  UserLocation copyWith({
    String? cityNameMr,
    String? cityNameEn,
    String? subAreaMr,
    String? subAreaEn,
    double? latitude,
    double? longitude,
    bool? isLiveGps,
  }) {
    return UserLocation(
      cityNameMr: cityNameMr ?? this.cityNameMr,
      cityNameEn: cityNameEn ?? this.cityNameEn,
      subAreaMr: subAreaMr ?? this.subAreaMr,
      subAreaEn: subAreaEn ?? this.subAreaEn,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isLiveGps: isLiveGps ?? this.isLiveGps,
    );
  }
}

enum LocationErrorType {
  none,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

class LocationResult {
  final UserLocation? location;
  final bool isSuccess;
  final LocationErrorType errorType;
  final String? errorMessageMr;
  final String? errorMessageEn;

  const LocationResult({
    this.location,
    this.isSuccess = false,
    this.errorType = LocationErrorType.none,
    this.errorMessageMr,
    this.errorMessageEn,
  });

  String getErrorMessage(bool isMr) =>
      isMr ? (errorMessageMr ?? "अडचण आली") : (errorMessageEn ?? "An error occurred");
}

class LocationHelper {
  static const UserLocation unresolvedLocation = UserLocation(
    cityNameMr: "लोकेशन निवडा",
    cityNameEn: "Select Location",
    subAreaMr: "",
    subAreaEn: "",
    latitude: 0.0,
    longitude: 0.0,
    isLiveGps: false,
  );

  // Preset popular locations for easy switching/testing
  static const List<UserLocation> presetLocations = [
    UserLocation(
      cityNameMr: "सांगली",
      cityNameEn: "Sangli",
      subAreaMr: "कवलापूर / विजयनगर",
      subAreaEn: "Kavalapur / Vijaynagar",
      latitude: 16.8524,
      longitude: 74.5815,
      isLiveGps: false,
    ),
    UserLocation(
      cityNameMr: "मिरज",
      cityNameEn: "Miraj",
      subAreaMr: "मार्केट यार्ड रोड",
      subAreaEn: "Market Yard Road",
      latitude: 16.8273,
      longitude: 74.6436,
      isLiveGps: false,
    ),
    UserLocation(
      cityNameMr: "तासगाव",
      cityNameEn: "Tasgaon",
      subAreaMr: "एस. टी. स्टँड परिसर",
      subAreaEn: "S. T. Stand Area",
      latitude: 17.0345,
      longitude: 74.6033,
      isLiveGps: false,
    ),
    UserLocation(
      cityNameMr: "कोल्हापूर",
      cityNameEn: "Kolhapur",
      subAreaMr: "शाहूपुरी / ताराबाई पार्क",
      subAreaEn: "Shahupuri / Tarabai Park",
      latitude: 16.7050,
      longitude: 74.2433,
      isLiveGps: false,
    ),
    UserLocation(
      cityNameMr: "पुणे",
      cityNameEn: "Pune",
      subAreaMr: "हडपसर / सिंहगड रोड",
      subAreaEn: "Hadapsar / Sinhagad Road",
      latitude: 18.5204,
      longitude: 73.8567,
      isLiveGps: false,
    ),
  ];

  /// Multilingual translations for popular and surrounding cities
  static final Map<String, Map<AppLanguage, String>> _cityTranslations = {
    "sangli": {
      AppLanguage.en: "Sangli",
      AppLanguage.mr: "सांगली",
      AppLanguage.hi: "सांगली",
      AppLanguage.gu: "સાંગલી",
      AppLanguage.kn: "ಸಾಂಗ್ಲಿ",
      AppLanguage.ta: "சாங்லி",
    },
    "miraj": {
      AppLanguage.en: "Miraj",
      AppLanguage.mr: "मिरज",
      AppLanguage.hi: "मिरज",
      AppLanguage.gu: "મિરજ",
      AppLanguage.kn: "ಮಿರಾಜ್",
      AppLanguage.ta: "மிராஜ்",
    },
    "kolhapur": {
      AppLanguage.en: "Kolhapur",
      AppLanguage.mr: "कोल्हापूर",
      AppLanguage.hi: "कोल्हापुर",
      AppLanguage.gu: "કોલ્હાપુર",
      AppLanguage.kn: "ಕೊಲ್ಹಾಪುರ",
      AppLanguage.ta: "கோலாப்பூர்",
    },
    "satara": {
      AppLanguage.en: "Satara",
      AppLanguage.mr: "सातारा",
      AppLanguage.hi: "सतारा",
      AppLanguage.gu: "સાતારા",
      AppLanguage.kn: "ಸತಾರಾ",
      AppLanguage.ta: "சதாரா",
    },
    "pune": {
      AppLanguage.en: "Pune",
      AppLanguage.mr: "पुणे",
      AppLanguage.hi: "पुणे",
      AppLanguage.gu: "પુણે",
      AppLanguage.kn: "ಪುಣೆ",
      AppLanguage.ta: "புனே",
    },
    "mumbai": {
      AppLanguage.en: "Mumbai",
      AppLanguage.mr: "मुंबई",
      AppLanguage.hi: "मुंबई",
      AppLanguage.gu: "મુંબઈ",
      AppLanguage.kn: "ಮುಂಬೈ",
      AppLanguage.ta: "மும்பை",
    },
    "solapur": {
      AppLanguage.en: "Solapur",
      AppLanguage.mr: "सोलापूर",
      AppLanguage.hi: "सोलापुर",
      AppLanguage.gu: "સોલાપુર",
      AppLanguage.kn: "ಸೋಲಾಪುರ",
      AppLanguage.ta: "சோலாப்பூர்",
    },
    "nashik": {
      AppLanguage.en: "Nashik",
      AppLanguage.mr: "नाशिक",
      AppLanguage.hi: "नासिक",
      AppLanguage.gu: "નાસિક",
      AppLanguage.kn: "ನಾಸಿಕ್",
      AppLanguage.ta: "நாசிக்",
    },
    "nagpur": {
      AppLanguage.en: "Nagpur",
      AppLanguage.mr: "नागपूर",
      AppLanguage.hi: "नागपुर",
      AppLanguage.gu: "નાગપુર",
      AppLanguage.kn: "ನಾಗಪುರ",
      AppLanguage.ta: "நாக்பூர்",
    },
    "tasgaon": {
      AppLanguage.en: "Tasgaon",
      AppLanguage.mr: "तासगाव",
      AppLanguage.hi: "तासगांव",
      AppLanguage.gu: "તાસગાવ",
      AppLanguage.kn: "ತಾಸ್‌ಗಾಂವ್",
      AppLanguage.ta: "தாஸ்கான்",
    },
    "karad": {
      AppLanguage.en: "Karad",
      AppLanguage.mr: "कराड",
      AppLanguage.hi: "कराड",
      AppLanguage.gu: "કરાડ",
      AppLanguage.kn: "ಕರಾಡ್",
      AppLanguage.ta: "கராட்",
    },
    "islampur": {
      AppLanguage.en: "Islampur",
      AppLanguage.mr: "इस्लामपूर",
      AppLanguage.hi: "इस्लामपुर",
      AppLanguage.gu: "ઇસ્લામપુર",
      AppLanguage.kn: "ಇಸ್ಲಾಂಪುರ",
      AppLanguage.ta: "இஸ்லாம்பூர்",
    },
    "ichalkaranji": {
      AppLanguage.en: "Ichalkaranji",
      AppLanguage.mr: "इचलकरंजी",
      AppLanguage.hi: "इचलकरंजी",
      AppLanguage.gu: "ઇચલકરંજી",
      AppLanguage.kn: "ಇಚಲಕರಂಜಿ",
      AppLanguage.ta: "இசல்கரஞ்சி",
    },
    "bengaluru": {
      AppLanguage.en: "Bengaluru",
      AppLanguage.mr: "बंगळुरू",
      AppLanguage.hi: "बेंगलुरु",
      AppLanguage.gu: "બેંગલુરુ",
      AppLanguage.kn: "ಬೆಂಗಳೂರು",
      AppLanguage.ta: "பெங்களூரு",
    },
    "ahmedabad": {
      AppLanguage.en: "Ahmedabad",
      AppLanguage.mr: "अहमदाबाद",
      AppLanguage.hi: "अहमदाबाद",
      AppLanguage.gu: "અમદાવાદ",
      AppLanguage.kn: "ಅಹಮದಾಬಾದ್",
      AppLanguage.ta: "அகமதாபாத்",
    },
    "hyderabad": {
      AppLanguage.en: "Hyderabad",
      AppLanguage.mr: "हैदराबाद",
      AppLanguage.hi: "हैदराबाद",
      AppLanguage.gu: "હૈદરાબાદ",
      AppLanguage.kn: "ಹೈದರಾಬಾದ್",
      AppLanguage.ta: "ஹைதராபாத்",
    },
  };

  /// Cleans municipal or corporation noise into a clean, human-friendly city name
  static String cleanCityName(String raw) {
    var name = raw.trim();
    if (name.isEmpty) return "";

    final lower = name.toLowerCase();
    if (lower.contains("sangli")) return "Sangli";
    if (lower.contains("miraj")) return "Miraj";
    if (lower.contains("kolhapur")) return "Kolhapur";
    if (lower.contains("satara")) return "Satara";
    if (lower.contains("pune")) return "Pune";
    if (lower.contains("pimpri") || lower.contains("chinchwad")) return "Pune";
    if (lower.contains("mumbai") || lower.contains("bombay")) return "Mumbai";
    if (lower.contains("bengaluru") || lower.contains("bangalore")) return "Bengaluru";
    if (lower.contains("ahmedabad")) return "Ahmedabad";
    if (lower.contains("solapur")) return "Solapur";
    if (lower.contains("nashik") || lower.contains("nasik")) return "Nashik";
    if (lower.contains("nagpur")) return "Nagpur";

    // Clean common administrative noise:
    name = name.replaceAll(
      RegExp(r'\s*(Municipal Corporation|City Municipal Council|Municipal Council|Corporation|City|District|Taluka|Tahsil)$', caseSensitive: false),
      '',
    ).trim();

    if (name.contains("-") && name.length > 15) {
      name = name.split("-").first.trim();
    }
    return name;
  }

  /// Returns localized city name for any supported language
  static String getLocalizedCityName(String cityEn, AppLanguage lang, {String? fallbackMr}) {
    final clean = cleanCityName(cityEn);
    final key = clean.toLowerCase();

    // 1. Direct multi-language translation lookup
    if (_cityTranslations.containsKey(key)) {
      final map = _cityTranslations[key]!;
      if (map.containsKey(lang)) {
        return map[lang]!;
      }
    }

    // 2. English
    if (lang == AppLanguage.en) {
      return clean.isNotEmpty ? clean : cityEn;
    }

    // 3. Marathi / Hindi fallback
    if (lang == AppLanguage.mr || lang == AppLanguage.hi) {
      if (_englishToMarathiCities.containsKey(key)) {
        return _englishToMarathiCities[key]!;
      }
      if (fallbackMr != null && fallbackMr.isNotEmpty && !fallbackMr.contains("GPS")) {
        return fallbackMr;
      }
    }

    return clean.isNotEmpty ? clean : cityEn;
  }

  static const Map<String, String> _englishToMarathiCities = {
    "sangli": "सांगली",
    "miraj": "मिरज",
    "tasgaon": "तासगाव",
    "kolhapur": "कोल्हापूर",
    "pune": "पुणे",
    "satara": "सातारा",
    "karad": "कराड",
    "islampur": "इस्लामपूर",
    "ururun islampur": "इस्लामपूर",
    "kavathe mahankal": "कवठे महांकाळ",
    "jat": "जत",
    "vita": "विटा",
    "khanapur": "खानापूर",
    "shirala": "शिराळा",
    "palus": "पलूस",
    "kadegaon": "कडेगाव",
    "solapur": "सोलापूर",
    "ichalkaranji": "इचलकरंजी",
    "jaysingpur": "जयसिंगपूर",
    "hatkanangle": "हातकणंगले",
    "gadhinglaj": "गडहिंग्लज",
    "panhala": "पन्हाळा",
    "kagal": "कागल",
    "shirol": "शिरोळ",
    "mumbai": "मुंबई",
    "thane": "ठाणे",
    "navi mumbai": "नवी मुंबई",
    "nashik": "नाशिक",
    "nagpur": "नागपूर",
    "aurangabad": "छत्रपती संभाजीनगर",
    "chhatrapati sambhajinagar": "छत्रपती संभाजीनगर",
    "ahmednagar": "अहिल्यानगर",
    "ahilyanagar": "अहिल्यानगर",
    "baramati": "बारामती",
    "wai": "वाई",
    "mahabaleshwar": "महाबळेश्वर",
    "chiplun": "चिपळूण",
    "ratnagiri": "रत्नागिरी",
    "sindhudurg": "सिंधुदुर्ग",
    "bengaluru": "बंगळुरू",
    "bangalore": "बंगळुरू",
    "hyderabad": "हैदराबाद",
    "begumpet": "हैदराबाद",
    "begumpeth": "हैदराबाद",
    "sawantwadi": "सावंतवाडी",
    "kudal": "कुडाळ",
    "kankavli": "कणकवली",
    "malvan": "मालवण",
    "vengurla": "वेंगुर्ला",
    "belagavi": "बेळगाव",
    "belgaum": "बेळगाव",
    "nipani": "निपाणी",
    "chikodi": "चिकोडी",
    "chandrapur": "चंद्रपूर",
    "yavatmal": "यवतमाळ",
    "wardha": "वर्धा",
    "bhandara": "भंडारा",
    "gondia": "गोंदिया",
    "gadchiroli": "गडचिरोली",
    "buldhana": "बुलढाणा",
    "washim": "वाशिम",
    "hingoli": "हिंगोली",
    "nandurbar": "नंदुरबार",
    "palghar": "पालघर",
    "raigad": "रायगड",
    "alibag": "अलिबाग",
    "panvel": "पनवेल",
    "latur": "लातूर",
    "beed": "बीड",
    "jalna": "जालना",
    "nanded": "नांदेड",
    "parbhani": "परभणी",
    "osmanabad": "धाराशिव",
    "dharashiv": "धाराशिव",
    "jalgaon": "जळगाव",
    "dhule": "धुळे",
    "amravati": "अमरावती",
    "akola": "अकोला",
    "sangamner": "संगमनेर",
    "rahuri": "राहुरी",
    "shirdi": "शिर्डी",
    "shrirampur": "श्रीरामपूर",
    "kopargaon": "कोपरगाव",
    "shirur": "शिरूर",
    "daund": "दौंड",
    "indapur": "इंदापूर",
    "junnar": "जुन्नर",
    "manchar": "मंचर",
    "pandharpur": "पंढरपूर",
    "barshi": "बार्शी",
    "sangola": "सांगोला",
    "akluj": "अकलूज",
    "goa": "गोवा",
    "panaji": "पणजी",
    "surat": "सुरत",
    "indore": "इंदूर",
    "delhi": "दिल्ली",
  };

  /// Fetches real live device GPS location using Geolocator and Geocoding
  static Future<LocationResult> fetchCurrentDeviceLocation() async {
    // Return early in test environments to avoid pending unmocked platform timers
    if (kDebugMode && !kIsWeb) {
      try {
        if (const bool.fromEnvironment('dart.vm.product') == false &&
            (RegExp(r'flutter_test').hasMatch(Platform.script.toString()) ||
                Platform.environment.containsKey('FLUTTER_TEST'))) {
          return const LocationResult(
            errorType: LocationErrorType.serviceDisabled,
            errorMessageMr: "Test environment",
            errorMessageEn: "Test environment",
          );
        }
      } catch (_) {}
    }

    try {
      // 1. Check if location services are enabled on the phone
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          errorType: LocationErrorType.serviceDisabled,
          errorMessageMr: "कृपया मोबाईलमधील GPS / लोकेशन चालू करा.",
          errorMessageEn: "Please turn on GPS / Location in phone settings.",
        );
      }

      // 2. Check and request location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            errorType: LocationErrorType.permissionDenied,
            errorMessageMr: "मोबाईल लोकेशनसाठी परवानगी आवश्यक आहे.",
            errorMessageEn: "Location permission is required.",
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          errorType: LocationErrorType.permissionDeniedForever,
          errorMessageMr: "लोकेशन परवानगी कायमची बंद आहे. कृपया ॲप सेटिंग्समध्ये जाऊन परवानगी द्या.",
          errorMessageEn: "Location permission permanently denied. Please enable in Settings.",
        );
      }

      // 3. Acquire GPS Position (high accuracy first, fallback to last known / network)
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (e) {
        debugPrint("High accuracy position timed out or failed: $e, checking last known position");
        position = await Geolocator.getLastKnownPosition();
        if (position == null) {
          try {
            position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.medium,
                timeLimit: Duration(seconds: 5),
              ),
            );
          } catch (e2) {
            debugPrint("Medium accuracy also failed: $e2");
          }
        }
      }

      if (position == null) {
        return const LocationResult(
          errorType: LocationErrorType.timeout,
          errorMessageMr: "मोबाईल लोकेशन शोधता आले नाही. कृपया पुन्हा प्रयत्न करा.",
          errorMessageEn: "Unable to detect mobile location. Please try again.",
        );
      }

      // 4. Reverse Geocoding to get City & Area names (never defaults to Sangli)
      String cityNameEn = "";
      String cityNameMr = "";
      String subAreaEn = "";
      String subAreaMr = "";

      if (!kIsWeb) {
        try {
          final geocoding = Geocoding();
          List<Placemark> placemarks = await geocoding.placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          );

          if (placemarks.isNotEmpty) {
            final place = placemarks.first;

            // Priority for city: locality -> subAdministrativeArea -> administrativeArea
            String rawCity = "";
            if (place.locality != null && place.locality!.trim().isNotEmpty) {
              rawCity = place.locality!.trim();
            } else if (place.subAdministrativeArea != null && place.subAdministrativeArea!.trim().isNotEmpty) {
              rawCity = place.subAdministrativeArea!.trim();
            } else if (place.administrativeArea != null && place.administrativeArea!.trim().isNotEmpty) {
              rawCity = place.administrativeArea!.trim();
            }

            final cleaned = cleanCityName(rawCity);
            if (cleaned.isNotEmpty) {
              cityNameEn = cleaned;
              final key = cleaned.toLowerCase();
              cityNameMr = _englishToMarathiCities[key] ?? cleaned;
            }

            // Sub-area / neighborhood
            final areaParts = <String>[];
            if (place.subLocality != null &&
                place.subLocality!.trim().isNotEmpty &&
                place.subLocality!.trim().toLowerCase() != cleaned.toLowerCase()) {
              areaParts.add(place.subLocality!.trim());
            }
            if (place.thoroughfare != null &&
                place.thoroughfare!.trim().isNotEmpty &&
                !areaParts.contains(place.thoroughfare!.trim())) {
              areaParts.add(place.thoroughfare!.trim());
            }

            if (areaParts.isNotEmpty) {
              subAreaEn = areaParts.join(", ");
              subAreaMr = areaParts.join(", ");
            }
          }
        } catch (geoError) {
          debugPrint("Native geocoding error: $geoError");
        }
      }

      // 4b. Web / fallback reverse geocoding via OpenStreetMap Nominatim
      if (cityNameEn.isEmpty) {
        final httpPlace = await _reverseGeocodeViaHttp(position.latitude, position.longitude);
        if (httpPlace != null) {
          cityNameEn = httpPlace.cityEn;
          cityNameMr = httpPlace.cityMr;
          subAreaEn = httpPlace.subArea;
          subAreaMr = httpPlace.subArea;
        }
      }

      // 4c. Offline / fallback nearest known city within 80 km
      if (cityNameEn.isEmpty) {
        final nearest = findNearestKnownCity(position.latitude, position.longitude, maxDistanceKm: 80.0);
        if (nearest != null) {
          cityNameEn = nearest.cityEn;
          cityNameMr = nearest.cityMr;
        }
      }

      // 4d. Last resort: coordinate label (never fake a wrong default city like Sangli)
      if (cityNameEn.isEmpty) {
        final coordLabel = "${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}";
        cityNameEn = coordLabel;
        cityNameMr = coordLabel;
      }

      final liveLocation = UserLocation(
        cityNameMr: cityNameMr,
        cityNameEn: cityNameEn,
        subAreaMr: subAreaMr,
        subAreaEn: subAreaEn,
        latitude: position.latitude,
        longitude: position.longitude,
        isLiveGps: true,
      );

      return LocationResult(
        location: liveLocation,
        isSuccess: true,
      );
    } catch (e) {
      return LocationResult(
        errorType: LocationErrorType.unknown,
        errorMessageMr: "लोकेशन एरर: $e",
        errorMessageEn: "Location error: $e",
      );
    }
  }

  /// Calculates Haversine distance in kilometers between two points
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusKm = 6371.0;

    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _deg2rad(double deg) {
    return deg * (pi / 180.0);
  }

  /// Formats distance nicely (e.g. "1.2 किमी दूर")
  static String formatDistance(double distanceInKm) {
    if (distanceInKm < 1.0) {
      final int meters = (distanceInKm * 1000).round();
      return "$meters मी. दूर";
    }
    return "${distanceInKm.toStringAsFixed(1)} किमी दूर";
  }

  // ==================== CITY & TALUKA COORDINATES ENGINE ====================

  /// Verified GPS coordinates dictionary for major cities, towns, and agricultural nursery hubs
  static const Map<String, ({double lat, double lon})> cityCoordinates = {
    // Sangli District
    "सांगली": (lat: 16.8524, lon: 74.5815),
    "sangli": (lat: 16.8524, lon: 74.5815),
    "कवलापूर": (lat: 16.8683, lon: 74.6558),
    "kavalapur": (lat: 16.8683, lon: 74.6558),
    "मिरज": (lat: 16.8273, lon: 74.6436),
    "miraj": (lat: 16.8273, lon: 74.6436),
    "तासगाव": (lat: 17.0345, lon: 74.6033),
    "tasgaon": (lat: 17.0345, lon: 74.6033),
    "इस्लामपूर": (lat: 17.0519, lon: 74.2662),
    "islampur": (lat: 17.0519, lon: 74.2662),
    "वाळवा": (lat: 17.0333, lon: 74.2500),
    "walwa": (lat: 17.0333, lon: 74.2500),
    "विटा": (lat: 17.2758, lon: 74.5381),
    "vita": (lat: 17.2758, lon: 74.5381),
    "खानापूर": (lat: 17.2500, lon: 74.5167),
    "khanapur": (lat: 17.2500, lon: 74.5167),
    "कडेगाव": (lat: 17.2989, lon: 74.3315),
    "kadegaon": (lat: 17.2989, lon: 74.3315),
    "पलूस": (lat: 17.0989, lon: 74.4526),
    "palus": (lat: 17.0989, lon: 74.4526),
    "आटपाडी": (lat: 17.4208, lon: 74.9395),
    "atpadi": (lat: 17.4208, lon: 74.9395),
    "जत": (lat: 17.0458, lon: 75.1661),
    "jat": (lat: 17.0458, lon: 75.1661),
    "कवठेमहांकाळ": (lat: 17.0094, lon: 74.8028),
    "kavathe mahankal": (lat: 17.0094, lon: 74.8028),
    "शिराळा": (lat: 16.9856, lon: 74.1264),
    "shirala": (lat: 16.9856, lon: 74.1264),

    // Kolhapur District
    "कोल्हापूर": (lat: 16.7050, lon: 74.2433),
    "kolhapur": (lat: 16.7050, lon: 74.2433),
    "इचलकरंजी": (lat: 16.6923, lon: 74.4608),
    "ichalkaranji": (lat: 16.6923, lon: 74.4608),
    "जयसिंगपूर": (lat: 16.7869, lon: 74.6006),
    "jaysingpur": (lat: 16.7869, lon: 74.6006),
    "शिरोळ": (lat: 16.7333, lon: 74.6000),
    "shirol": (lat: 16.7333, lon: 74.6000),
    "हातकणंगले": (lat: 16.7454, lon: 74.4447),
    "hatkanangale": (lat: 16.7454, lon: 74.4447),
    "कागल": (lat: 16.5772, lon: 74.3164),
    "kagal": (lat: 16.5772, lon: 74.3164),
    "पन्हाळा": (lat: 16.8122, lon: 74.1136),
    "panhala": (lat: 16.8122, lon: 74.1136),
    "गडहिंग्लज": (lat: 16.2308, lon: 74.3547),
    "gadhinglaj": (lat: 16.2308, lon: 74.3547),
    "गारगोटी": (lat: 16.3267, lon: 74.1358),
    "gargoti": (lat: 16.3267, lon: 74.1358),
    "भुदरगड": (lat: 16.3267, lon: 74.1358),
    "bhudargad": (lat: 16.3267, lon: 74.1358),
    "राधानगरी": (lat: 16.4172, lon: 73.9989),
    "radhanagari": (lat: 16.4172, lon: 73.9989),
    "आजरा": (lat: 16.1158, lon: 74.2056),
    "ajara": (lat: 16.1158, lon: 74.2056),
    "चंदगड": (lat: 15.9356, lon: 74.3989),
    "chandgad": (lat: 15.9356, lon: 74.3989),
    "शाहूवाडी": (lat: 16.9142, lon: 73.8408),
    "shahuwadi": (lat: 16.9142, lon: 73.8408),

    // Ahilyanagar / Ahmednagar District (Crucial for agricultural nurseries)
    "अहिल्यानगर": (lat: 19.0952, lon: 74.7496),
    "अहमदनगर": (lat: 19.0952, lon: 74.7496),
    "ahmednagar": (lat: 19.0952, lon: 74.7496),
    "विळद": (lat: 19.1678, lon: 74.7214),
    "vilad": (lat: 19.1678, lon: 74.7214),
    "संगमनेर": (lat: 19.5761, lon: 74.2070),
    "sangamner": (lat: 19.5761, lon: 74.2070),
    "राहुरी": (lat: 19.3892, lon: 74.6539),
    "rahuri": (lat: 19.3892, lon: 74.6539),
    "राहाता": (lat: 19.7645, lon: 74.4762),
    "rahata": (lat: 19.7645, lon: 74.4762),
    "शिर्डी": (lat: 19.7645, lon: 74.4762),
    "shirdi": (lat: 19.7645, lon: 74.4762),
    "अस्तगाव": (lat: 19.7345, lon: 74.4982),
    "astagaon": (lat: 19.7345, lon: 74.4982),
    "श्रीगोंदा": (lat: 18.6158, lon: 74.6967),
    "shrigonda": (lat: 18.6158, lon: 74.6967),
    "कोपरगाव": (lat: 19.8883, lon: 74.4811),
    "kopargaon": (lat: 19.8883, lon: 74.4811),
    "श्रीरामपूर": (lat: 19.6175, lon: 74.6558),
    "shrirampur": (lat: 19.6175, lon: 74.6558),
    "नेवासा": (lat: 19.5539, lon: 74.9189),
    "nevasa": (lat: 19.5539, lon: 74.9189),
    "पारनेर": (lat: 19.0019, lon: 74.4408),
    "parner": (lat: 19.0019, lon: 74.4408),
    "शेवगाव": (lat: 19.3458, lon: 75.2958),
    "shevgaon": (lat: 19.3458, lon: 75.2958),
    "पाथर्डी": (lat: 19.1764, lon: 75.1783),
    "pathardi": (lat: 19.1764, lon: 75.1783),
    "जामखेड": (lat: 18.7247, lon: 75.3217),
    "jamkhed": (lat: 18.7247, lon: 75.3217),
    "कर्जत": (lat: 18.5528, lon: 75.0069),
    "karjat": (lat: 18.5528, lon: 75.0069),
    "प्रवरा": (lat: 19.5800, lon: 74.4500),
    "pravara": (lat: 19.5800, lon: 74.4500),

    // Satara District
    "सातारा": (lat: 17.6805, lon: 74.0183),
    "satara": (lat: 17.6805, lon: 74.0183),
    "कराड": (lat: 17.2894, lon: 74.1818),
    "karad": (lat: 17.2894, lon: 74.1818),
    "फलटण": (lat: 17.9867, lon: 74.4312),
    "phaltan": (lat: 17.9867, lon: 74.4312),
    "वाई": (lat: 17.9482, lon: 73.8920),
    "wai": (lat: 17.9482, lon: 73.8920),
    "कोरेगाव": (lat: 17.6978, lon: 74.1758),
    "koregaon": (lat: 17.6978, lon: 74.1758),
    "पाटण": (lat: 17.3719, lon: 73.9017),
    "patan": (lat: 17.3719, lon: 73.9017),
    "महाबळेश्वर": (lat: 17.9237, lon: 73.6586),
    "mahabaleshwar": (lat: 17.9237, lon: 73.6586),
    "खंडाळा": (lat: 18.0489, lon: 74.0258),
    "khandala": (lat: 18.0489, lon: 74.0258),
    "वडूज": (lat: 17.5858, lon: 74.4489),
    "vaduj": (lat: 17.5858, lon: 74.4489),
    "दहिवडी": (lat: 17.7019, lon: 74.7508),
    "dahiwadi": (lat: 17.7019, lon: 74.7508),

    // Pune District
    "पुणे": (lat: 18.5204, lon: 73.8567),
    "pune": (lat: 18.5204, lon: 73.8567),
    "बारामती": (lat: 18.1517, lon: 74.5772),
    "baramati": (lat: 18.1517, lon: 74.5772),
    "दौंड": (lat: 18.4658, lon: 74.5807),
    "daund": (lat: 18.4658, lon: 74.5807),
    "इंदापूर": (lat: 18.1158, lon: 75.0253),
    "indapur": (lat: 18.1158, lon: 75.0253),
    "शिरूर": (lat: 18.8271, lon: 74.3758),
    "shirur": (lat: 18.8271, lon: 74.3758),
    "मंचर": (lat: 19.0069, lon: 73.9408),
    "manchar": (lat: 19.0069, lon: 73.9408),
    "आंबेगाव": (lat: 19.0069, lon: 73.9408),
    "ambegaon": (lat: 19.0069, lon: 73.9408),
    "जुन्नर": (lat: 19.2084, lon: 73.8764),
    "junnar": (lat: 19.2084, lon: 73.8764),
    "राजगुरुनगर": (lat: 18.8572, lon: 73.9089),
    "rajgurunagar": (lat: 18.8572, lon: 73.9089),
    "खेड": (lat: 18.8572, lon: 73.9089),
    "khed": (lat: 18.8572, lon: 73.9089),
    "भोर": (lat: 18.1558, lon: 73.8436),
    "bhor": (lat: 18.1558, lon: 73.8436),
    "सासवड": (lat: 18.3439, lon: 74.0308),
    "saswad": (lat: 18.3439, lon: 74.0308),
    "पुरंदर": (lat: 18.3439, lon: 74.0308),
    "purandar": (lat: 18.3439, lon: 74.0308),
    "तळेगाव": (lat: 18.7328, lon: 73.6828),
    "talegaon": (lat: 18.7328, lon: 73.6828),
    "लोणावळा": (lat: 18.7557, lon: 73.4091),
    "lonavala": (lat: 18.7557, lon: 73.4091),
    "पौड": (lat: 18.5308, lon: 73.6128),
    "paud": (lat: 18.5308, lon: 73.6128),
    "मुळशी": (lat: 18.5308, lon: 73.6128),
    "mulshi": (lat: 18.5308, lon: 73.6128),
    "हडपसर": (lat: 18.5089, lon: 73.9258),
    "hadapsar": (lat: 18.5089, lon: 73.9258),

    // Solapur District
    "सोलापूर": (lat: 17.6599, lon: 75.9064),
    "solapur": (lat: 17.6599, lon: 75.9064),
    "पंढरपूर": (lat: 17.6776, lon: 75.3278),
    "pandharpur": (lat: 17.6776, lon: 75.3278),
    "बार्शी": (lat: 18.2333, lon: 75.6833),
    "barshi": (lat: 18.2333, lon: 75.6833),
    "अकलूज": (lat: 17.8922, lon: 75.0234),
    "akluj": (lat: 17.8922, lon: 75.0234),
    "माळशिरस": (lat: 17.8922, lon: 75.0234),
    "malshiras": (lat: 17.8922, lon: 75.0234),
    "सांगोला": (lat: 17.4333, lon: 75.1833),
    "sangola": (lat: 17.4333, lon: 75.1833),
    "मोहोळ": (lat: 17.8183, lon: 75.6492),
    "mohol": (lat: 17.8183, lon: 75.6492),
    "करमाळा": (lat: 18.4117, lon: 75.2017),
    "karmala": (lat: 18.4117, lon: 75.2017),
    "कुर्डुवाडी": (lat: 18.0319, lon: 75.5208),
    "kurduwadi": (lat: 18.0319, lon: 75.5208),
    "माढा": (lat: 18.0319, lon: 75.5208),
    "madha": (lat: 18.0319, lon: 75.5208),
    "मंगळवेढा": (lat: 17.5117, lon: 75.4417),
    "mangalwedha": (lat: 17.5117, lon: 75.4417),
    "अक्कलकोट": (lat: 17.5258, lon: 76.2047),
    "akkalkot": (lat: 17.5258, lon: 76.2047),

    // Nashik District
    "नाशिक": (lat: 19.9975, lon: 73.7898),
    "nashik": (lat: 19.9975, lon: 73.7898),
    "सिन्नर": (lat: 19.8458, lon: 73.9986),
    "sinnar": (lat: 19.8458, lon: 73.9986),
    "निफाड": (lat: 20.0833, lon: 74.1167),
    "niphad": (lat: 20.0833, lon: 74.1167),
    "पिंपळगाव": (lat: 20.1708, lon: 73.9875),
    "pimpalgaon": (lat: 20.1708, lon: 73.9875),
    "दिंडोरी": (lat: 20.2000, lon: 73.8333),
    "dindori": (lat: 20.2000, lon: 73.8333),
    "येवला": (lat: 20.0417, lon: 74.4833),
    "yeola": (lat: 20.0417, lon: 74.4833),
    "मालेगाव": (lat: 20.5539, lon: 74.5289),
    "malegaon": (lat: 20.5539, lon: 74.5289),
    "सटाणा": (lat: 20.5908, lon: 74.2008),
    "satana": (lat: 20.5908, lon: 74.2008),
    "इगतपुरी": (lat: 19.6967, lon: 73.5583),
    "igatpuri": (lat: 19.6967, lon: 73.5583),
    "त्र्यंबकेश्वर": (lat: 19.9389, lon: 73.5308),
    "trimbakeshwar": (lat: 19.9389, lon: 73.5308),

    // Marathwada & Vidarbha & Konkan
    "छत्रपती संभाजीनगर": (lat: 19.8762, lon: 75.3433),
    "औरंगाबाद": (lat: 19.8762, lon: 75.3433),
    "aurangabad": (lat: 19.8762, lon: 75.3433),
    "पैठण": (lat: 19.4792, lon: 75.3853),
    "paithan": (lat: 19.4792, lon: 75.3853),
    "वैजापूर": (lat: 19.9272, lon: 74.7297),
    "vaijapur": (lat: 19.9272, lon: 74.7297),
    "जालना": (lat: 19.8410, lon: 75.8864),
    "jalna": (lat: 19.8410, lon: 75.8864),
    "बीड": (lat: 18.9891, lon: 75.7601),
    "beed": (lat: 18.9891, lon: 75.7601),
    "लातूर": (lat: 18.4088, lon: 76.5604),
    "latur": (lat: 18.4088, lon: 76.5604),
    "धाराशिव": (lat: 18.1856, lon: 76.0419),
    "उस्मानाबाद": (lat: 18.1856, lon: 76.0419),
    "osmanabad": (lat: 18.1856, lon: 76.0419),
    "नांदेड": (lat: 19.1383, lon: 77.3210),
    "nanded": (lat: 19.1383, lon: 77.3210),
    "परभणी": (lat: 19.2608, lon: 76.7748),
    "parbhani": (lat: 19.2608, lon: 76.7748),
    "नागपूर": (lat: 21.1458, lon: 79.0882),
    "nagpur": (lat: 21.1458, lon: 79.0882),
    "अमरावती": (lat: 20.9374, lon: 77.7796),
    "amravati": (lat: 20.9374, lon: 77.7796),
    "अकोला": (lat: 20.7002, lon: 77.0082),
    "akola": (lat: 20.7002, lon: 77.0082),
    "जळगाव": (lat: 21.0077, lon: 75.5626),
    "jalgaon": (lat: 21.0077, lon: 75.5626),
    "धुळे": (lat: 20.9042, lon: 74.7749),
    "dhule": (lat: 20.9042, lon: 74.7749),
    "मुंबई": (lat: 18.9220, lon: 72.8347),
    "mumbai": (lat: 18.9220, lon: 72.8347),
    "ठाणे": (lat: 19.2183, lon: 72.9781),
    "thane": (lat: 19.2183, lon: 72.9781),
    "कल्याण": (lat: 19.2403, lon: 73.1305),
    "kalyan": (lat: 19.2403, lon: 73.1305),
    "नवी मुंबई": (lat: 19.0330, lon: 73.0297),
    "navi mumbai": (lat: 19.0330, lon: 73.0297),
    "रत्नागिरी": (lat: 16.9902, lon: 73.3120),
    "ratnagiri": (lat: 16.9902, lon: 73.3120),
    "सिंधुदुर्ग": (lat: 16.0094, lon: 73.6872),
    "sindhudurg": (lat: 16.0094, lon: 73.6872),
    "सावंतवाडी": (lat: 15.9049, lon: 73.8213),
    "sawantwadi": (lat: 15.9049, lon: 73.8213),
    "कुडाळ": (lat: 16.0124, lon: 73.6897),
    "kudal": (lat: 16.0124, lon: 73.6897),
    "कणकवली": (lat: 16.2654, lon: 73.7042),
    "kankavli": (lat: 16.2654, lon: 73.7042),
    "मालवण": (lat: 16.0586, lon: 73.4622),
    "malvan": (lat: 16.0586, lon: 73.4622),
    "वेंगुर्ला": (lat: 15.8622, lon: 73.6319),
    "vengurla": (lat: 15.8622, lon: 73.6319),
    "चिपळूण": (lat: 17.5333, lon: 73.5167),
    "chiplun": (lat: 17.5333, lon: 73.5167),
    "पालघर": (lat: 19.6967, lon: 72.7699),
    "palghar": (lat: 19.6967, lon: 72.7699),
    "रायगड": (lat: 18.5158, lon: 73.1822),
    "raigad": (lat: 18.5158, lon: 73.1822),
    "अलिबाग": (lat: 18.6414, lon: 72.8722),
    "alibag": (lat: 18.6414, lon: 72.8722),
    "पनवेल": (lat: 18.9894, lon: 73.1175),
    "panvel": (lat: 18.9894, lon: 73.1175),
    "पिंपरी चिंचवड": (lat: 18.6298, lon: 73.7997),
    "pimpri": (lat: 18.6298, lon: 73.7997),
    "chinchwad": (lat: 18.6298, lon: 73.7997),
    "चंद्रपूर": (lat: 19.9615, lon: 79.2961),
    "chandrapur": (lat: 19.9615, lon: 79.2961),
    "यवतमाळ": (lat: 20.3888, lon: 78.1204),
    "yavatmal": (lat: 20.3888, lon: 78.1204),
    "वर्धा": (lat: 20.7453, lon: 78.6022),
    "wardha": (lat: 20.7453, lon: 78.6022),
    "भंडारा": (lat: 21.1777, lon: 79.6570),
    "bhandara": (lat: 21.1777, lon: 79.6570),
    "गोंदिया": (lat: 21.4624, lon: 80.2210),
    "gondia": (lat: 21.4624, lon: 80.2210),
    "गडचिरोली": (lat: 20.1849, lon: 79.9948),
    "gadchiroli": (lat: 20.1849, lon: 79.9948),
    "बुलढाणा": (lat: 20.5292, lon: 76.1842),
    "buldhana": (lat: 20.5292, lon: 76.1842),
    "वाशिम": (lat: 20.1119, lon: 77.1319),
    "washim": (lat: 20.1119, lon: 77.1319),
    "हिंगोली": (lat: 19.7174, lon: 77.1494),
    "hingoli": (lat: 19.7174, lon: 77.1494),
    "नंदुरबार": (lat: 21.3701, lon: 74.2409),
    "nandurbar": (lat: 21.3701, lon: 74.2409),

    // Neighboring Hubs & Major Indian Cities
    "हैदराबाद": (lat: 17.3850, lon: 78.4867),
    "hyderabad": (lat: 17.3850, lon: 78.4867),
    "बेगमपेठ": (lat: 17.4448, lon: 78.4664),
    "begumpet": (lat: 17.4448, lon: 78.4664),
    "begumpeth": (lat: 17.4448, lon: 78.4664),
    "बंगळुरू": (lat: 12.9716, lon: 77.5946),
    "bengaluru": (lat: 12.9716, lon: 77.5946),
    "bangalore": (lat: 12.9716, lon: 77.5946),
    "बेळगाव": (lat: 15.8497, lon: 74.4977),
    "belagavi": (lat: 15.8497, lon: 74.4977),
    "belgaum": (lat: 15.8497, lon: 74.4977),
    "निपाणी": (lat: 16.3979, lon: 74.3822),
    "nipani": (lat: 16.3979, lon: 74.3822),
    "चिकोडी": (lat: 16.4307, lon: 74.5818),
    "chikodi": (lat: 16.4307, lon: 74.5818),
    "गोवा": (lat: 15.4909, lon: 73.8278),
    "goa": (lat: 15.4909, lon: 73.8278),
    "पणजी": (lat: 15.4909, lon: 73.8278),
    "panaji": (lat: 15.4909, lon: 73.8278),
    "अहमदाबाद": (lat: 23.0225, lon: 72.5714),
    "ahmedabad": (lat: 23.0225, lon: 72.5714),
    "सुरत": (lat: 21.1702, lon: 72.8311),
    "surat": (lat: 21.1702, lon: 72.8311),
    "इंदूर": (lat: 22.7196, lon: 75.8577),
    "indore": (lat: 22.7196, lon: 75.8577),
    "दिल्ली": (lat: 28.6139, lon: 77.2090),
    "delhi": (lat: 28.6139, lon: 77.2090),
  };

  /// Reverse geocodes coordinates using OpenStreetMap Nominatim (works on Web & mobile fallback).
  static Future<({String cityEn, String cityMr, String subArea})?> _reverseGeocodeViaHttp(
    double lat,
    double lon,
  ) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon&accept-language=en',
      );
      final res = await http
          .get(uri, headers: const {'User-Agent': 'TreeBazzarApp/1.0'})
          .timeout(const Duration(seconds: 4));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final addr = data['address'] as Map<String, dynamic>?;
      if (addr == null) return null;

      final rawCity = (addr['city'] ??
              addr['town'] ??
              addr['village'] ??
              addr['municipality'] ??
              addr['state_district'] ??
              addr['county'] ??
              addr['state'] ??
              '')
          .toString()
          .trim();
      final cleaned = cleanCityName(rawCity);
      if (cleaned.isEmpty) return null;

      final key = cleaned.toLowerCase();
      final cityMr = _englishToMarathiCities[key] ?? cleaned;

      final areaParts = <String>[];
      for (final f in [addr['suburb'], addr['neighbourhood'], addr['road']]) {
        final s = f?.toString().trim() ?? '';
        if (s.isNotEmpty && s.toLowerCase() != cleaned.toLowerCase() && !areaParts.contains(s)) {
          areaParts.add(s);
        }
      }
      return (cityEn: cleaned, cityMr: cityMr, subArea: areaParts.join(', '));
    } catch (_) {
      return null;
    }
  }

  /// Finds the closest known city from `cityCoordinates` within `maxDistanceKm`.
  static ({String cityEn, String cityMr, double distanceKm})? findNearestKnownCity(
    double lat,
    double lon, {
    double maxDistanceKm = 80.0,
  }) {
    String? bestKey;
    double bestDist = double.infinity;

    for (final entry in cityCoordinates.entries) {
      final d = calculateDistance(lat, lon, entry.value.lat, entry.value.lon);
      if (d < bestDist) {
        bestDist = d;
        bestKey = entry.key;
      }
    }

    if (bestKey == null || bestDist > maxDistanceKm) return null;

    // Resolve English & Marathi display pair
    final isAscii = RegExp(r'^[a-zA-Z\s]+$').hasMatch(bestKey);
    String cityEn;
    String cityMr;
    if (isAscii) {
      cityEn = bestKey
          .split(' ')
          .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
      cityMr = _englishToMarathiCities[bestKey] ?? cityEn;
    } else {
      cityMr = bestKey;
      final coords = cityCoordinates[bestKey]!;
      final enMatch = cityCoordinates.entries
          .where((e) =>
              RegExp(r'^[a-zA-Z\s]+$').hasMatch(e.key) &&
              (e.value.lat - coords.lat).abs() < 0.001 &&
              (e.value.lon - coords.lon).abs() < 0.001)
          .firstOrNull;
      cityEn = enMatch != null
          ? enMatch.key
              .split(' ')
              .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
              .join(' ')
          : bestKey;
    }
    return (cityEn: cityEn, cityMr: cityMr, distanceKm: bestDist);
  }

  /// Resolves a city/village string into a `UserLocation` using `cityCoordinates`,
  /// native forward geocoding, or Nominatim.
  static Future<UserLocation?> resolveLocationFromQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    final localCoords = findCoordinates(trimmed);
    if (localCoords != null) {
      final clean = cleanCityName(trimmed);
      final key = clean.toLowerCase();
      final cityMr = _englishToMarathiCities[key] ??
          (RegExp(r'[a-zA-Z]').hasMatch(trimmed) ? trimmed : clean);
      final cityEn = RegExp(r'[a-zA-Z]').hasMatch(trimmed) ? clean : trimmed;
      return UserLocation(
        cityNameMr: cityMr,
        cityNameEn: cityEn,
        subAreaMr: "",
        subAreaEn: "",
        latitude: localCoords.lat,
        longitude: localCoords.lon,
        isLiveGps: false,
      );
    }

    if (!kIsWeb) {
      try {
        final locs = await Geocoding().locationFromAddress("$trimmed, India");
        if (locs.isNotEmpty) {
          final first = locs.first;
          final clean = cleanCityName(trimmed);
          final key = clean.toLowerCase();
          return UserLocation(
            cityNameMr: _englishToMarathiCities[key] ?? trimmed,
            cityNameEn: clean.isNotEmpty ? clean : trimmed,
            subAreaMr: "",
            subAreaEn: "",
            latitude: first.latitude,
            longitude: first.longitude,
            isLiveGps: false,
          );
        }
      } catch (_) {}
    }

    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeComponent("$trimmed, India")}&limit=1',
      );
      final res = await http
          .get(uri, headers: const {'User-Agent': 'TreeBazzarApp/1.0'})
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        if (list.isNotEmpty) {
          final item = list.first as Map<String, dynamic>;
          final lat = double.tryParse(item['lat']?.toString() ?? '');
          final lon = double.tryParse(item['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            final clean = cleanCityName(trimmed);
            final key = clean.toLowerCase();
            return UserLocation(
              cityNameMr: _englishToMarathiCities[key] ?? trimmed,
              cityNameEn: clean.isNotEmpty ? clean : trimmed,
              subAreaMr: "",
              subAreaEn: "",
              latitude: lat,
              longitude: lon,
              isLiveGps: false,
            );
          }
        }
      }
    } catch (_) {}

    return null;
  }

  /// Find coordinates for a city / taluka / district / address query
  static ({double lat, double lon})? findCoordinates(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final clean = text.trim().toLowerCase();

    // 1. Direct match
    if (cityCoordinates.containsKey(clean)) {
      return cityCoordinates[clean];
    }

    // 2. Individual words exact match (avoids partial substring false hits)
    final words = clean.split(RegExp(r'[\s,/\-\(\)\.]+')).where((w) => w.length >= 3).toList();
    for (final word in words) {
      if (cityCoordinates.containsKey(word)) {
        return cityCoordinates[word];
      }
    }

    // 3. Address/query contains a known city key (longest match first)
    final sortedKeys = cityCoordinates.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final key in sortedKeys) {
      if (clean.contains(key)) {
        return cityCoordinates[key];
      }
    }

    // 4. Word prefix/partial match
    for (final word in words) {
      if (word.length < 4) continue;
      for (final key in sortedKeys) {
        if (key.contains(word)) {
          return cityCoordinates[key];
        }
      }
    }

    return null;
  }

  /// Automatically resolves accurate coordinates for a nursery.
  /// If the nursery has custom live GPS (not zero, and not the Sangli default placeholder when outside Sangli), it keeps it.
  /// Otherwise, it resolves coordinates from city, district, or address!
  static ({double latitude, double longitude}) getEffectiveCoordinates({
    required double latitude,
    required double longitude,
    String? city,
    String? district,
    String? address,
  }) {
    final bool isZero = latitude == 0.0 && longitude == 0.0;
    // Sangli default placeholder coordinates: 16.8580, 74.5900 or 16.8524, 74.5815
    final bool isSangliPlaceholder =
        ((latitude - 16.8580).abs() < 0.005 && (longitude - 74.5900).abs() < 0.005) ||
        ((latitude - 16.8524).abs() < 0.005 && (longitude - 74.5815).abs() < 0.005);

    final cleanCity = (city ?? '').toLowerCase();
    final cleanDist = (district ?? '').toLowerCase();
    final isSangliCity = cleanCity.contains('sangli') ||
        cleanCity.contains('सांगली') ||
        cleanCity.contains('miraj') ||
        cleanCity.contains('मिरज') ||
        cleanDist.contains('sangli') ||
        cleanDist.contains('सांगली');

    // If it has legitimate custom GPS (or legitimately in Sangli with valid coords), keep it
    if (!isZero && (!isSangliPlaceholder || isSangliCity)) {
      return (latitude: latitude, longitude: longitude);
    }

    // Otherwise resolve from city, taluka, address, or district
    final resolved = findCoordinates(city) ??
        findCoordinates(address) ??
        findCoordinates(district);

    if (resolved != null) {
      return (latitude: resolved.lat, longitude: resolved.lon);
    }

    // Never force a non-Sangli nursery onto default Sangli placeholder coordinates
    if (isSangliCity) {
      return (latitude: 16.8524, longitude: 74.5815);
    }
    return (latitude: 0.0, longitude: 0.0);
  }
}
