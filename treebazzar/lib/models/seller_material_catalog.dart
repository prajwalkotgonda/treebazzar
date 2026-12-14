import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'nursery_model.dart';
import 'plant_model.dart';

class SellerCategoryItem {
  final String id;
  final String nameMr;
  final String nameEn;
  final String? nameHi;
  final String? nameGu;
  final String? nameKn;
  final String? nameTa;

  final String descriptionMr;
  final String descriptionEn;
  final String? descriptionHi;
  final String? descriptionGu;
  final String? descriptionKn;
  final String? descriptionTa;

  final IconData icon;
  final Color accentColor;
  final List<SellerSubItem> subItems;
  final String emoji;

  const SellerCategoryItem({
    required this.id,
    required this.nameMr,
    required this.nameEn,
    this.nameHi,
    this.nameGu,
    this.nameKn,
    this.nameTa,
    required this.descriptionMr,
    required this.descriptionEn,
    this.descriptionHi,
    this.descriptionGu,
    this.descriptionKn,
    this.descriptionTa,
    required this.icon,
    required this.accentColor,
    required this.subItems,
    this.emoji = "🌿",
  });

  String getName(dynamic sOrLang) {
    AppLanguage lang;
    if (sOrLang is AppLanguage) {
      lang = sOrLang;
    } else if (sOrLang is S) {
      lang = sOrLang.lang;
    } else {
      lang = AppLanguage.mr;
    }
    switch (lang) {
      case AppLanguage.mr:
        return nameMr;
      case AppLanguage.en:
        return nameEn;
      case AppLanguage.hi:
        return (nameHi != null && nameHi!.isNotEmpty) ? nameHi! : nameMr;
      case AppLanguage.gu:
        return (nameGu != null && nameGu!.isNotEmpty) ? nameGu! : nameMr;
      case AppLanguage.kn:
        return (nameKn != null && nameKn!.isNotEmpty) ? nameKn! : nameEn;
      case AppLanguage.ta:
        return (nameTa != null && nameTa!.isNotEmpty) ? nameTa! : nameEn;
      case AppLanguage.te:
        return nameEn;
      case AppLanguage.bn:
        return (nameHi != null && nameHi!.isNotEmpty) ? nameHi! : nameEn;
    }
  }

  String getDescription(dynamic sOrLang) {
    AppLanguage lang;
    if (sOrLang is AppLanguage) {
      lang = sOrLang;
    } else if (sOrLang is S) {
      lang = sOrLang.lang;
    } else {
      lang = AppLanguage.mr;
    }
    switch (lang) {
      case AppLanguage.mr:
        return descriptionMr;
      case AppLanguage.en:
        return descriptionEn;
      case AppLanguage.hi:
        return (descriptionHi != null && descriptionHi!.isNotEmpty) ? descriptionHi! : descriptionMr;
      case AppLanguage.gu:
        return (descriptionGu != null && descriptionGu!.isNotEmpty) ? descriptionGu! : descriptionMr;
      case AppLanguage.kn:
        return (descriptionKn != null && descriptionKn!.isNotEmpty) ? descriptionKn! : descriptionEn;
      case AppLanguage.ta:
        return (descriptionTa != null && descriptionTa!.isNotEmpty) ? descriptionTa! : descriptionEn;
      case AppLanguage.te:
        return descriptionEn;
      case AppLanguage.bn:
        return (descriptionHi != null && descriptionHi!.isNotEmpty) ? descriptionHi! : descriptionEn;
    }
  }
}

class SellerSubItem {
  final String id;
  final String nameMr;
  final String nameEn;
  final String? nameHi;
  final String? nameGu;
  final String? nameKn;
  final String? nameTa;

  const SellerSubItem({
    required this.id,
    required this.nameMr,
    required this.nameEn,
    this.nameHi,
    this.nameGu,
    this.nameKn,
    this.nameTa,
  });

  String getName(dynamic sOrLang) {
    AppLanguage lang;
    if (sOrLang is AppLanguage) {
      lang = sOrLang;
    } else if (sOrLang is S) {
      lang = sOrLang.lang;
    } else {
      lang = AppLanguage.mr;
    }
    switch (lang) {
      case AppLanguage.mr:
        return nameMr;
      case AppLanguage.en:
        return nameEn;
      case AppLanguage.hi:
        return (nameHi != null && nameHi!.isNotEmpty) ? nameHi! : nameMr;
      case AppLanguage.gu:
        return (nameGu != null && nameGu!.isNotEmpty) ? nameGu! : nameMr;
      case AppLanguage.kn:
        return (nameKn != null && nameKn!.isNotEmpty) ? nameKn! : nameEn;
      case AppLanguage.ta:
        return (nameTa != null && nameTa!.isNotEmpty) ? nameTa! : nameEn;
      case AppLanguage.te:
        return nameEn;
      case AppLanguage.bn:
        return (nameHi != null && nameHi!.isNotEmpty) ? nameHi! : nameEn;
    }
  }
}

