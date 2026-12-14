import '../l10n/app_strings.dart';
import '../l10n/app_catalog.dart';
import '../l10n/plant_translation_helper.dart';

enum StockStatus { inStock, lowStock, outOfStock }

class PlantVariety {
  final String varietyName;
  final String? varietyNameEn;
  final double price;
  final bool inStock;
  final int stockCount; // Available quantity (0: out of stock, 1-10: low stock, >10: in stock)
  final String? note; // e.g. "१.५ फूट उंची" or "कलमी"
  final String? noteEn;

  PlantVariety({
    required this.varietyName,
    this.varietyNameEn,
    required this.price,
    this.inStock = true,
    this.stockCount = 50,
    this.note,
    this.noteEn,
  });

  StockStatus get stockStatus {
    if (!inStock || stockCount <= 0) return StockStatus.outOfStock;
    if (stockCount <= 10) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  bool get isAvailable => stockStatus != StockStatus.outOfStock;
  bool get isLowStock => stockStatus == StockStatus.lowStock;

  Map<String, dynamic> toMap() {
    return {
      'varietyName': varietyName,
      'varietyNameEn': varietyNameEn,
      'price': price,
      'inStock': inStock,
      'stockCount': stockCount,
      'note': note,
      'noteEn': noteEn,
    };
  }

  factory PlantVariety.fromMap(Map<String, dynamic> map) {
    final sCount = (map['stockCount'] is num) ? (map['stockCount'] as num).toInt() : (map['inStock'] == false ? 0 : 50);
    return PlantVariety(
      varietyName: map['varietyName'] ?? '',
      varietyNameEn: map['varietyNameEn'],
      price: (map['price'] is num) ? (map['price'] as num).toDouble() : 0.0,
      inStock: map['inStock'] ?? (sCount > 0),
      stockCount: sCount,
      note: map['note'],
      noteEn: map['noteEn'],
    );
  }

  String getName([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) {
      if (varietyName.trim().isNotEmpty) return varietyName.trim();
      if (varietyNameEn != null && varietyNameEn!.trim().isNotEmpty) {
        return _translateVarietyToMr(varietyNameEn!.trim());
      }
      return "";
    } else if (lang == AppLanguage.en) {
      if (varietyNameEn != null && varietyNameEn!.trim().isNotEmpty) {
        return varietyNameEn!.trim();
      }
      if (varietyName.trim().isNotEmpty) {
        return _translateVarietyToEn(varietyName.trim());
      }
      return "";
    } else {
      final tr = AppCatalog.get(lang, mr: varietyName, en: varietyNameEn);
      if (tr != null && tr.isNotEmpty) return tr;
      return AppCatalog.translateVariety(varietyName.isNotEmpty ? varietyName : (varietyNameEn ?? ""), lang);
    }
  }

  String? getNote([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return note ?? noteEn;
    if (lang == AppLanguage.en) {
      if (noteEn != null && noteEn!.isNotEmpty) return noteEn;
      if (note != null && note!.isNotEmpty) return _translateVarietyToEn(note!);
      return null;
    }
    if (note == null && noteEn == null) return null;
    final tr = AppCatalog.get(lang, mr: note, en: noteEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateNote(note ?? noteEn ?? "", lang);
  }

  PlantVariety copyWith({
    String? varietyName,
    String? varietyNameEn,
    double? price,
    bool? inStock,
    int? stockCount,
    String? note,
    String? noteEn,
  }) {
    return PlantVariety(
      varietyName: varietyName ?? this.varietyName,
      varietyNameEn: varietyNameEn ?? this.varietyNameEn,
      price: price ?? this.price,
      inStock: inStock ?? this.inStock,
      stockCount: stockCount ?? this.stockCount,
      note: note ?? this.note,
      noteEn: noteEn ?? this.noteEn,
    );
  }
}

class Plant {
  final String id;
  final String nurseryId;
  final String nameEn;
  final String nameMr;
  final String? scientificName;
  final String category;
  final String? categoryId;
  final String? subcategory;
  final String description;
  final String? descriptionEn;
  final String imageUrl;
  final List<PlantVariety> varieties;
  final bool isActive;
  final String? sunlight;
  final String? sunlightEn;
  final String? watering;
  final String? wateringEn;
  final String? humidity;
  final String? humidityEn;
  final String? size;
  final String? sizeEn;
  final String? careGuide;
  final String? careGuideEn;
  final DateTime? updatedAt;

  // Detailed specifications (Expandable Plant Details)
  final String? plantAge;
  final String? plantHeight;
  final String? potSize;
  final String? potType;

  // Wholesale pricing & Transport
  final double? wholesalePrice;
  final int? minWholesaleQty;
  final bool deliveryAvailable;

  Plant({
    required this.id,
    required this.nurseryId,
    required this.nameEn,
    required this.nameMr,
    this.scientificName,
    required this.category,
    this.categoryId,
    this.subcategory,
    required this.description,
    this.descriptionEn,
    required this.imageUrl,
    required this.varieties,
    this.isActive = true,
    this.sunlight,
    this.sunlightEn,
    this.watering,
    this.wateringEn,
    this.humidity,
    this.humidityEn,
    this.size,
    this.sizeEn,
    this.careGuide,
    this.careGuideEn,
    this.updatedAt,
    this.plantAge,
    this.plantHeight,
    this.potSize,
    this.potType,
    this.wholesalePrice,
    this.minWholesaleQty,
    this.deliveryAvailable = true,
  });

  bool get hasStock => varieties.any((v) => v.inStock);

  double get minPrice {
    if (varieties.isEmpty) return 0.0;
    return varieties.map((v) => v.price).reduce((a, b) => a < b ? a : b);
  }

  double get maxPrice {
    if (varieties.isEmpty) return 0.0;
    return varieties.map((v) => v.price).reduce((a, b) => a > b ? a : b);
  }

  String get priceDisplay => getPriceDisplay(true);

  String getPriceDisplay([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    final s = S(lang);
    if (varieties.isEmpty) {
      return s.t("किंमत उपलब्ध नाही", "Price not available");
    }
    final note = varieties.first.note?.trim() ?? "";
    final String unit;
    if (note.isNotEmpty) {
      unit = note.startsWith("/") ? note : "/ $note";
    } else if (category.contains("माती") ||
        category.contains("पाणी") ||
        category.contains("soil") ||
        category.contains("water") ||
        category.contains("testing")) {
      unit = "";
    } else {
      unit = s.perPlant;
    }
    if (minPrice == maxPrice) {
      return unit.isNotEmpty ? "₹${minPrice.toInt()} $unit" : "₹${minPrice.toInt()}";
    }
    return unit.isNotEmpty
        ? "₹${minPrice.toInt()} - ₹${maxPrice.toInt()} $unit"
        : "₹${minPrice.toInt()} - ₹${maxPrice.toInt()}";
  }

  static bool isDevanagari(String text) {
    return RegExp(r'[\u0900-\u097F]').hasMatch(text);
  }

  static Map<AppLanguage, String> resolveAllLanguageNames(String input) {
    return PlantTranslationHelper.resolveAll(input);
  }

  static String? resolveLanguageName(String input, AppLanguage lang) {
    return PlantTranslationHelper.resolveForLanguage(input, lang);
  }

  static String resolveMarathiName(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return "";
    final helperMatch = PlantTranslationHelper.resolveForLanguage(clean, AppLanguage.mr);
    if (helperMatch != null && helperMatch.isNotEmpty) {
      return helperMatch;
    }
    if (isDevanagari(clean)) return clean;
    final tr = _translatePlantToMr(clean);
    return tr;
  }

  static String resolveEnglishName(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return "";
    final helperMatch = PlantTranslationHelper.resolveForLanguage(clean, AppLanguage.en);
    if (helperMatch != null && helperMatch.isNotEmpty) {
      return helperMatch;
    }
    if (!isDevanagari(clean)) {
      return clean.split(' ').map((w) {
        if (w.isEmpty) return w;
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      }).join(' ');
    }
    return _translatePlantToEn(clean);
  }

  static String? resolveScientificName(String input) {
    final clean = input.trim().toLowerCase();
    if (clean.isEmpty) return null;
    final helperEntry = PlantTranslationHelper.findMatch(clean);
    if (helperEntry != null && helperEntry.scientific != null && helperEntry.scientific!.isNotEmpty) {
      return helperEntry.scientific;
    }
    if (_plantToScientific.containsKey(clean)) return _plantToScientific[clean];
    for (final entry in _plantToScientific.entries) {
      if (clean.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    return null;
  }

  static const Map<String, String> _plantToScientific = {
    "rose": "Rosa indica",
    "गुलाब": "Rosa indica",
    "mango": "Mangifera indica",
    "आंबा": "Mangifera indica",
    "kesar mango": "Mangifera indica 'Kesar'",
    "केशर आंबा": "Mangifera indica 'Kesar'",
    "alphonso": "Mangifera indica 'Alphonso'",
    "हापूस": "Mangifera indica 'Alphonso'",
    "pomegranate": "Punica granatum",
    "डाळिंब": "Punica granatum",
    "guava": "Psidium guajava",
    "पेरू": "Psidium guajava",
    "lemon": "Citrus limon",
    "लिंबू": "Citrus limon",
    "custard apple": "Annona squamosa",
    "सीताफळ": "Annona squamosa",
    "chikoo": "Manilkara zapota",
    "चिकू": "Manilkara zapota",
    "coconut": "Cocos nucifera",
    "नारळ": "Cocos nucifera",
    "fig": "Ficus carica",
    "अंजीर": "Ficus carica",
    "marigold": "Tagetes erecta",
    "झेंडू": "Tagetes erecta",
    "jasmine": "Jasminum sambac",
    "मोगरा": "Jasminum sambac",
    "hibiscus": "Hibiscus rosa-sinensis",
    "जास्वंद": "Hibiscus rosa-sinensis",
    "tulsi": "Ocimum tenuiflorum",
    "तुळस": "Ocimum tenuiflorum",
    "aloe vera": "Aloe barbadensis miller",
    "कोरफड": "Aloe barbadensis miller",
    "neem": "Azadirachta indica",
    "कडुलिंब": "Azadirachta indica",
    "tomato": "Solanum lycopersicum",
    "टोमॅटो": "Solanum lycopersicum",
    "chilli": "Capsicum annuum",
    "मिरची": "Capsicum annuum",
    "brinjal": "Solanum melongena",
    "वांगी": "Solanum melongena",
    "onion": "Allium cepa",
    "कांदा": "Allium cepa",
    "teak": "Tectona grandis",
    "सागवान": "Tectona grandis",
    "bamboo": "Bambusa vulgaris",
    "बांबू": "Bambusa vulgaris",
    "sandalwood": "Santalum album",
    "चंदन": "Santalum album",
    "snake plant": "Dracaena trifasciata",
    "money plant": "Epipremnum aureum",
    "areca palm": "Dypsis lutescens",
    "rubber plant": "Ficus elastica",
    "zz plant": "Zamioculcas zamiifolia",
  };

  String getName([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);

    // 1. Direct multilingual dictionary resolution for full fidelity
    final helperResolved = (nameEn.isNotEmpty
            ? PlantTranslationHelper.resolveForLanguage(nameEn, lang)
            : null) ??
        (nameMr.isNotEmpty
            ? PlantTranslationHelper.resolveForLanguage(nameMr, lang)
            : null);
    if (helperResolved != null && helperResolved.isNotEmpty) {
      return helperResolved;
    }

    if (lang == AppLanguage.mr) {
      // User switched to Marathi
      // 1. If nameMr has Devanagari, it is already Marathi
      if (nameMr.trim().isNotEmpty && isDevanagari(nameMr)) {
        return nameMr.trim();
      }
      // 2. If nameMr has English (e.g. user typed "rose"), translate to Marathi
      if (nameMr.trim().isNotEmpty) {
        final tr = _translatePlantToMr(nameMr.trim());
        if (isDevanagari(tr)) return tr;
      }
      // 3. Try translating nameEn to Marathi
      if (nameEn.trim().isNotEmpty) {
        final tr = _translatePlantToMr(nameEn.trim());
        if (isDevanagari(tr)) return tr;
        return nameEn.trim();
      }
      return nameMr.trim();
    } else if (lang == AppLanguage.en) {
      // User switched to English
      // 1. If nameEn has non-Devanagari, it is already English
      if (nameEn.trim().isNotEmpty && !isDevanagari(nameEn)) {
        return nameEn.trim();
      }
      // 2. If nameEn has Devanagari, translate to English
      if (nameEn.trim().isNotEmpty) {
        final tr = _translatePlantToEn(nameEn.trim());
        if (!isDevanagari(tr)) return tr;
      }
      // 3. Try translating nameMr to English
      if (nameMr.trim().isNotEmpty) {
        final tr = _translatePlantToEn(nameMr.trim());
        if (!isDevanagari(tr)) return tr;
        return nameMr.trim();
      }
      return nameEn.trim();
    } else {
      // For hi, gu, kn, ta: check AppCatalog
      final tr = AppCatalog.get(lang, mr: nameMr, en: nameEn);
      if (tr != null && tr.isNotEmpty) return tr;
      return nameEn.isNotEmpty ? nameEn : nameMr;
    }
  }

  String getDescription([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) {
      if (description.trim().isNotEmpty) return description.trim();
      return (descriptionEn != null && descriptionEn!.trim().isNotEmpty) ? descriptionEn!.trim() : "";
    } else if (lang == AppLanguage.en) {
      if (descriptionEn != null && descriptionEn!.trim().isNotEmpty) return descriptionEn!.trim();
      if (description.trim().isNotEmpty) return _translateDescriptionToEn(description.trim());
      return "";
    }
    final tr = AppCatalog.get(lang, mr: description, en: descriptionEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateDescription(description.isNotEmpty ? description : (descriptionEn ?? ""), lang);
  }

  String? getSunlight([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return sunlight;
    if (lang == AppLanguage.en) {
      if (sunlightEn != null && sunlightEn!.isNotEmpty) return sunlightEn;
      if (sunlight == null || sunlight!.isEmpty) return null;
      return _translateSpecToEn(sunlight!);
    }
    final tr = AppCatalog.get(lang, mr: sunlight, en: sunlightEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateNote(sunlight ?? sunlightEn ?? "", lang);
  }

  String? getWatering([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return watering;
    if (lang == AppLanguage.en) {
      if (wateringEn != null && wateringEn!.isNotEmpty) return wateringEn;
      if (watering == null || watering!.isEmpty) return null;
      return _translateSpecToEn(watering!);
    }
    final tr = AppCatalog.get(lang, mr: watering, en: wateringEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateNote(watering ?? wateringEn ?? "", lang);
  }

  String? getHumidity([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return humidity;
    if (lang == AppLanguage.en) {
      if (humidityEn != null && humidityEn!.isNotEmpty) return humidityEn;
      if (humidity == null || humidity!.isEmpty) return null;
      return _translateSpecToEn(humidity!);
    }
    final tr = AppCatalog.get(lang, mr: humidity, en: humidityEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateNote(humidity ?? humidityEn ?? "", lang);
  }

  String? getSize([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return size;
    if (lang == AppLanguage.en) {
      if (sizeEn != null && sizeEn!.isNotEmpty) return sizeEn;
      if (size == null || size!.isEmpty) return null;
      return _translateSpecToEn(size!);
    }
    final tr = AppCatalog.get(lang, mr: size, en: sizeEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateNote(size ?? sizeEn ?? "", lang);
  }

  String? getCareGuide([dynamic langOrIsMr]) {
    final lang = langOrIsMr is AppLanguage
        ? langOrIsMr
        : (langOrIsMr == true ? AppLanguage.mr : AppLanguage.en);
    if (lang == AppLanguage.mr) return careGuide ?? careGuideEn;
    if (lang == AppLanguage.en) return careGuideEn ?? careGuide;
    final tr = AppCatalog.get(lang, mr: careGuide, en: careGuideEn);
    if (tr != null && tr.isNotEmpty) return tr;
    return AppCatalog.translateDescription(careGuide ?? careGuideEn ?? "", lang);
  }

  /// Returns a curated, high-definition botanical image fallback based on plant name or category
  static String getFallbackImageFor({
    required String name,
    required String category,
  }) {
    final lower = name.toLowerCase().trim();
    final lowerCat = category.toLowerCase().trim();

    // Specific popular flowers (फुले व फुलझाडे)
    if (lower.contains('rose') || lower.contains('गुलाब') || lower.contains('gulab')) {
      return 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=800&q=80';
    }
    if (lower.contains('mogra') ||
        lower.contains('मोगरा') ||
        lower.contains('jasmine') ||
        lower.contains('चमेली') ||
        lower.contains('सायली') ||
        lower.contains('jasminum')) {
      return 'https://images.unsplash.com/photo-1606041008023-472dfb5e530f?w=800&q=80';
    }
    if (lower.contains('hibiscus') ||
        lower.contains('जास्वंद') ||
        lower.contains('गुड़हल') ||
        lower.contains('jaswand')) {
      return 'https://images.unsplash.com/photo-1550950158-d0d960dff51b?w=800&q=80';
    }
    if (lower.contains('marigold') ||
        lower.contains('झेंडू') ||
        lower.contains('genda') ||
        lower.contains('अष्टगंध')) {
      return 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800&q=80';
    }
    if (lower.contains('shevanti') ||
        lower.contains('शेवंती') ||
        lower.contains('chrysanthemum') ||
        lower.contains('शेवंती')) {
      return 'https://images.unsplash.com/photo-1508610048659-a06b669e3321?w=800&q=80';
    }
    if (lower.contains('champa') ||
        lower.contains('चाफा') ||
        lower.contains('plumeria') ||
        lower.contains('सोनचाफा') ||
        lower.contains('नागचाफा')) {
      return 'https://images.unsplash.com/photo-1509223197845-458d87318791?w=800&q=80';
    }
    if (lower.contains('orchid') || lower.contains('ऑर्किड')) {
      return 'https://images.unsplash.com/photo-1525310072745-f49212b5ac6d?w=800&q=80';
    }
    if (lower.contains('lotus') || lower.contains('कमळ') || lower.contains('kamal')) {
      return 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=800&q=80';
    }
    if (lower.contains('gerbera') || lower.contains('जरबेरा')) {
      return 'https://images.unsplash.com/photo-1582794543139-8ac9cb0f7b11?w=800&q=80';
    }
    if (lower.contains('bougainvillea') ||
        lower.contains('बोगनवेल') ||
        lower.contains('कागदी फुल')) {
      return 'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=800&q=80';
    }
    if (lower.contains('sunflower') || lower.contains('सूर्यफूल')) {
      return 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800&q=80';
    }

    // Specific popular fruits (फळे व फळझाडे)
    if (lower.contains('mango') ||
        lower.contains('kesar') ||
        lower.contains('आंबा') ||
        lower.contains('हापूस') ||
        lower.contains('hapus') ||
        lower.contains('alphonso') ||
        lower.contains('तोतापुरी')) {
      return 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=800&q=80';
    }
    if (lower.contains('pomegranate') ||
        lower.contains('pomegranayte') ||
        lower.contains('pomegran') ||
        lower.contains('डाळिंब') ||
        lower.contains('भगवा') ||
        lower.contains('आरक्ता') ||
        lower.contains('dalimb')) {
      return 'https://images.unsplash.com/photo-1541344999736-83eca872f242?w=800&q=80';
    }
    if (lower.contains('guava') ||
        lower.contains('पेरू') ||
        lower.contains('सरदार') ||
        lower.contains('taiwan') ||
        lower.contains('लखनौ') ||
        lower.contains('peru')) {
      return 'https://images.unsplash.com/photo-1536511132770-e5058c7e8c46?w=800&q=80';
    }
    if (lower.contains('lemon') ||
        lower.contains('lime') ||
        lower.contains('लिंबू') ||
        lower.contains('कागदी') ||
        lower.contains('nimbu')) {
      return 'https://images.unsplash.com/photo-1590502593747-42a996133562?w=800&q=80';
    }
    if (lower.contains('orange') ||
        lower.contains('संत्रा') ||
        lower.contains('मोसंबी') ||
        lower.contains('mosambi') ||
        lower.contains('santra') ||
        lower.contains('citrus')) {
      return 'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?w=800&q=80';
    }
    if (lower.contains('custard') ||
        lower.contains('सीताफळ') ||
        lower.contains('sitafal') ||
        lower.contains('बालनगर') ||
        lower.contains('anona')) {
      return 'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=800&q=80';
    }
    if (lower.contains('chikoo') ||
        lower.contains('chiku') ||
        lower.contains('sapota') ||
        lower.contains('चीकू') ||
        lower.contains('चिकू') ||
        lower.contains('कालीपत्ती')) {
      return 'https://images.unsplash.com/photo-1519996529931-28324d5a630e?w=800&q=80';
    }
    if (lower.contains('coconut') ||
        lower.contains('नारळ') ||
        lower.contains('बाणवली') ||
        lower.contains('naral')) {
      return 'https://images.unsplash.com/photo-1543083477-4f785aeafaa9?w=800&q=80';
    }
    if (lower.contains('banana') || lower.contains('केळी') || lower.contains('keli')) {
      return 'https://images.unsplash.com/photo-1528825871115-3581a5387919?w=800&q=80';
    }
    if (lower.contains('fig') || lower.contains('अंजीर') || lower.contains('anjir')) {
      return 'https://images.unsplash.com/photo-1601004890684-d8cbf643f5f2?w=800&q=80';
    }
    if (lower.contains('papaya') || lower.contains('पपई') || lower.contains('papai')) {
      return 'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?w=800&q=80';
    }
    if (lower.contains('dragon') || lower.contains('ड्रॅगन')) {
      return 'https://images.unsplash.com/photo-1527325678964-54921661f888?w=800&q=80';
    }
    if (lower.contains('grape') || lower.contains('द्राक्षे') || lower.contains('draksh')) {
      return 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?w=800&q=80';
    }

    // Specific Indoor & Ornamental Plants (इनडोअर व शोभेची रोपे)
    if (lower.contains('areca') || lower.contains('palm') || lower.contains('पाम') || lower.contains('अरेका')) {
      return 'https://images.unsplash.com/photo-1614594975525-e45190c55d0b?w=800&q=80';
    }
    if (lower.contains('snake') || lower.contains('स्नेक') || lower.contains('sansevieria')) {
      return 'https://images.unsplash.com/photo-1593482892290-f54927ae1bf6?w=800&q=80';
    }
    if (lower.contains('money') || lower.contains('मनी प्लांट') || lower.contains('pothos') || lower.contains('पोथोस')) {
      return 'https://images.unsplash.com/photo-1545241047-6083a3684587?w=800&q=80';
    }
    if (lower.contains('zz') || lower.contains('झेडझेड')) {
      return 'https://images.unsplash.com/photo-1632207691143-643e2a9a9361?w=800&q=80';
    }
    if (lower.contains('rubber') || lower.contains('रबर')) {
      return 'https://images.unsplash.com/photo-1597055181300-e3633a917c9c?w=800&q=80';
    }
    if (lower.contains('monstera') || lower.contains('मॉन्स्टेरा')) {
      return 'https://images.unsplash.com/photo-1614594975525-e45190c55d0b?w=800&q=80';
    }
    if (lower.contains('bonsai') || lower.contains('बोनसाय')) {
      return 'https://images.unsplash.com/photo-1512428813834-c702c7702b78?w=800&q=80';
    }

    // Vegetables & Seedlings (भाजीपाला रोपे)
    if (lower.contains('chilli') ||
        lower.contains('mirchi') ||
        lower.contains('मिरची') ||
        lower.contains('capsicum') ||
        lower.contains('ढोबळी')) {
      return 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=800&q=80';
    }
    if (lower.contains('tomato') || lower.contains('टोमॅटो') || lower.contains('tamatar')) {
      return 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=800&q=80';
    }
    if (lower.contains('brinjal') ||
        lower.contains('वांगी') ||
        lower.contains('eggplant') ||
        lower.contains('vangi')) {
      return 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?w=800&q=80';
    }
    if (lower.contains('onion') || lower.contains('कांदा') || lower.contains('kanda')) {
      return 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=800&q=80';
    }
    if (lower.contains('coriander') ||
        lower.contains('कोथिंबीर') ||
        lower.contains('kothimbir') ||
        lower.contains('spinach') ||
        lower.contains('पालक') ||
        lower.contains('fenugreek') ||
        lower.contains('मेथी')) {
      return 'https://images.unsplash.com/photo-1509358271058-acd22cc93898?w=800&q=80';
    }

    // Medicinal, Timber & Agro (औषधी, शेती व वनझाडे)
    if (lower.contains('tulsi') || lower.contains('तुळस') || lower.contains('basil')) {
      return 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?w=800&q=80';
    }
    if (lower.contains('aloe') || lower.contains('कोरफड')) {
      return 'https://images.unsplash.com/photo-1596547609652-9cf5d8d76921?w=800&q=80';
    }
    if (lower.contains('teak') || lower.contains('सागवान') || lower.contains('साग') || lower.contains('sagwan')) {
      return 'https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?w=800&q=80';
    }
    if (lower.contains('drumstick') || lower.contains('शेवगा') || lower.contains('moringa')) {
      return 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&q=80';
    }
    if (lower.contains('bamboo') || lower.contains('बांबू') || lower.contains('मानवेल')) {
      return 'https://images.unsplash.com/photo-1509223197845-458d87318791?w=800&q=80';
    }
    if (lower.contains('sandalwood') || lower.contains('चंदन') || lower.contains('रक्तचंदन')) {
      return 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=800&q=80';
    }
    if (lower.contains('cactus') || lower.contains('कॅक्टस') || lower.contains('succulent')) {
      return 'https://images.unsplash.com/photo-1459411552884-841db9b3cc2a?w=800&q=80';
    }

    // Broad category fallbacks
    if (lowerCat.contains('फळ') || lowerCat.contains('fruit')) {
      return 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=800&q=80';
    }
    if (lowerCat.contains('फुल') || lowerCat.contains('flower')) {
      return 'https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800&q=80';
    }
    if (lowerCat.contains('शोभे') || lowerCat.contains('ornament') || lowerCat.contains('indoor') || lowerCat.contains('इनडोअर')) {
      return 'https://images.unsplash.com/photo-1614594975525-e45190c55d0b?w=800&q=80';
    }
    if (lowerCat.contains('भाजी') || lowerCat.contains('vegetable')) {
      return 'https://images.unsplash.com/photo-1592417817098-8f3d6910985c?w=800&q=80';
    }
    if (lowerCat.contains('सावली') || lowerCat.contains('tree') || lowerCat.contains('शेती') || lowerCat.contains('वन')) {
      return 'https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?w=800&q=80';
    }
    if (lowerCat.contains('औषधी') || lowerCat.contains('medicinal')) {
      return 'https://images.unsplash.com/photo-1512069772995-ec65ed45afd6?w=800&q=80';
    }
    // Nursery Raw Materials & Supplies Fallbacks
    if (lowerCat.contains('कुंडी') ||
        lowerCat.contains('कुंड्या') ||
        lowerCat.contains('pot') ||
        lowerCat.contains('planter') ||
        lowerCat.contains('बॅग') ||
        lower.contains('pot') ||
        lower.contains('कुंडी') ||
        lower.contains('ट्रे') ||
        lower.contains('tray')) {
      return 'https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=800&q=80';
    }
    if (lowerCat.contains('ताडपत्री') ||
        lowerCat.contains('शेडनेट') ||
        lowerCat.contains('मल्चिंग') ||
        lowerCat.contains('tarpaulin') ||
        lowerCat.contains('shade') ||
        lower.contains('ताडपत्री') ||
        lower.contains('शेडनेट') ||
        lower.contains('tadpatri') ||
        lower.contains('net')) {
      return 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=800&q=80';
    }
    if (lowerCat.contains('कोकोपीट') ||
        lowerCat.contains('माती') ||
        lowerCat.contains('cocopeat') ||
        lowerCat.contains('soil') ||
        lower.contains('कोकोपीट') ||
        lower.contains('गांडूळ') ||
        lower.contains('माती')) {
      return 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&q=80';
    }
    if (lowerCat.contains('सिंचन') ||
        lowerCat.contains('पाणी') ||
        lowerCat.contains('झारी') ||
        lowerCat.contains('पंप') ||
        lowerCat.contains('irrigation') ||
        lowerCat.contains('spray') ||
        lower.contains('झारी') ||
        lower.contains('कॅन') ||
        lower.contains('पंप')) {
      return 'https://images.unsplash.com/photo-1523348837708-15d4a09cfac2?w=800&q=80';
    }
    if (lowerCat.contains('अवजारे') ||
        lowerCat.contains('कटर') ||
        lowerCat.contains('कात्री') ||
        lowerCat.contains('tool') ||
        lowerCat.contains('secateur') ||
        lower.contains('प्रुनर') ||
        lower.contains('चाकू') ||
        lower.contains('खुरपे')) {
      return 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=800&q=80';
    }
    if (lowerCat.contains('आधार') ||
        lowerCat.contains('बांबू') ||
        lowerCat.contains('support') ||
        lower.contains('बांबू') ||
        lower.contains('मॉस स्टिक') ||
        lower.contains('काठी')) {
      return 'https://images.unsplash.com/photo-1509223197845-458d87318791?w=800&q=80';
    }
    if (lowerCat.contains('हार्मोन') ||
        lowerCat.contains('औषध') ||
        lowerCat.contains('बुरशी') ||
        lowerCat.contains('खते') ||
        lowerCat.contains('fertilizer') ||
        lowerCat.contains('nutrient') ||
        lower.contains('रुटिंग') ||
        lower.contains('खत') ||
        lower.contains('साफ')) {
      return 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800&q=80';
    }
    if (lowerCat.contains('पॅकिंग') ||
        lowerCat.contains('लेबल') ||
        lowerCat.contains('टॅग') ||
        lowerCat.contains('pack') ||
        lower.contains('टॅग') ||
        lower.contains('क्रेट') ||
        lower.contains('बॉक्स')) {
      return 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=800&q=80';
    }

    return 'https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=800&q=80';
  }

  /// Returns the effective image url, falling back to a curated plant photo if empty or invalid
  String get effectiveImageUrl {
    final trimmed = imageUrl.trim();
    if (trimmed.isNotEmpty &&
        (trimmed.startsWith('http://') ||
            trimmed.startsWith('https://') ||
            trimmed.startsWith('data:image') ||
            trimmed.startsWith('assets/') ||
            trimmed.startsWith('/') ||
            trimmed.startsWith('file://'))) {
      return trimmed;
    }
    return getFallbackImageFor(name: "$nameEn $nameMr", category: category);
  }

  Plant copyWith({
    String? id,
    String? nurseryId,
    String? nameEn,
    String? nameMr,
    String? scientificName,
    String? category,
    String? categoryId,
    String? subcategory,
    String? description,
    String? descriptionEn,
    String? imageUrl,
    List<PlantVariety>? varieties,
    bool? isActive,
    String? sunlight,
    String? sunlightEn,
    String? watering,
    String? wateringEn,
    String? humidity,
    String? humidityEn,
    String? size,
    String? sizeEn,
    String? careGuide,
    String? careGuideEn,
    DateTime? updatedAt,
    String? plantAge,
    String? plantHeight,
    String? potSize,
    String? potType,
    double? wholesalePrice,
    int? minWholesaleQty,
    bool? deliveryAvailable,
  }) {
    return Plant(
      id: id ?? this.id,
      nurseryId: nurseryId ?? this.nurseryId,
      nameEn: nameEn ?? this.nameEn,
      nameMr: nameMr ?? this.nameMr,
      scientificName: scientificName ?? this.scientificName,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      subcategory: subcategory ?? this.subcategory,
      description: description ?? this.description,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      imageUrl: imageUrl ?? this.imageUrl,
      varieties: varieties ?? this.varieties,
      isActive: isActive ?? this.isActive,
      sunlight: sunlight ?? this.sunlight,
      sunlightEn: sunlightEn ?? this.sunlightEn,
      watering: watering ?? this.watering,
      wateringEn: wateringEn ?? this.wateringEn,
      humidity: humidity ?? this.humidity,
      humidityEn: humidityEn ?? this.humidityEn,
      size: size ?? this.size,
      sizeEn: sizeEn ?? this.sizeEn,
      careGuide: careGuide ?? this.careGuide,
      careGuideEn: careGuideEn ?? this.careGuideEn,
      updatedAt: updatedAt ?? this.updatedAt,
      plantAge: plantAge ?? this.plantAge,
      plantHeight: plantHeight ?? this.plantHeight,
      potSize: potSize ?? this.potSize,
      potType: potType ?? this.potType,
      wholesalePrice: wholesalePrice ?? this.wholesalePrice,
      minWholesaleQty: minWholesaleQty ?? this.minWholesaleQty,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
    );
  }

  /// Resolves a canonical 7-category ID (`nursery_plants`, `tissue_culture`,
  /// `cocopeat`, `seeds_producer`, `nursery_trays`, `machinery_equipment`,
  /// `soil_water_testing`) from a category/subcategory string.
  static String? resolveCategoryId(String category, [String? subcategory]) {
    const validIds = {
      'nursery_plants',
      'tissue_culture',
      'cocopeat',
      'seeds_producer',
      'nursery_trays',
      'machinery_equipment',
      'soil_water_testing',
    };
    final c = category.toLowerCase().trim();
    final s = (subcategory ?? '').toLowerCase().trim();
    if (validIds.contains(c)) return c;
    if (validIds.contains(s)) return s;

    final combined = '$c $s';
    if (combined.contains('टिश्यु') || combined.contains('tissue')) return 'tissue_culture';
    if (combined.contains('कोकोपीट') || combined.contains('cocopeat')) return 'cocopeat';
    if (combined.contains('बियाण') ||
        combined.contains('खत') ||
        combined.contains('औषध') ||
        combined.contains('seed') ||
        combined.contains('fertilizer') ||
        combined.contains('pesticide')) {
      return 'seeds_producer';
    }
    if (combined.contains('ट्रे') || combined.contains('tray')) return 'nursery_trays';
    if (combined.contains('मशिन') ||
        combined.contains('उपकरण') ||
        combined.contains('machinery') ||
        combined.contains('equipment')) {
      return 'machinery_equipment';
    }
    if (combined.contains('परीक्षण') ||
        combined.contains('लॅब') ||
        combined.contains('testing') ||
        combined.contains('soil & water')) {
      return 'soil_water_testing';
    }
    if (combined.contains('रोपवाटिका') ||
        combined.contains('नर्सरी') ||
        combined.contains('फुल') ||
        combined.contains('फळ') ||
        combined.contains('शोभे') ||
        combined.contains('भाजीपाला') ||
        combined.contains('सावली') ||
        combined.contains('कलम') ||
        combined.contains('nursery') ||
        combined.contains('plant')) {
      return 'nursery_plants';
    }
    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nurseryId': nurseryId,
      'nameEn': nameEn,
      'nameMr': nameMr,
      'scientificName': scientificName,
      'category': category,
      'categoryId': categoryId ?? resolveCategoryId(category, subcategory),
      'subcategory': subcategory,
      'description': description,
      'descriptionEn': descriptionEn,
      'imageUrl': imageUrl,
      'varieties': varieties.map((v) => v.toMap()).toList(),
      'isActive': isActive,
      'sunlight': sunlight,
      'sunlightEn': sunlightEn,
      'watering': watering,
      'wateringEn': wateringEn,
      'humidity': humidity,
      'humidityEn': humidityEn,
      'size': size,
      'sizeEn': sizeEn,
      'careGuide': careGuide,
      'careGuideEn': careGuideEn,
      'updatedAt': updatedAt?.toIso8601String(),
      'plantAge': plantAge,
      'plantHeight': plantHeight,
      'potSize': potSize,
      'potType': potType,
      'wholesalePrice': wholesalePrice,
      'minWholesaleQty': minWholesaleQty,
      'deliveryAvailable': deliveryAvailable,
    };
  }

  factory Plant.fromMap(Map<String, dynamic> map, [String? docId]) {
    final rawVarieties = map['varieties'];
    List<PlantVariety> varsList = [];
    if (rawVarieties is List) {
      varsList = rawVarieties
          .map((v) => PlantVariety.fromMap(Map<String, dynamic>.from(v as Map)))
          .toList();
    }
    DateTime? uDate;
    if (map['updatedAt'] != null) {
      try {
        uDate = DateTime.parse(map['updatedAt'].toString());
      } catch (_) {}
    }

    final rawNameEn = (map['nameEn'] ?? map['name'] ?? map['plantName'] ?? '').toString();
    final rawNameMr = (map['nameMr'] ?? map['name'] ?? map['plantName'] ?? '').toString();
    final rawCategory = (map['category'] ?? map['cat'] ?? 'फुलझाडे').toString();

    // Check all possible image fields saved by admins or web forms
    final rawImg = (map['imageUrl'] ??
            map['image'] ??
            map['photo'] ??
            map['photoUrl'] ??
            map['img'] ??
            map['imgUrl'] ??
            map['picture'] ??
            (map['images'] is List && (map['images'] as List).isNotEmpty ? map['images'][0] : null) ??
            '')
        .toString()
        .trim();

    final resolvedImg = rawImg.isNotEmpty
        ? rawImg
        : Plant.getFallbackImageFor(
            name: "$rawNameEn $rawNameMr",
            category: rawCategory,
          );

    final rawSubcategory = map['subcategory']?.toString();
    final rawCategoryId = (map['categoryId'] ?? map['category_id'])?.toString().trim();

    return Plant(
      id: docId ?? map['id'] ?? '',
      nurseryId: map['nurseryId'] ?? '',
      nameEn: rawNameEn,
      nameMr: rawNameMr,
      scientificName: map['scientificName'],
      category: rawCategory,
      categoryId: (rawCategoryId != null && rawCategoryId.isNotEmpty)
          ? rawCategoryId
          : resolveCategoryId(rawCategory, rawSubcategory),
      subcategory: rawSubcategory,
      description: map['description'] ?? '',
      descriptionEn: map['descriptionEn'],
      imageUrl: resolvedImg,
      varieties: varsList,
      isActive: map['isActive'] ?? true,
      sunlight: map['sunlight'],
      sunlightEn: map['sunlightEn'],
      watering: map['watering'],
      wateringEn: map['wateringEn'],
      humidity: map['humidity'],
      humidityEn: map['humidityEn'],
      size: map['size'],
      sizeEn: map['sizeEn'],
      careGuide: map['careGuide'],
      careGuideEn: map['careGuideEn'],
      updatedAt: uDate,
      plantAge: map['plantAge'],
      plantHeight: map['plantHeight'],
      potSize: map['potSize'],
      potType: map['potType'],
      wholesalePrice: (map['wholesalePrice'] is num) ? (map['wholesalePrice'] as num).toDouble() : null,
      minWholesaleQty: (map['minWholesaleQty'] is num) ? (map['minWholesaleQty'] as num).toInt() : null,
      deliveryAvailable: map['deliveryAvailable'] ?? true,
    );
  }
}

/// Represents a plant saved in user's virtual garden / care tracker
class UserGardenPlant {
  final String id;
  final String plantId;
  final String customNickname;
  final String? customNicknameEn;
  final String plantNameMr;
  final String plantNameEn;
  final String imageUrl;
  final String category;
  final String locationType; // 'Indoor', 'Outdoor', 'Garden'
  final int wateringIntervalDays;
  final DateTime addedDate;
  DateTime lastWateredDate;
  DateTime? lastFertilizedDate;
  final List<String> notes;

  UserGardenPlant({
    required this.id,
    required this.plantId,
    required this.customNickname,
    this.customNicknameEn,
    required this.plantNameMr,
    required this.plantNameEn,
    required this.imageUrl,
    required this.category,
    this.locationType = "Outdoor",
    this.wateringIntervalDays = 2,
    required this.addedDate,
    required this.lastWateredDate,
    this.lastFertilizedDate,
    List<String>? notes,
  }) : notes = notes ?? [];

  String getNickname(bool isMr) {
    if (isMr) return customNickname;
    return (customNicknameEn != null && customNicknameEn!.isNotEmpty) ? customNicknameEn! : customNickname;
  }

  String getLocationType(bool isMr) {
    if (!isMr) return locationType;
    switch (locationType.toLowerCase()) {
      case "indoor":
        return "घरामध्ये";
      case "outdoor":
        return "बाहेर";
      case "garden":
        return "परसात / बागेत";
      default:
        return locationType;
    }
  }

  /// Days elapsed since last watered
  int get daysSinceWatered => DateTime.now().difference(lastWateredDate).inDays;

  /// Whether plant is thirsty today
  bool get needsWaterToday => daysSinceWatered >= wateringIntervalDays;

  /// Approximate hydration percentage (0% to 100%)
  int get hydrationPercent {
    if (wateringIntervalDays <= 0) return 100;
    final remainingDays = wateringIntervalDays - daysSinceWatered;
    if (remainingDays <= 0) return 20;
    final pct = (remainingDays / wateringIntervalDays) * 100;
    return pct.clamp(20, 100).toInt();
  }

  void waterNow() {
    lastWateredDate = DateTime.now();
  }

  void fertilizeNow() {
    lastFertilizedDate = DateTime.now();
  }

  String getDisplayName(bool isMr) {
    if (isMr) {
      if (plantNameMr.trim().isNotEmpty) return plantNameMr.trim();
      return _translatePlantToMr(plantNameEn.trim());
    } else {
      if (plantNameEn.trim().isNotEmpty) return plantNameEn.trim();
      return _translatePlantToEn(plantNameMr.trim());
    }
  }
}

// ================= TRANSLATION DICTIONARIES & HELPERS =================

const Map<String, String> _plantMrToEn = {
  // Fruits & Fruit Trees
  "केशर आंबा": "Kesar Mango",
  "हापूस आंबा": "Alphonso Mango",
  "दशेरी आंबा": "Dasheri Mango",
  "तोतापुरी आंबा": "Totapuri Mango",
  "लंगडा आंबा": "Langra Mango",
  "आंबा": "Mango",
  "सरदार पेरू": "Sardar Guava",
  "लखनौ पेरू": "Lucknow Guava",
  "तैवान पेरू": "Taiwan Pink Guava",
  "पेरू": "Guava",
  "भगवा डाळिंब": "Bhagwa Pomegranate",
  "गणेश डाळिंब": "Ganesh Pomegranate",
  "डाळिंब": "Pomegranate",
  "कालीपट्टी चिकू": "Kalipatti Sapota",
  "क्रिकेट बॉल चिकू": "Cricket Ball Sapota",
  "चिकू": "Chikoo (Sapota)",
  "कागदी लिंबू": "Kagzi Lime",
  "साई सरबती लिंबू": "Sai Sarbati Lemon",
  "लिंबू": "Lemon",
  "बाणवली नारळ": "Banavali Coconut",
  "टी एक्स डी नारळ": "TxD Hybrid Coconut",
  "प्रताप नारळ": "Pratap Coconut",
  "नारळ": "Coconut",
  "बालानगर सीताफळ": "Balanagar Custard Apple",
  "गोल्डन सीताफळ": "Golden Custard Apple",
  "सीताफळ": "Custard Apple",
  "ओडीसी शेवगा": "ODC Drumstick",
  "पीकेएम १ शेवगा": "PKM-1 Drumstick",
  "शेवगा": "Drumstick (Moringa)",
  "पुणे अंजीर": "Pune Fig",
  "अंजीर": "Fig",
  "मोसंबी": "Sweet Lime",
  "संत्रा": "Orange",
  "कृष्णा आवळा": "Krishna Amla",
  "कांचन आवळा": "Kanchan Amla",
  "आवळा": "Amla (Gooseberry)",
  "बहाडोली जांभूळ": "Bahadoli Jamun",
  "जांभूळ": "Jamun (Black Plum)",
  "फणस": "Jackfruit",
  "ॲपल बोर": "Apple Ber",
  "बोर": "Indian Jujube (Ber)",
  "तैवान रेड लेडी पपई": "Taiwan Red Lady Papaya",
  "पपई": "Papaya",
  "ड्रॅगन फ्रूट": "Dragon Fruit",

  // Flowers & Flowering Plants
  "कलकत्ता झेंडू": "Calcutta Marigold",
  "अष्टगंध झेंडू": "Ashtagandha Marigold",
  "पिवळा झेंडू": "Yellow Marigold",
  "केशरी झेंडू": "Orange Marigold",
  "झेंडू": "Marigold",
  "डच गुलाब": "Dutch Rose",
  "काश्मिरी गुलाब": "Kashmiri Rose",
  "गावरान गुलाब": "Country Fragrant Rose",
  "गुलाब": "Rose",
  "मोगरा": "Mogra (Jasmine)",
  "बेला मोगरा": "Bela Jasmine",
  "जास्वंद": "Hibiscus",
  "पुणे जास्वंद": "Pune Hibiscus",
  "ऑस्ट्रेलियन जास्वंद": "Australian Hibiscus",
  "सोनचाफा": "Golden Champa",
  "चाफा": "Champa (Plumeria)",
  "शेवंती": "Chrysanthemum",
  "सदाफुली": "Periwinkle (Vinca)",
  "बोगनवेल": "Bougainvillea",
  "निशिगंध": "Tuberose (Nishigandha)",
  "पारिजात": "Parijat (Night Jasmine)",
  "मधुमालती": "Madhumalti (Rangoon Creeper)",
  "गुलमोहर": "Gulmohar",

  // Indoor & Ornamental
  "अरेका पाम": "Areca Palm",
  "पाम": "Palm",
  "स्नेक प्लांट": "Snake Plant",
  "मनी प्लांट": "Money Plant",
  "रबर प्लांट": "Rubber Plant",
  "झेड प्लांट": "ZZ Plant",
  "झीझी प्लांट": "ZZ Plant",
  "स्पायडर प्लांट": "Spider Plant",
  "पीस लिली": "Peace Lily",
  "मॉन्स्टेरा": "Monstera Deliciosa",
  "क्रोटॉन": "Croton",
  "फर्न": "Boston Fern",
  "एन्थुरियम": "Anthurium",
  "कॅक्टस": "Cactus",
  "सक्युलंट": "Succulent",
  "बोन्साय": "Bonsai",

  // Vegetables & Herbs
  "टोमॅटो": "Tomato",
  "अभिनव टोमॅटो": "Abhinav Tomato",
  "मिरची": "Chilli",
  "ज्वाला मिरची": "Jwala Green Chilli",
  "वांगी": "Brinjal (Eggplant)",
  "मांजरी गोटा वांगी": "Manjari Gota Brinjal",
  "कोथिंबीर": "Coriander",
  "पालक": "Spinach",
  "मेथी": "Fenugreek",
  "कांदा रोपे": "Onion Seedlings",
  "कांदा": "Onion",
  "आले": "Ginger",
  "हळद": "Turmeric",

  // Medicinal & Sacred
  "तुळस": "Holy Basil (Tulsi)",
  "कृष्ण तुळस": "Krishna Tulsi",
  "राम तुळस": "Rama Tulsi",
  "कोरफड": "Aloe Vera",
  "एलोव्हेरा": "Aloe Vera",
  "गवती चहा": "Lemongrass",
  "कडुलिंब": "Neem Tree",
  "अश्वगंधा": "Ashwagandha",
  "शतावरी": "Shatavari",
  "गुळवेल": "Giloy",
  "पानवेल": "Betel Leaf (Paan)",

  // Farm, Timber & Forestry
  "सागवान": "Teak Wood",
  "साग": "Teak",
  "टिशू कल्चर सागवान": "Tissue Culture Teak",
  "महोगनी": "African Mahogany",
  "बांबू": "Bamboo",
  "भीमा बांबू": "Bhima Bamboo",
  "सुबाभूळ": "Subabul",
  "चंदन": "Sandalwood",
  "रक्तचंदन": "Red Sandalwood",
  "सिल्व्हर ओक": "Silver Oak",
  "कदंब": "Kadamba Tree",
  "वड": "Banyan Tree",
  "पिंपळ": "Peepal Tree",
  "उंबर": "Cluster Fig (Umbar)",
};

const Map<String, String> _varietyMrToEn = {
  "कलमी रोप (कुंडीत)": "Grafted Plant (Potted)",
  "कलमी रोप": "Grafted Plant",
  "कलमी झाड": "Grafted Tree",
  "कलमी": "Grafted",
  "ट्रे रोप": "Tray Seedling",
  "ट्रे रोपे": "Tray Seedlings",
  "रोप (पिशवी)": "Polybag Plant",
  "पिशवीतील रोप": "Polybag Plant",
  "कुंडीतील रोप": "Potted Plant",
  "कुंडी रोप": "Potted Plant",
  "हायब्रिड": "Hybrid",
  "हायब्रीड": "Hybrid",
  "हायब्रिड रंग व्हरायटी": "Hybrid Color Variety",
  "देशी": "Desi / Native",
  "गावरान": "Native Variety",
  "देशी सुवासिक जात": "Fragrant Native Variety",
  "१.५ फूट कुंडी": "1.5 ft Pot",
  "२ वर्षे जुने कलमी रोप": "2-Year Old Graft",
  "३ वर्षे मोठे झाड": "3-Year Old Big Plant",
  "बहाडोली मोठी जात": "Bahadoli Large Variety",
  "लाल / पिवळा रंग": "Red / Yellow Color",
  "सेंद्रिय खत पिशवी": "Organic Fertilizer Bag",
  "१०० रोपांचा ट्रे": "Tray of 100 Seedlings",
  "५० रोपांचा ट्रे": "Tray of 50 Seedlings",
  "सुगंधित फुलझाड": "Fragrant Flowering Plant",
};

String _translatePlantToEn(String mrName) {
  final clean = mrName.trim();
  if (clean.isEmpty) return "";
  if (_plantMrToEn.containsKey(clean)) return _plantMrToEn[clean]!;

  for (final entry in _plantMrToEn.entries) {
    if (entry.key.toLowerCase() == clean.toLowerCase()) {
      return entry.value;
    }
  }

  for (final entry in _plantMrToEn.entries) {
    if (clean.toLowerCase().contains(entry.key.toLowerCase())) {
      return clean.replaceAll(entry.key, entry.value);
    }
  }

  // Keyword fallbacks
  final lower = clean.toLowerCase();
  if (lower.contains("गुलाब")) return "Rose";
  if (lower.contains("केशर") || lower.contains("आंबा") || lower.contains("हापूस")) return "Mango";
  if (lower.contains("डाळिंब")) return "Pomegranate";
  if (lower.contains("पेरू")) return "Guava";
  if (lower.contains("झेंडू")) return "Marigold";
  if (lower.contains("मोगरा")) return "Jasmine";
  if (lower.contains("जास्वंद")) return "Hibiscus";
  if (lower.contains("लिंबू")) return "Lemon";
  if (lower.contains("तुळस")) return "Tulsi";
  if (lower.contains("टोमॅटो")) return "Tomato";
  if (lower.contains("मिरची")) return "Chilli";
  if (lower.contains("वांगी")) return "Brinjal";
  if (lower.contains("नारळ")) return "Coconut";
  if (lower.contains("सीताफळ")) return "Custard Apple";
  if (lower.contains("चिकू")) return "Chikoo";
  if (lower.contains("शेवगा")) return "Drumstick";
  if (lower.contains("कोरफड")) return "Aloe Vera";
  if (lower.contains("कडुलिंब")) return "Neem";
  if (lower.contains("बांबू")) return "Bamboo";
  if (lower.contains("सागवान") || lower.contains("साग")) return "Teak Wood";
  if (lower.contains("कांदा")) return "Onion";

  return clean;
}

String _translatePlantToMr(String enName) {
  final clean = enName.trim();
  if (clean.isEmpty) return "";

  for (final entry in _plantMrToEn.entries) {
    if (entry.value.toLowerCase() == clean.toLowerCase()) {
      return entry.key;
    }
  }

  for (final entry in _plantMrToEn.entries) {
    if (clean.toLowerCase().contains(entry.value.toLowerCase())) {
      return clean.replaceAll(RegExp(RegExp.escape(entry.value), caseSensitive: false), entry.key);
    }
  }

  // Keyword fallbacks for common names typed in English
  final lower = clean.toLowerCase();
  if (lower == "rose" || lower.contains("rose")) return "गुलाब";
  if (lower == "mango" || lower.contains("mango")) {
    if (lower.contains("kesar")) return "केशर आंबा";
    if (lower.contains("alphonso") || lower.contains("hapus")) return "हापूस आंबा";
    return "आंबा";
  }
  if (lower.contains("pomegranate") || lower.contains("pomegranayte")) return "डाळिंब";
  if (lower == "guava" || lower.contains("guava")) return "पेरू";
  if (lower == "marigold" || lower.contains("marigold")) return "झेंडू";
  if (lower == "jasmine" || lower.contains("jasmine") || lower.contains("mogra")) return "मोगरा";
  if (lower == "lemon" || lower.contains("lemon") || lower.contains("lime")) return "लिंबू";
  if (lower == "hibiscus" || lower.contains("hibiscus")) return "जास्वंद";
  if (lower == "tomato" || lower.contains("tomato")) return "टोमॅटो";
  if (lower == "chilli" || lower.contains("chilli") || lower.contains("mirchi")) return "मिरची";
  if (lower == "brinjal" || lower.contains("brinjal") || lower.contains("eggplant")) return "वांगी";
  if (lower == "tulsi" || lower.contains("tulsi") || lower.contains("basil")) return "तुळस";
  if (lower == "coconut" || lower.contains("coconut")) return "नारळ";
  if (lower == "custard apple" || lower.contains("custard")) return "सीताफळ";
  if (lower == "chikoo" || lower.contains("chikoo") || lower.contains("sapota")) return "चिकू";
  if (lower == "aloe vera" || lower.contains("aloe")) return "कोरफड";
  if (lower == "neem" || lower.contains("neem")) return "कडुलिंब";
  if (lower == "bamboo" || lower.contains("bamboo")) return "बांबू";
  if (lower == "banana" || lower.contains("banana")) return "केळी";
  if (lower == "onion" || lower.contains("onion")) return "कांदा";
  if (lower == "ginger" || lower.contains("ginger")) return "आले";
  if (lower == "turmeric" || lower.contains("turmeric")) return "हळद";

  return clean;
}

String _translateVarietyToEn(String mrVariety) {
  final clean = mrVariety.trim();
  if (clean.isEmpty) return "";
  if (_varietyMrToEn.containsKey(clean)) return _varietyMrToEn[clean]!;

  for (final entry in _varietyMrToEn.entries) {
    if (clean.contains(entry.key)) {
      return clean.replaceAll(entry.key, entry.value);
    }
  }

  // Token level translations
  var translated = clean;
  translated = translated.replaceAll("कलमी", "Grafted");
  translated = translated.replaceAll("रोप", "Seedling");
  translated = translated.replaceAll("कुंडी", "Pot");
  translated = translated.replaceAll("ट्रे", "Tray");
  translated = translated.replaceAll("पिशवी", "Bag");
  translated = translated.replaceAll("देशी", "Desi");
  translated = translated.replaceAll("हायब्रिड", "Hybrid");
  translated = translated.replaceAll("वर्षे", "Years");
  translated = translated.replaceAll("फूट", "ft");
  return translated;
}

String _translateVarietyToMr(String enVariety) {
  final clean = enVariety.trim();
  if (clean.isEmpty) return "";

  for (final entry in _varietyMrToEn.entries) {
    if (entry.value.toLowerCase() == clean.toLowerCase()) {
      return entry.key;
    }
  }
  return clean;
}

String _translateSpecToEn(String spec) {
  var s = spec.trim();
  s = s.replaceAll("६+ तास ऊन", "6+ hrs direct sun");
  s = s.replaceAll("तास ऊन", "hrs direct sun");
  s = s.replaceAll("ऊन", "Sunlight");
  s = s.replaceAll("सावली", "Shade");
  s = s.replaceAll("२ दिवसांनी", "Every 2 days");
  s = s.replaceAll("दिवसांनी", "days");
  s = s.replaceAll("दिवस", "days");
  s = s.replaceAll("साधारण", "Moderate");
  s = s.replaceAll("मध्यम", "Medium");
  s = s.replaceAll("आर्द्र", "Humid");
  s = s.replaceAll("फूट", "ft");
  return s;
}

String _translateDescriptionToEn(String desc) {
  var s = desc.trim();
  s = s.replaceAll("भरपूर फळे देणारी व खात्रीशीर प्रमाणित जात", "High yielding and certified variety");
  s = s.replaceAll("खात्रीशीर प्रमाणित जात", "Certified quality plant");
  s = s.replaceAll("दर्जेदार रोपे", "Quality seedlings");
  s = s.replaceAll("घरपोच डिलिव्हरी उपलब्ध", "Doorstep delivery available");
  return s;
}