class SellerMaterialCatalog {
  /// Complete 15 Business Categories for Sellers and Marketplace
  static const List<SellerCategoryItem> categories = [
    // ── 1. Nursery & Plants Producer ─────────────────────────────────────────
    SellerCategoryItem(
      id: "nursery_plants",
      nameMr: "रोपवाटिका, नर्सरी व रोपे उत्पादक",
      nameEn: "Nursery & Plants Producer",
      nameHi: "नर्सरी, पौधशाला व पौधे उत्पादक",
      nameGu: "નર્સરી અને છોડ ઉત્પાદક",
      nameKn: "ನರ್ಸರಿ ಮತ್ತು ಸಸಿ ಉತ್ಪಾದಕರು",
      nameTa: "நர்சரி மற்றும் தாவர உற்பத்தியாளர்கள்",
      descriptionMr: "रोपवाटिका, नर्सरी, फळझाडे, फुलझाडे व कलमे विक्रेते",
      descriptionEn: "Nursery plants, grafts, fruit & flowering plant sellers",
      descriptionHi: "नर्सरी पौधे, फलदार, फूलदार पौधे और कलमें विक्रेता",
      descriptionGu: "નર્સરી છોડ, કલમો, ફળ અને ફૂલના છોડ વેચાણકર્તા",
      descriptionKn: "ನರ್ಸರಿ ಸಸಿಗಳು, ಕಸಿ ಗಿಡಗಳು, ಹಣ್ಣು ಮತ್ತು ಹೂವಿನ ಗಿಡಗಳು",
      descriptionTa: "நர்சரி தாவரங்கள், ஒட்டுகள், பழ மற்றும் மலர் தாவரங்கள்",
      icon: Icons.local_florist_rounded,
      accentColor: Color(0xFF1E5631),
      emoji: "🌿",
      subItems: [
        SellerSubItem(
          id: "fruit_plants",
          nameMr: "फळझाडे कलमे",
          nameEn: "Fruit Plants & Grafts",
          nameHi: "फलदार पौधे व कलमें",
          nameGu: "ફળના છોડ અને કલમો",
          nameKn: "ಹಣ್ಣಿನ ಗಿಡಗಳು ಮತ್ತು ಕಸಿ",
          nameTa: "பழ மரங்கள் மற்றும் ஒட்டுகள்",
        ),
        SellerSubItem(
          id: "flowering_plants",
          nameMr: "फुलझाडे",
          nameEn: "Flowering Plants",
          nameHi: "फूलदार पौधे",
          nameGu: "ફૂલના છોડ",
          nameKn: "ಹೂವಿನ ಗಿಡಗಳು",
          nameTa: "மலர் தாவரங்கள்",
        ),
        SellerSubItem(
          id: "indoor_plants",
          nameMr: "इनडोअर व शोभेची झाडे",
          nameEn: "Indoor & Ornamental Plants",
          nameHi: "इनडोर व सजावटी पौधे",
          nameGu: "ઇન્ડોર અને શોભીતા છોડ",
          nameKn: "ಇಂಡೋರ್ ಮತ್ತು ಅಲಂಕಾರಿಕ ಗಿಡಗಳು",
          nameTa: "உட்புற மற்றும் அலங்கார தாவரங்கள்",
        ),
        SellerSubItem(
          id: "vegetable_seedlings",
          nameMr: "भाजीपाला रोपे",
          nameEn: "Vegetable Seedlings",
          nameHi: "सब्जियों के पौधे",
          nameGu: "શાકભાજીના રોપા",
          nameKn: "ತರಕಾರಿ ಸಸಿಗಳು",
          nameTa: "காய்கறி நாற்றுகள்",
        ),
        SellerSubItem(
          id: "shade_trees",
          nameMr: "सावलीची व वनझाडे",
          nameEn: "Shade & Forest Trees",
          nameHi: "छायादार व वन वृक्ष",
          nameGu: "છાંયડાવાળા અને વન વૃક્ષો",
          nameKn: "ನೆರಳಿನ ಮತ್ತು ಅರಣ್ಯ ಮರಗಳು",
          nameTa: "நிழல் மற்றும் வன மரங்கள்",
        ),
      ],
    ),

    // ── 2. Tissue Culture Lab & Plants ──────────────────────────────────────
    SellerCategoryItem(
      id: "tissue_culture",
      nameMr: "टिश्युकल्चर लॅब / वनस्पती",
      nameEn: "Tissue Culture Lab & Plants",
      nameHi: "टिशू कल्चर लैब / पौधे",
      nameGu: "ટિશ્યુ કલ્ચર લેબ / છોડ",
      nameKn: "ಟಿಶ್ಯೂ ಕಲ್ಚರ್ ಲ್ಯಾಬ್ / ಸಸಿಗಳು",
      nameTa: "திசு வளர்ப்பு ஆய்வகம் / தாவரங்கள்",
      descriptionMr: "टिश्युकल्चर वनस्पती, मायक्रोप्रोपगेशन लॅब सामग्री",
      descriptionEn: "Tissue culture plants & micro-propagation lab supplies",
      descriptionHi: "टिशू कल्चर पौधे और सूक्ष्म प्रवर्धन सामग्री",
      descriptionGu: "ટિશ્યુ કલ્ચર છોડ અને લેબ સામગ્રી",
      descriptionKn: "ಟಿಶ್ಯೂ ಕಲ್ಚರ್ ಸಸಿಗಳು ಮತ್ತು ಲ್ಯಾಬ್ ಸಾಮಗ್ರಿಗಳು",
      descriptionTa: "திசு வளர்ப்பு தாவரங்கள் மற்றும் ஆய்வக பொருட்கள்",
      icon: Icons.biotech_rounded,
      accentColor: Color(0xFF00838F),
      emoji: "🔬",
      subItems: [
        SellerSubItem(
          id: "tc_plants",
          nameMr: "टिश्युकल्चर वनस्पती",
          nameEn: "Tissue Culture Plants",
          nameHi: "टिशू कल्चर पौधे",
          nameGu: "ટિશ્યુ કલ્ચર છોડ",
          nameKn: "ಟಿಶ್ಯೂ ಕಲ್ಚರ್ ಸಸಿಗಳು",
          nameTa: "திசு வளர்ப்பு தாவரங்கள்",
        ),
        SellerSubItem(
          id: "tc_banana",
          nameMr: "केळी व ऊस टिश्युकल्चर",
          nameEn: "Banana & Sugarcane TC",
          nameHi: "केला व गन्ना टिशू कल्चर",
          nameGu: "કેળા અને શેરડી ટિશ્યુ કલ્ચર",
          nameKn: "ಬಾಳೆ ಮತ್ತು ಕಬ್ಬು ಟಿಶ್ಯೂ ಕಲ್ಚರ್",
          nameTa: "வாழை மற்றும் கரும்பு திசு வளர்ப்பு",
        ),
        SellerSubItem(
          id: "tc_lab_media",
          nameMr: "लॅब मीडिया व सामग्री",
          nameEn: "Lab Media & Supplies",
          nameHi: "लैब मीडिया और सामग्री",
          nameGu: "લેબ મીડિયા અને સામગ્રી",
          nameKn: "ಲ್ಯಾಬ್ ಮಾಧ್ಯಮ ಮತ್ತು ಸಾಮಗ್ರಿಗಳು",
          nameTa: "ஆய்வக ஊடகம் மற்றும் பொருட்கள்",
        ),
      ],
    ),

    // ── 3. Cocopeat Producer ────────────────────────────────────────────────
    SellerCategoryItem(
      id: "cocopeat",
      nameMr: "कोकोपीट उत्पादक",
      nameEn: "Cocopeat Producer",
      nameHi: "कोकोपीट उत्पादक",
      nameGu: "કોકોપીટ ઉત્પાદક",
      nameKn: "ಕೊಕೊಪೀಟ್ ಉತ್ಪಾದಕರು",
      nameTa: "கோகோபீட் உற்பத்தியாளர்",
      descriptionMr: "कोकोपीट ब्लॉक्स, पावडर, पॉटिंग मिक्स, परलाईट व माती मीडिया",
      descriptionEn: "Cocopeat blocks, powder, potting mix, perlite & growing media",
      descriptionHi: "कोकोपीट ब्लॉक, पाउडर, पोटिंग मिक्स और मिट्टी मीडिया",
      descriptionGu: "કોકોપીટ બ્લોક્સ, પાવડર, પોટિંગ મિક્સ અને મીડિયા",
      descriptionKn: "ಕೊಕೊಪೀಟ್ ಬ್ಲಾಕ್ಸ್, ಪುಡಿ, ಪಾಟಿಂಗ್ ಮಿಕ್ಸ್ ಮತ್ತು ಮಣ್ಣು",
      descriptionTa: "கோகோபீட் கட்டிகள், தூள் மற்றும் மண்பானை கலவை",
      icon: Icons.grass_rounded,
      accentColor: Color(0xFF5D4037),
      emoji: "🥥",
      subItems: [
        SellerSubItem(
          id: "cocopeat_block",
          nameMr: "कोकोपीट ब्लॉक्स व पावडर",
          nameEn: "Cocopeat Blocks & Powder",
          nameHi: "कोकोपीट ब्लॉक्स और पाउडर",
          nameGu: "કોકોપીટ બ્લોક્સ અને પાવડર",
          nameKn: "ಕೊಕೊಪೀಟ್ ಬ್ಲಾಕ್ಸ್ ಮತ್ತು ಪುಡಿ",
          nameTa: "கோகோபீட் கட்டிகள் மற்றும் தூள்",
        ),
        SellerSubItem(
          id: "potting_mix",
          nameMr: "पॉटिंग मिक्स",
          nameEn: "Ready Potting Mix",
          nameHi: "पोटिंग मिक्स",
          nameGu: "પોટિંગ મિક્સ",
          nameKn: "ಪಾಟಿಂಗ್ ಮಿಕ್ಸ್",
          nameTa: "பாட்டிங் மிக்ஸ்",
        ),
        SellerSubItem(
          id: "perlite_vermiculite",
          nameMr: "परलाईट व व्हर्मिक्युलाइट",
          nameEn: "Perlite & Vermiculite",
          nameHi: "परलाइट और वर्मीक्यूलाइट",
          nameGu: "પરલાઇટ અને વર્મીક્યુલાઇટ",
          nameKn: "ಪರ್ಲೈಟ್ ಮತ್ತು ವರ್ಮಿಕುಲೈಟ್",
          nameTa: "பெர்லைட் மற்றும் வெர்மிகுலைட்",
        ),
        SellerSubItem(
          id: "soil_garden",
          nameMr: "बागेची माती व माती मीडिया",
          nameEn: "Garden Soil & Growing Media",
          nameHi: "बगीचे की मिट्टी और मीडिया",
          nameGu: "બગીચાની માટી અને મીડિયા",
          nameKn: "ತೋಟದ ಮಣ್ಣು ಮತ್ತು ಮಾಧ್ಯಮ",
          nameTa: "தோட்ட மண் மற்றும் ஊடகம்",
        ),
      ],
    ),

    // ── 4. Seeds, Fertilizers & Pesticides ───────────────────────────────────
    SellerCategoryItem(
      id: "seeds_producer",
      nameMr: "बियाणे, खते आणि औषधे",
      nameEn: "Seeds, Fertilizers & Pesticides",
      nameHi: "बीज, खाद और दवाइयां",
      nameGu: "બિયારણ, ખાતર અને દવાઓ",
      nameKn: "ಬೀಜಗಳು, ರಸಗೊಬ್ಬರಗಳು ಮತ್ತು ಔಷಧಗಳು",
      nameTa: "விதைகள், உரங்கள் மற்றும் மருந்துகள்",
      descriptionMr: "भाजीपाला व शेती बियाणे, सेंद्रिय व रासायनिक खते आणि औषधे",
      descriptionEn: "Vegetable & farm seeds, organic/chemical fertilizers and plant medicines",
      descriptionHi: "सब्जी व कृषि बीज, जैविक और रासायनिक उर्वरक और दवाइयां",
      descriptionGu: "શાકભાજી અને કૃષિ બિયારણ, ખાતર અને દવાઓ",
      descriptionKn: "ತರಕಾರಿ ಮತ್ತು ಕೃಷಿ ಬೀಜಗಳು, ರಸಗೊಬ್ಬರಗಳು ಮತ್ತು ಬೆಳೆ ಔಷಧಗಳು",
      descriptionTa: "காய்கறி மற்றும் விவசாய விதைகள், உரங்கள் மற்றும் மருந்துகள்",
      icon: Icons.grain_rounded,
      accentColor: Color(0xFFEF8C00),
      emoji: "🌱",
      subItems: [
        SellerSubItem(
          id: "vegetable_seeds",
          nameMr: "भाजीपाला बियाणे",
          nameEn: "Vegetable Seeds",
          nameHi: "सब्जी के बीज",
          nameGu: "શાકભાજીના બીજ",
          nameKn: "ತರಕಾರಿ ಬೀಜಗಳು",
          nameTa: "காய்கறி விதைகள்",
        ),
        SellerSubItem(
          id: "flower_seeds",
          nameMr: "फुलझाड बियाणे",
          nameEn: "Flower Seeds",
          nameHi: "फूलों के बीज",
          nameGu: "ફૂલોના બીજ",
          nameKn: "ಹೂವಿನ ಬೀಜಗಳು",
          nameTa: "மலர் விதைகள்",
        ),
        SellerSubItem(
          id: "hybrid_seeds",
          nameMr: "हायब्रीड व शेती बियाणे",
          nameEn: "Hybrid & Farm Seeds",
          nameHi: "हाइब्रिड और कृषि बीज",
          nameGu: "હાઇબ્રિડ અને કૃષિ બીજ",
          nameKn: "ಹೈಬ್ರಿಡ್ ಮತ್ತು ಕೃಷಿ ಬೀಜಗಳು",
          nameTa: "வீரிய மற்றும் விவசாய விதைகள்",
        ),
        SellerSubItem(
          id: "organic_chemical_fertilizers",
          nameMr: "सेंद्रिय व रासायनिक खते",
          nameEn: "Organic & Chemical Fertilizers",
          nameHi: "जैविक और रासायनिक खाद",
          nameGu: "જૈવિક અને રાસાયણિક ખાતર",
          nameKn: "ಸಾವಯವ ಮತ್ತು ರಾಸಾಯನಿಕ ಗೊಬ್ಬರಗಳು",
          nameTa: "இயற்கை மற்றும் இரசாயன உரங்கள்",
        ),
        SellerSubItem(
          id: "pesticides_medicines",
          nameMr: "कीटकनाशके व कृषी औषधे",
          nameEn: "Pesticides & Crop Medicines",
          nameHi: "कीटनाशक और फसल सुरक्षा दवाएं",
          nameGu: "જંતુનાશક અને પાક સંરક્ષણ દવાઓ",
          nameKn: "ಕೀಟನಾಶಕ ಮತ್ತು ಬೆಳೆ ರಕ್ಷಣೆ ಔಷಧಗಳು",
          nameTa: "பூச்சிக்கொல்லி மற்றும் பயிர் மருந்துகள்",
        ),
        SellerSubItem(
          id: "fruit_seeds",
          nameMr: "फळझाडे व वन बियाणे",
          nameEn: "Fruit & Forest Seeds",
          nameHi: "फल और वन बीज",
          nameGu: "ફળ અને વન બીજ",
          nameKn: "ಹಣ್ಣು ಮತ್ತು ಅರಣ್ಯ ಬೀಜಗಳು",
          nameTa: "பழம் மற்றும் வன விதைகள்",
        ),
      ],
    ),

    // ── 5. Nursery Tray Producer ────────────────────────────────────────────
    SellerCategoryItem(
      id: "nursery_trays",
      nameMr: "नर्सरी ट्रे उत्पादक",
      nameEn: "Nursery Tray Producer",
      nameHi: "नर्सरी ट्रे उत्पादक",
      nameGu: "નર્સરી ટ્રે ઉત્પાદક",
      nameKn: "ನರ್ಸರಿ ಟ್ರೇ ಉತ್ಪಾದಕರು",
      nameTa: "நர்சரி தட்டு உற்பத்தியாளர்கள்",
      descriptionMr: "बियाणे व रोपे प्रोट्रे, कॅव्हिटी ट्रे व रूट ट्रेनर उत्पादक",
      descriptionEn: "Seedling cavity pro-trays, nursery trays & root trainers",
      descriptionHi: "सीडलिंग कैविटी प्रो-ट्रे, नर्सरी ट्रे और रूट ट्रेनर",
      descriptionGu: "સિડલિંગ કેવિટી પ્રો-ટ્રે, નર્સરી ટ્રે અને રૂટ ટ્રેનર",
      descriptionKn: "ಸೀಡ್ಲಿಂಗ್ ಪ್ರೊ-ಟ್ರೇಗಳು, ನರ್ಸರಿ ಟ್ರೇಗಳು ಮತ್ತು ರೂಟ್ ಟ್ರೇನರ್",
      descriptionTa: "நாற்று குழி தட்டுகள், நர்சரி தட்டுகள் மற்றும் வேர் பயிற்றுவிப்பாளர்கள்",
      icon: Icons.grid_view_rounded,
      accentColor: Color(0xFF8D6E63),
      emoji: "🪴",
      subItems: [
        SellerSubItem(
          id: "seedling_trays",
          nameMr: "बियाणे ट्रे / प्रो ट्रे (50, 98, 104)",
          nameEn: "Seedling Pro Trays (50, 98, 104)",
          nameHi: "सीडलिंग / प्रो ट्रे",
          nameGu: "સિડલિંગ / પ્રો ટ્રે",
          nameKn: "ಸೀಡ್ಲಿಂಗ್ / ಪ್ರೊ ಟ್ರೇಗಳು",
          nameTa: "விதைப்பு தட்டுகள்",
        ),
        SellerSubItem(
          id: "cavity_trays",
          nameMr: "कॅव्हिटी ट्रे",
          nameEn: "Cavity Trays",
          nameHi: "कैविटी ट्रे",
          nameGu: "કેવિટી ટ્રે",
          nameKn: "ಕ್ಯಾವಿಟಿ ಟ್ರೇಗಳು",
          nameTa: "குழி தட்டுகள்",
        ),
        SellerSubItem(
          id: "root_trainers",
          nameMr: "रूट ट्रेनर ट्रे",
          nameEn: "Root Trainer Trays",
          nameHi: "रूट ट्रेनर ट्रे",
          nameGu: "રૂટ ટ્રેનર ટ્રે",
          nameKn: "ರೂಟ್ ಟ್ರೇನರ್ ಟ್ರೇಗಳು",
          nameTa: "ரூட் ட்ரைனர் தட்டுகள்",
        ),
        SellerSubItem(
          id: "transport_trays",
          nameMr: "रोपे वाहतूक व फ्लॅट ट्रे",
          nameEn: "Plant Transport & Flat Trays",
          nameHi: "पौधा परिवहन व फ्लैट ट्रे",
          nameGu: "છોડ પરિવહન અને ફ્લેટ ટ્રે",
          nameKn: "ಸಸ್ಯ ಸಾರಿಗೆ ಮತ್ತು ಫ್ಲಾಟ್ ಟ್ರೇಗಳು",
          nameTa: "தாவர போக்குவரத்து மற்றும் தட்டையான தட்டுகள்",
        ),
      ],
    ),

    // ── 6. Nursery Machinery & Equipment Producer ───────────────────────────
    SellerCategoryItem(
      id: "machinery_equipment",
      nameMr: "नर्सरी मशिनरी व उपकरणे उत्पादक",
      nameEn: "Nursery Machinery & Equipment Producer",
      nameHi: "नर्सरी मशीनरी व उपकरण उत्पादक",
      nameGu: "નર્સરી મશીનરી અને સાધન ઉત્પાદક",
      nameKn: "ನರ್ಸರಿ ಯಂತ್ರೋಪಕರಣಗಳು ಮತ್ತು ಸಲಕರಣೆಗಳ ಉತ್ಪಾದಕರು",
      nameTa: "நர்சரி இயந்திரங்கள் மற்றும் உபகரண உற்பத்தியாளர்கள்",
      descriptionMr: "रोपवाटिका मशिनरी, स्प्रेअर, माती मिक्सर व ग्राफ्टिंग उपकरणे",
      descriptionEn: "Nursery machinery, sprayers, soil mixers & grafting equipment",
      descriptionHi: "नर्सरी मशीनरी, स्प्रेयर, मिट्टी मिक्सर और ग्राफ्टिंग उपकरण",
      descriptionGu: "નર્સરી મશીનરી, સ્પ્રેયર, માટી મિક્સર અને સાધનો",
      descriptionKn: "ನರ್ಸರಿ ಯಂತ್ರೋಪಕರಣಗಳು, ಸ್ಪ್ರೇಯರ್‌ಗಳು ಮತ್ತು ಉಪಕರಣಗಳು",
      descriptionTa: "நர்சரி இயந்திரங்கள், தெளிப்பான்கள் மற்றும் உபகரணங்கள்",
      icon: Icons.precision_manufacturing_rounded,
      accentColor: Color(0xFF37474F),
      emoji: "⚙️",
      subItems: [
        SellerSubItem(
          id: "sprayer_machine",
          nameMr: "फवारणी मशीन (पंप/यंत्र)",
          nameEn: "Sprayer Machines & Pumps",
          nameHi: "स्प्रेयर मशीन और पंप",
          nameGu: "સ્પ્રે મશીન અને પંપ",
          nameKn: "ಸ್ಪ್ರೇಯರ್ ಯಂತ್ರಗಳು",
          nameTa: "தெளிப்பான் இயந்திரங்கள்",
        ),
        SellerSubItem(
          id: "soil_mixer",
          nameMr: "माती मिक्सर व सीडर मशीन",
          nameEn: "Soil Mixer & Seeder Machine",
          nameHi: "मिट्टी मिक्सर व सीडर मशीन",
          nameGu: "માટી મિક્સર અને સીડર મશીન",
          nameKn: "ಮಣ್ಣು ಮಿಶ್ರಣ ಮತ್ತು ಬೀಜ ಯಂತ್ರ",
          nameTa: "மண் கலவை மற்றும் விதைப்பு இயந்திரம்",
        ),
        SellerSubItem(
          id: "cutting_tools",
          nameMr: "ग्राफ्टिंग व कटिंग साधने",
          nameEn: "Grafting & Cutting Tools",
          nameHi: "ग्राफ्टिंग और कटिंग टूल्स",
          nameGu: "ગ્રાફ્ટિંગ અને કટિંગ ટૂલ્સ",
          nameKn: "ಕಸಿ ಮತ್ತು ಕಟಿಂಗ್ ಉಪಕರಣಗಳು",
          nameTa: "ஒட்டு மற்றும் வெட்டு கருவிகள்",
        ),
        SellerSubItem(
          id: "pruning_tools",
          nameMr: "प्रूनर व कात्री / अवजारे",
          nameEn: "Pruners & Nursery Implements",
          nameHi: "प्रूनर और औजार",
          nameGu: "પ્રૂનર અને સાધનો",
          nameKn: "ಪ್ರೂನರ್ ಮತ್ತು ಉಪಕರಣಗಳು",
          nameTa: "புரூனர் மற்றும் நர்சரி கருவிகள்",
        ),
      ],
    ),

    // ── 7. Soil & Water Testing Labs ────────────────────────────────────────
    SellerCategoryItem(
      id: "soil_water_testing",
      nameMr: "माती व पाणी परीक्षण लॅब",
      nameEn: "Soil & Water Testing Labs",
      nameHi: "मृदा और जल परीक्षण लैब",
      nameGu: "માટી અને પાણી પરીક્ષણ લેબ",
      nameKn: "ಮಣ್ಣು ಮತ್ತು ನೀರು ಪರೀಕ್ಷಾ ಲ್ಯಾಬ್",
      nameTa: "மண் மற்றும் நீர் பரிசோதனை ஆய்வகங்கள்",
      descriptionMr: "माती व पाणी परीक्षण प्रयोगशाळा (सरकारी/खाजगी) सेवा व अहवाल",
      descriptionEn: "Soil and water testing laboratory services & reports",
      descriptionHi: "मृदा व जल परीक्षण प्रयोगशाला सेवाएं और रिपोर्ट",
      descriptionGu: "માટી-પાણી પરીક્ષણ પ્રયોગશાળા સેવાઓ અને રિપોર્ટ",
      descriptionKn: "ಮಣ್ಣು ಮತ್ತು ನೀರು ಪರೀಕ್ಷಾ ಲ್ಯಾಬ್ ಸೇವೆಗಳು ಮತ್ತು ವರದಿಗಳು",
      descriptionTa: "மண் மற்றும் நீர் பரிசோதனை ஆய்வக சேவைகள் மற்றும் அறிக்கைகள்",
      icon: Icons.science_rounded,
      accentColor: Color(0xFF6D4C41),
      emoji: "🧫",
      subItems: [
        SellerSubItem(
          id: "soil_test",
          nameMr: "माती परीक्षण लॅब (Soil Testing)",
          nameEn: "Soil Testing Services",
          nameHi: "मिट्टी परीक्षण लैब",
          nameGu: "માટી પરીક્ષણ લેબ",
          nameKn: "ಮಣ್ಣು ಪರೀಕ್ಷೆ",
          nameTa: "மண் பரிசோதனை",
        ),
        SellerSubItem(
          id: "water_test",
          nameMr: "पाणी परीक्षण लॅब (Water Testing)",
          nameEn: "Water Testing Services",
          nameHi: "जल परीक्षण लैब",
          nameGu: "પાણી પરીક્ષણ લેબ",
          nameKn: "ನೀರು ಪರೀಕ್ಷೆ",
          nameTa: "நீர் பரிசோதனை",
        ),
        SellerSubItem(
          id: "lab_chemicals",
          nameMr: "लॅब उपकरणे, टेस्टिंग किट व अहवाल",
          nameEn: "Lab Kits, Reports & Advisory",
          nameHi: "लैब उपकरण, रिपोर्ट और सलाह",
          nameGu: "લેબ સાધનો, રિપોર્ટ અને સલાહ",
          nameKn: "ಲ್ಯಾಬ್ ಕಿಟ್‌ಗಳು ಮತ್ತು ವರದಿಗಳು",
          nameTa: "ஆய்வக கிட்கள் மற்றும் அறிக்கைகள்",
        ),
      ],
    ),
  ];

  static SellerCategoryItem? findById(String id) {
    try {
      final q = id.toLowerCase().trim();
      return categories.firstWhere(
        (c) =>
            c.id == q ||
            (q == "seeds" && c.id == "seeds_producer") ||
            (q == "seeds_fertilizers" && c.id == "seeds_producer") ||
            (q == "pots" && c.id == "pots_planters") ||
            (q == "pots_trays_bags" && c.id == "pots_planters") ||
            (q == "trays" && c.id == "nursery_trays") ||
            (q == "tarpaulin" && c.id == "tarpaulin_shadnet") ||
            (q == "shadnet" && c.id == "tarpaulin_shadnet") ||
            (q == "irrigation" && c.id == "irrigation_pipes") ||
            (q == "fertilizers" && c.id == "fertilizers_pesticides") ||
            (q == "tools" && c.id == "nursery_tools") ||
            (q == "support" && c.id == "plant_support") ||
            (q == "packaging" && c.id == "packaging_transport") ||
            (q == "cattle" && c.id == "cattle_feed_allied") ||
            (q == "machinery" && c.id == "machinery_equipment") ||
            (q == "machinery_tools" && c.id == "machinery_equipment") ||
            (q == "lab_supplies" && c.id == "soil_water_testing") ||
            (q == "soil_testing" && c.id == "soil_water_testing") ||
            (q == "water_testing" && c.id == "soil_water_testing"),
      );
    } catch (_) {
      return null;
    }
  }

  static SellerCategoryItem? findByName(String name) {
    try {
      final q = name.toLowerCase().trim();
      return categories.firstWhere((c) =>
          c.id == q ||
          c.nameMr.toLowerCase() == q ||
          c.nameEn.toLowerCase() == q ||
          (c.nameHi != null && c.nameHi!.toLowerCase() == q) ||
          (c.nameGu != null && c.nameGu!.toLowerCase() == q) ||
          (c.nameKn != null && c.nameKn!.toLowerCase() == q) ||
          (c.nameTa != null && c.nameTa!.toLowerCase() == q) ||
          q.contains(c.nameMr.toLowerCase()) ||
          c.nameMr.toLowerCase().contains(q) ||
          q.contains(c.nameEn.toLowerCase()) ||
          c.nameEn.toLowerCase().contains(q));
    } catch (_) {
      return null;
    }
  }

  static bool isMaterialCategory(String spec) {
    final item = findByName(spec) ?? findById(spec);
    if (item != null) {
      return item.id != "nursery_plants";
    }
    final l = spec.toLowerCase();
    return l.contains("कुंडी") ||
        l.contains("पॉट") ||
        l.contains("बॅग") ||
        l.contains("कोकोपीट") ||
        l.contains("माती") ||
        l.contains("खत") ||
        l.contains("औषध") ||
        l.contains("बियाणे") ||
        l.contains("ट्रे") ||
        l.contains("मशिनरी") ||
        l.contains("उपकरण") ||
        l.contains("परीक्षण") ||
        l.contains("लॅब");
  }

  /// Checks whether a given [Nursery] belongs to the specified [SellerCategoryItem].
  static bool nurseryMatchesCategory({
    required Nursery nursery,
    required SellerCategoryItem category,
    List<Plant>? nurseryPlants,
  }) {
    final catId = category.id.toLowerCase().trim();

    // A live plant nursery can share the demo document ID.
    if (nursery.id == "nursery_01" &&
        (catId != "nursery_plants" || nursery.ownerUid == "owner_01")) {
      return false;
    }

    // 2. HIGHEST PRIORITY: If nursery has explicit sellerCategoryIds,
    // match strictly against them!
    if (nursery.sellerCategoryIds.isNotEmpty) {
      return nursery.sellerCategoryIds.any(
        (id) => id.toLowerCase().trim() == catId,
      );
    }

    // 3. If the nursery has active products uploaded under this category
    if (nurseryPlants != null && nurseryPlants.isNotEmpty) {
      return true;
    }

    final catNameMr = category.nameMr.toLowerCase().trim();
    final catNameEn = category.nameEn.toLowerCase().trim();

    // 4. Check nursery's registered specialties (strict exact match)
    for (final rawSpec in nursery.specialties) {
      final spec = rawSpec.toLowerCase().trim();
      if (spec.isEmpty) continue;

      // Exact match with category ID or full names
      if (spec == catId || spec == catNameMr || spec == catNameEn) {
        return true;
      }

      // Exact match against category subItems
      for (final sub in category.subItems) {
        final subId = sub.id.toLowerCase().trim();
        final subMr = sub.nameMr.toLowerCase().trim();
        final subEn = sub.nameEn.toLowerCase().trim();
        if (spec == subId || spec == subMr || spec == subEn) {
          return true;
        }
      }
    }

    // 5. Default fallback ONLY for nursery_plants when registered as standard plant nursery
    if (catId == "nursery_plants") {
      final isRopvatikaSpecialty = nursery.specialties.any((s) {
        final l = s.toLowerCase().trim();
        return l == "कलमी रोपे" ||
            l == "फुलझाडे" ||
            l == "फळझाडे" ||
            l == "रोपवाटिका" ||
            l == "रोपे" ||
            l == "झाडे" ||
            l.contains("grafted") ||
            l.contains("fruit trees") ||
            l.contains("indoor plants") ||
            l.contains("flowering plants") ||
            l.contains("ornamental") ||
            l.contains("seedling");
      });
      if (isRopvatikaSpecialty) return true;

      // Check if it has explicit specialties of any other specific category
      final hasOtherExplicitSpec = nursery.specialties.any((s) {
        final l = s.toLowerCase().trim();
        return l.contains("कोकोपीट") ||
            l.contains("परीक्षण") ||
            l.contains("मशिनरी") ||
            l.contains("ट्रे") ||
            l.contains("टिश्यु") ||
            l.contains("tissue") ||
            l.contains("खत") ||
            l.contains("कीटकनाशक") ||
            l.contains("बियाणे");
      });
      if (hasOtherExplicitSpec) return false;

      final nameLower = "${nursery.nurseryName} ${nursery.nurseryNameEn ?? ''}".toLowerCase();
      return nameLower.contains("रोपवाटिका") ||
          (nameLower.contains("नर्सरी") && !nameLower.contains("ट्रे") && !nameLower.contains("मशिनरी")) ||
          (nameLower.contains("nursery") && !nameLower.contains("tray") && !nameLower.contains("machin")) ||
          nameLower.contains("plants") ||
          nameLower.contains("plant") ||
          nameLower.contains("agro") ||
          nameLower.contains("ॲग्रो") ||
          nameLower.contains("farm") ||
          (nursery.specialties.isEmpty && nursery.sellerCategoryIds.isEmpty);
    }

    return false;
  }
}
