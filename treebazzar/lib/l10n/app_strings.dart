import '../models/plant_model.dart';
import 'app_catalog.dart';

enum AppLanguage { mr, en, hi, gu, kn, ta, te, bn }

class LanguageItem {
  final AppLanguage lang;
  final String nativeName;
  final String englishName;
  final String sampleGreeting;
  final String flagOrIcon;

  const LanguageItem({
    required this.lang,
    required this.nativeName,
    required this.englishName,
    required this.sampleGreeting,
    this.flagOrIcon = "🇮🇳",
  });
}

const List<LanguageItem> kAppLanguages = [
  LanguageItem(
    lang: AppLanguage.en,
    nativeName: "English",
    englishName: "English",
    sampleGreeting: "Welcome",
    flagOrIcon: "🌐",
  ),
  LanguageItem(
    lang: AppLanguage.mr,
    nativeName: "मराठी",
    englishName: "Marathi",
    sampleGreeting: "नमस्कार",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.hi,
    nativeName: "हिन्दी",
    englishName: "Hindi",
    sampleGreeting: "नमस्ते",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.gu,
    nativeName: "ગુજરાતી",
    englishName: "Gujarati",
    sampleGreeting: "નમસ્તે",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.kn,
    nativeName: "ಕನ್ನಡ",
    englishName: "Kannada",
    sampleGreeting: "ನಮಸ್ಕಾರ",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.ta,
    nativeName: "தமிழ்",
    englishName: "Tamil",
    sampleGreeting: "வணக்கம்",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.te,
    nativeName: "తెలుగు",
    englishName: "Telugu",
    sampleGreeting: "నమస్కారం",
    flagOrIcon: "🇮🇳",
  ),
  LanguageItem(
    lang: AppLanguage.bn,
    nativeName: "বাংলা",
    englishName: "Bengali",
    sampleGreeting: "নমস্কার",
    flagOrIcon: "🇮🇳",
  ),
];

class S {
  final AppLanguage lang;
  const S(this.lang);

  bool get isMr => lang == AppLanguage.mr;
  bool get isEn => lang == AppLanguage.en;
  bool get isHi => lang == AppLanguage.hi;
  bool get isGu => lang == AppLanguage.gu;
  bool get isKn => lang == AppLanguage.kn;
  bool get isTa => lang == AppLanguage.ta;
  bool get isTe => lang == AppLanguage.te;
  bool get isBn => lang == AppLanguage.bn;

  /// Multilingual string resolver
  String tr({
    required String en,
    String? mr,
    String? hi,
    String? gu,
    String? kn,
    String? ta,
    String? te,
    String? bn,
  }) {
    switch (lang) {
      case AppLanguage.mr:
        return mr ?? en;
      case AppLanguage.hi:
        return hi ?? mr ?? en;
      case AppLanguage.gu:
        return gu ?? mr ?? en;
      case AppLanguage.kn:
        return kn ?? en;
      case AppLanguage.ta:
        return ta ?? en;
      case AppLanguage.te:
        return te ?? en;
      case AppLanguage.bn:
        return bn ?? hi ?? en;
      case AppLanguage.en:
        return en;
    }
  }

  /// Multilingual resolver via AppCatalog with explicit fallbacks
  String t(String mr, String en, {String? hi, String? gu, String? kn, String? ta}) {
    switch (lang) {
      case AppLanguage.mr:
        return mr;
      case AppLanguage.en:
        return en;
      case AppLanguage.hi:
        if (hi != null && hi.isNotEmpty) return hi;
        final res = AppCatalog.get(lang, mr: mr, en: en);
        if (res != null && res.isNotEmpty) return res;
        return en;
      case AppLanguage.gu:
        if (gu != null && gu.isNotEmpty) return gu;
        final guVal = AppCatalog.get(lang, mr: mr, en: en);
        if (guVal != null && guVal.isNotEmpty) return guVal;
        return en;
      case AppLanguage.kn:
        if (kn != null && kn.isNotEmpty) return kn;
        return AppCatalog.get(lang, mr: mr, en: en) ?? en;
      case AppLanguage.ta:
        if (ta != null && ta.isNotEmpty) return ta;
        return AppCatalog.get(lang, mr: mr, en: en) ?? en;
      case AppLanguage.te:
        return AppCatalog.get(lang, mr: mr, en: en) ?? en;
      case AppLanguage.bn:
        return AppCatalog.get(lang, mr: mr, en: en) ?? (hi ?? en);
    }
  }

  // Language display labels
  String get currentLangName {
    switch (lang) {
      case AppLanguage.mr:
        return "मराठी";
      case AppLanguage.hi:
        return "हिन्दी";
      case AppLanguage.gu:
        return "ગુજરાતી";
      case AppLanguage.kn:
        return "ಕನ್ನಡ";
      case AppLanguage.ta:
        return "தமிழ்";
      case AppLanguage.te:
        return "తెలుగు";
      case AppLanguage.bn:
        return "বাংলা";
      case AppLanguage.en:
        return "English";
    }
  }

  String get switchLangAction => isMr ? "English" : "मराठी";

  // App Name & Tagline
  String get appTitle => "Tree Bazaar";
  String get appTagline => tr(
        en: "Tree Bazaar — Digital Plant Marketplace",
        mr: "ट्री बाजार — रोपांचे डिजिटल मार्केट",
        hi: "ट्री बाजार — पौधों का डिजिटल मार्केट",
        gu: "ટ્રી બઝાર — છોડનું ડિજિટલ માર્કેટ",
        kn: "ಟ್ರೀ ಬಜಾರ್ — ಸಸ್ಯಗಳ ಡಿಜಿಟಲ್ ಮಾರುಕಟ್ಟೆ",
        ta: "ட்ரீ பஜார் — தாவரங்களின் டிஜிட்டல் சந்தை",
        te: "ట్రీ బజార్ — మొక్కల డిజిటల్ మార్కెట్",
        bn: "ট্রি বাজার — গাছের ডিজিটাল মার্কেট",
      );
  String get appSubTagline => tr(
        en: "Nearby Nurseries • Plant Varieties • Direct Contact",
        mr: "जवळच्या रोपवाटिका • विविध रोपे • थेट संपर्क",
        hi: "नजदीकी नर्सरी • पौधों की किस्में • सीधा संपर्क",
        gu: "નજીકની નર્સરીઓ • વિવિધ છોડ • સીધો સંપર્ક",
        kn: "ಹತ್ತಿರದ ನರ್ಸರಿಗಳು • ಸಸ್ಯ ಪ್ರಭೇದಗಳು • ನೇರ ಸಂಪರ್ಕ",
        ta: "அருகிலுள்ள நர்சரிகள் • தாவர வகைகள் • நேரடி தொடர்பு",
        te: "సమీప నర్సరీలు • మొక్కల రకాలు • ప్రత్యక్ష సంప్రదింపులు",
        bn: "কাছের নার্সারি • বিভিন্ন গাছ • সরাসরি যোগাযোগ",
      );

  // Navigation & Role Selection
  String get selectRoleTitle => tr(
        en: "Who Are You?",
        mr: "तुम्ही कोण?",
        hi: "आप कौन हैं?",
        gu: "તમે કોણ છો?",
        kn: "ನೀವು ಯಾರು?",
        ta: "நீங்கள் யார்?",
        te: "మీరు ఎవరు?",
        bn: "আপনি কে?",
      );
  String get selectRoleSubtitle => tr(
        en: "Choose your role to continue",
        mr: "तुमच्या गरजेनुसार पुढे सुरू करा",
        hi: "आगे बढ़ने के लिए अपनी भूमिका चुनें",
        gu: "આગળ વધવા માટે તમારી ભૂમિકા પસંદ કરો",
        kn: "ಮುಂದುವರಿಯಲು ನಿಮ್ಮ ಪಾತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ",
        ta: "தொடர உங்கள் பங்கைத் தேர்ந்தெடுக்கவும்",
        te: "కొనసాగడానికి మీ పాత్రను ఎంచుకోండి",
        bn: "এগিয়ে যেতে আপনার ভূমিকা বেছে নিন",
      );
  String get roleCustomerTitle => tr(
        en: "Customer",
        mr: "ग्राहक",
        hi: "ग्राहक",
        gu: "ગ્રાહક",
        kn: "ಗ್ರಾಹಕ",
        ta: "வாடிக்கையாளர்",
        te: "కస్టమర్",
        bn: "গ্রাহক",
      );
  String get roleCustomerSubtitle => tr(
        en: "Browse Plants\nFind nearby nurseries",
        mr: "रोपे शोधा व खरेदी करा\nजवळच्या रोपवाटिका पहा",
        hi: "पौधे खोजें और खरीदें\nनजदीकी नर्सरी देखें",
        gu: "છોડ શોધો અને ખરીદો\nનજીકની નર્સરી જુઓ",
        kn: "ಸಸ್ಯಗಳನ್ನು ಬ್ರೌಸ್ ಮಾಡಿ\nಹತ್ತಿರದ ನರ್ಸರಿಗಳನ್ನು ಹುಡುಕಿ",
        ta: "தாவரங்களை உலாவவும்\nஅருகிலுள்ள நர்சரிகளைக் கண்டறியவும்",
        te: "మొక్కలను శోధించండి\nసమీప నర్సరీలను కనుగొనండి",
        bn: "গাছপালা খুঁজুন\nকাছের নার্সারি দেখুন",
      );
  String get customerSubtitle1 => tr(
        en: "Browse & Buy Plants",
        mr: "रोपे शोधा व खरेदी करा",
        hi: "पौधे खोजें और खरीदें",
        gu: "છોડ શોધો અને ખરીદો",
        kn: "ಸಸ್ಯಗಳನ್ನು ಹುಡುಕಿ ಮತ್ತು ಖರೀದಿಸಿ",
        ta: "தாவரங்களை உலாவவும் மற்றும் வாங்கவும்",
        te: "మొక్కలను శోధించండి మరియు కొనండి",
        bn: "গাছপালা খুঁজুন ও কিনুন",
      );
  String get customerSubtitle2 => tr(
        en: "Find nearby verified nurseries",
        mr: "जवळच्या प्रमाणित रोपवाटिका पहा",
        hi: "नजदीकी सत्यापित नर्सरी देखें",
        gu: "નજીકની પ્રમાણિત નર્સરીઓ જુઓ",
        kn: "ಹತ್ತಿರದ ಪ್ರಮಾಣೀಕೃತ ನರ್ಸರಿಗಳನ್ನು ಹುಡುಕಿ",
        ta: "அருகிலுள்ள சரிபார்க்கப்பட்ட நர்சரிகளைக் கண்டறியவும்",
        te: "సమీప ధృవీకరించబడిన నర్సరీలను కనుగొనండి",
        bn: "কাছের যাচাইকৃত নার্সারি দেখুন",
      );
  String get roleCustomerBadge => tr(
        en: "Customer Mode",
        mr: "ग्राहक मोड",
        hi: "ग्राहक मोड",
        gu: "ગ્રાહક મોડ",
        kn: "ಗ್ರಾಹಕ ಮೋಡ್",
        ta: "வாடிக்கையாளர் பயன்முறை",
        te: "కస్టమర్ మోడ్",
        bn: "গ্রাহক মোড",
      );
  String get roleNurseryTitle => tr(
        en: "Producer",
        mr: "उत्पादक",
        hi: "उत्पादक",
        gu: "ઉત્પાદક",
        kn: "ಉತ್ಪಾದಕ",
        ta: "உற்பத்தியாளர்",
        te: "ఉత్పత్తిదారు",
        bn: "উৎপাদক",
      );
  String get roleNurserySubtitle => tr(
        en: "Producer & Nursery Admin\nManage your nursery",
        mr: "उत्पादक व रोपवाटिका व्यवस्थापन\nतुमची नर्सरी चालवा",
        hi: "उत्पादक व नर्सरी प्रबंधन\nअपनी नर्सरी चलाएं",
        gu: "ઉત્પાદક અને નર્સરી મેનેજમેન્ટ\nતમારી નર્સરી ચલાવો",
        kn: "ಉತ್ಪಾದಕ ಮತ್ತು ನರ್ಸರಿ ನಿರ್ವಹಣೆ\nನಿಮ್ಮ ನರ್ಸರಿ ನಡೆಸಿ",
        ta: "உற்பத்தியாளர் மற்றும் நர்சரி நிர்வாகம்\nஉங்கள் நர்சரியை நிர்வகிக்கவும்",
        te: "ఉత్పత్తిదారు మరియు నర్సరీ నిర్వహణ\nమీ నర్సరీని నిర్వహించండి",
        bn: "উৎপাদক ও নার্সারি পরিচালনা\nআপনার নার্সারি পরিচালনা করুন",
      );
  String get nurserySubtitle1 => tr(
        en: "Producer & Nursery Management",
        mr: "उत्पादक व रोपवाटिका व्यवस्थापन",
        hi: "उत्पादक व नर्सरी प्रबंधन",
        gu: "ઉત્પાદક અને નર્સરી મેનેજમેન્ટ",
        kn: "ಉತ್ಪಾದಕ ಮತ್ತು ನರ್ಸರಿ ನಿರ್ವಹಣೆ",
        ta: "உற்பத்தியாளர் மற்றும் நர்சரி மேலாண்மை",
        te: "ఉత్పత్తిదారు మరియు నర్సరీ నిర్వహణ",
        bn: "উৎপাদক ও নার্সারি পরিচালনা",
      );
  String get nurserySubtitle2 => tr(
        en: "Manage plants, varieties & stock",
        mr: "आपली रोपे, व्हरायटी व स्टॉक मॅनेज करा",
        hi: "पौधे, किस्में और स्टॉक प्रबंधित करें",
        gu: "છોડ, જાતો અને સ્ટોકનું સંચાલન કરો",
        kn: "ಸಸ್ಯಗಳು ಮತ್ತು ಸ್ಟಾಕ್ ನಿರ್ವಹಿಸಿ",
        ta: "தாவரங்கள் மற்றும் இருப்பை நிர்வகிக்கவும்",
        te: "మొక్కలు మరియు స్టాక్‌ను నిర్వహించండి",
        bn: "গাছপালা এবং স্টক পরিচালনা করুন",
      );
  String get roleNurseryBadge => tr(
        en: "Nursery Admin",
        mr: "नर्सरी ॲडमिन",
        hi: "नर्सरी एडमिन",
        gu: "નર્સરી એડમિન",
        kn: "ನರ್ಸರಿ ನಿರ್ವಾಹಕ",
        ta: "நர்சரி நிர்வாகி",
        te: "నర్సరీ అడ్మిన్",
        bn: "নার্সারি অ্যাডমিন",
      );
  String get canSwitchRoleAnytime => tr(
        en: "You can switch roles anytime within the app",
        mr: "तुम्ही ॲपमध्ये कधीही रोल बदलू शकता",
        hi: "आप ऐप में कभी भी भूमिका बदल सकते हैं",
        gu: "તમે એપમાં ગમે ત્યારે ભૂમિકા બદલી શકો છો",
        kn: "ನೀವು ಅಪ್ಲಿಕೇಶನ್‌ನಲ್ಲಿ ಯಾವುದೇ ಸಮಯದಲ್ಲಿ ಪಾತ್ರವನ್ನು ಬದಲಾಯಿಸಬಹುದು",
        ta: "பயன்பாட்டிற்குள் எந்த நேரத்திலும் பங்கை மாற்றலாம்",
        te: "మీరు యాప్‌లో ఎప్పుడైనా పాత్రను మార్చుకోవచ్చు",
        bn: "আপনি অ্যাপের মধ্যে যে কোনো সময় ভূমিকা পরিবর্তন করতে পারেন",
      );
  String get skip => tr(
        en: "Skip",
        mr: "पुढे जा",
        hi: "छोड़ें",
        gu: "છોડો",
        kn: "ಬಿಟ್ಟುಬಿಡಿ",
        ta: "தவிர்",
        te: "దాటవేయి",
        bn: "এড়িয়ে যান",
      );

  // Home Screen
  String get currentLocation => tr(
        en: "Current Location",
        mr: "सध्याचे लोकेशन",
        hi: "वर्तमान स्थान",
        gu: "વર્તમાન સ્થાન",
        kn: "ಪ್ರಸ್ತುತ ಸ್ಥಳ",
        ta: "தற்போதைய இருப்பிடம்",
        te: "ప్రస్తుత స్థానం",
        bn: "বর্তমান অবস্থান",
      );
  String get useLiveGps => tr(
        en: "Use Live Mobile Location (GPS)",
        mr: "माझे चालू मोबाईल लोकेशन (Live GPS)",
        hi: "मोबाइल का लाइव लोकेशन (GPS) उपयोग करें",
        gu: "મોબાઇલનું લાઇવ લોકેશન (GPS) વાપરો",
        kn: "ಮೊಬೈಲ್ ಲೈವ್ ಸ್ಥಳ (GPS) ಬಳಸಿ",
        ta: "நேரலை மொபைல் இருப்பிடத்தைப் பயன்படுத்தவும் (GPS)",
        te: "లైవ్ మొబైల్ స్థానాన్ని ఉపయోగించండి (GPS)",
        bn: "লাইভ মোবাইল অবস্থান (GPS) ব্যবহার করুন",
      );
  String get liveGpsBadge => tr(
        en: "Live GPS",
        mr: "थेट GPS",
        hi: "लाइव GPS",
        gu: "લાઇવ GPS",
        kn: "ಲೈವ್ GPS",
        ta: "நேரலை GPS",
        te: "లైవ్ GPS",
        bn: "লাইভ GPS",
      );
  String get detectingLocation => tr(
        en: "Detecting mobile location...",
        mr: "मोबाईल लोकेशन शोधत आहे...",
        hi: "मोबाइल लोकेशन खोज रहा है...",
        gu: "મોબાઇલ લોકેશન શોધી રહ્યું છે...",
        kn: "ಸ್ಥಳವನ್ನು ಪತ್ತೆಹಚ್ಚಲಾಗುತ್ತಿದೆ...",
        ta: "இருப்பிடம் கண்டறியப்படுகிறது...",
        te: "స్థానాన్ని గుర్తిస్తోంది...",
        bn: "অবস্থান সনাক্ত করা হচ্ছে...",
      );
  String get refreshGps => tr(
        en: "Refresh",
        mr: "रिफ्रेश करा",
        hi: "रिफ्रेश करें",
        gu: "રિફ્રેશ કરો",
        kn: "ರಿಫ್ರೆಶ್ ಮಾಡಿ",
        ta: "புதுப்பிக்கவும்",
        te: "రిఫ్రెష్ చేయండి",
        bn: "রিফ্রেশ করুন",
      );
  String get selectCityManually => tr(
        en: "Or select city manually:",
        mr: "किंवा इतर शहर निवडा:",
        hi: "या दूसरा शहर चुनें:",
        gu: "અથવા બીજું શહેર પસંદ કરો:",
        kn: "ಅಥವಾ ಬೇರೆ ನಗರವನ್ನು ಆಯ್ಕೆಮಾಡಿ:",
        ta: "அல்லது நகரத்தைத் தேர்ந்தெடுக்கவும்:",
        te: "లేదా నగరాన్ని ఎంచుకోండి:",
        bn: "অথবা অন্য শহর নির্বাচন করুন:",
      );
  String get nurseryPanelBtn => tr(
        en: "Nursery Panel",
        mr: "नर्सरी पॅनल",
        hi: "नर्सरी पैनल",
        gu: "નર્સરી પેનલ",
        kn: "ನರ್ಸರಿ ಫಲಕ",
        ta: "நர்சரி குழு",
        te: "నర్సరీ ప్యానెల్",
        bn: "নার্সারি প্যানেল",
      );
  String get customerModeBtn => tr(
        en: "Customer Mode",
        mr: "ग्राहक मोड",
        hi: "ग्राहक मोड",
        gu: "ગ્રાહક મોડ",
        kn: "ಗ್ರಾಹಕ ಮೋಡ್",
        ta: "வாடிக்கையாளர் பயன்முறை",
        te: "కస్టమర్ మోడ్",
        bn: "গ্রাহক মোড",
      );
  String get searchHint => tr(
        en: "Search Marigold, Rose, Mango, Fruit trees...",
        mr: "झेंडू, गुलाब, केशर आंबा, फळझाडे शोधा...",
        hi: "गेंदा, गुलाब, केसर आम, फलदार पौधे खोजें...",
        gu: "ગલગોટો, ગુલાબ, કેરી, ફળના છોડ શોધો...",
        kn: "ಚೆಂಡು ಹೂವು, ಗುಲಾಬಿ, ಮಾವು, ಹಣ್ಣಿನ ಗಿಡಗಳನ್ನು ಹುಡುಕಿ...",
        ta: "சாமந்தி, ரோஜா, மாம்பழம், பழ மரங்களைத் தேடுங்கள்...",
        te: "బంతిపువ్వు, గులాబీ, మామిడి, పండ్ల మొక్కలను శోధించండి...",
        bn: "গাঁদা, গোলাপ, আম, ফলের গাছ অনুসন্ধান করুন...",
      );
  String get selectLocationTitle => tr(
        en: "Select Your Location",
        mr: "आपले लोकेशन निवडा",
        hi: "अपना स्थान चुनें",
        gu: "તમારું સ્થાન પસંદ કરો",
        kn: "ನಿಮ್ಮ ಸ್ಥಳವನ್ನು ಆಯ್ಕೆಮಾಡಿ",
        ta: "உங்கள் இருப்பிடத்தைத் தேர்ந்தெடுக்கவும்",
        te: "మీ స్థానాన్ని ఎంచుకోండి",
        bn: "আপনার অবস্থান নির্বাচন করুন",
      );
  String get selectLocationSubtitle => tr(
        en: "Nurseries closest to you will appear first:",
        mr: "तुमच्या लोकेशननुसार सर्वात जवळच्या नर्सरी आधी दिसतील:",
        hi: "आपके स्थान के सबसे करीबी नर्सरी पहले दिखेंगी:",
        gu: "તમારા સ્થાનની સૌથી નજીકની નર્સરી પહેલા દેખાશે:",
        kn: "ನಿಮ್ಮ ಹತ್ತಿರದ ನರ್ಸರಿಗಳು ಮೊದಲು ಕಾಣಿಸಿಕೊಳ್ಳುತ್ತವೆ:",
        ta: "உங்களுக்கு மிக அருகில் உள்ள நர்சரிகள் முதலில் தோன்றும்:",
        te: "మీకు అత్యంత సమీపంలో ఉన్న నర్సరీలు మొదట కనిపిస్తాయి:",
        bn: "আপনার সবচেয়ে কাছের নার্সারিগুলো প্রথমে আসবে:",
      );
  String get selectCategory => tr(
        en: "Select Category",
        mr: "कॅटेगिरी निवडा",
        hi: "श्रेणी चुनें",
        gu: "કેટેગરી પસંદ કરો",
        kn: "ವರ್ಗವನ್ನು ಆಯ್ಕೆಮಾಡಿ",
        ta: "வகையைத் தேர்ந்தெடுக்கவும்",
        te: "వర్గాన్ని ఎంచుకోండి",
        bn: "বিভাগ নির্বাচন করুন",
      );
  String get nearbyNurseries => tr(
        en: "Nearby Nurseries",
        mr: "जवळच्या रोपवाटिका",
        hi: "नजदीकी नर्सरी",
        gu: "નજીકની નર્સરીઓ",
        kn: "ಹತ್ತಿರದ ನರ್ಸರಿಗಳು",
        ta: "அருகிலுள்ள நர்சரிகள்",
        te: "సమీప నర్సరీలు",
        bn: "কাছের নার্সারি",
      );
  String get availablePlants => tr(
        en: "Available Plants",
        mr: "उपलब्ध रोपे",
        hi: "उपलब्ध पौधे",
        gu: "ઉપલબ્ધ છોડ",
        kn: "ಲಭ್ಯವಿರುವ ಸಸ್ಯಗಳು",
        ta: "கிடைக்கும் தாவரங்கள்",
        te: "అందుబాటులో ఉన్న మొక్కలు",
        bn: "উপলব্ধ গাছপালা",
      );
  String get noPlantsInCategory => tr(
        en: "No plants available in this category.",
        mr: "या कॅटेगिरीत रोपे उपलब्ध नाहीत.",
        hi: "इस श्रेणी में पौधे उपलब्ध नहीं हैं।",
        gu: "આ કેટેગરીમાં છોડ ઉપલબ્ધ નથી.",
        kn: "ಈ ವರ್ಗದಲ್ಲಿ ಯಾವುದೇ ಸಸ್ಯಗಳು ಲಭ್ಯವಿಲ್ಲ.",
        ta: "இந்த பிரிவில் தாவரங்கள் எதுவும் இல்லை.",
        te: "ఈ వర్గంలో మొక్కలు అందుబాటులో లేవు.",
        bn: "এই বিভাগে কোনো গাছ উপলব্ধ নেই।",
      );
  String get viewDirections => tr(
        en: "Directions",
        mr: "मार्ग पहा",
        hi: "दिशा-निर्देश",
        gu: "દિશા જુઓ",
        kn: "ಮಾರ್ಗ ವೀಕ್ಷಿಸಿ",
        ta: "திசைகள்",
        te: "దిశలు",
        bn: "দিকনির্দেশ",
      );
  String get verified => tr(
        en: "Verified",
        mr: "प्रमाणित",
        hi: "सत्यापित",
        gu: "પ્રમાણિત",
        kn: "ದೃಢೀಕೃತ",
        ta: "சரிபார்க்கப்பட்டது",
        te: "ధృవీకరించబడింది",
        bn: "যাচাইকৃত",
      );
  String get inStock => tr(
        en: "In Stock",
        mr: "उपलब्ध",
        hi: "उपलब्ध",
        gu: "સ્ટોકમાં છે",
        kn: "ಲಭ್ಯವಿದೆ",
        ta: "இருப்பில் உள்ளது",
        te: "స్టాక్‌లో ఉంది",
        bn: "স্টকে আছে",
      );
  String get outOfStock => tr(
        en: "Out of Stock",
        mr: "संपले",
        hi: "समाप्त",
        gu: "સ્ટોક બહાર",
        kn: "ಖಾಲಿಯಾಗಿದೆ",
        ta: "இருப்பு இல்லை",
        te: "అందుబాటులో లేదు",
        bn: "স্টক নেই",
      );
  String get inStockBadge => inStock;
  String get callNursery => tr(
        en: "Call",
        mr: "कॉल करा",
        hi: "कॉल करें",
        gu: "કોલ કરો",
        kn: "ಕರೆ ಮಾಡಿ",
        ta: "அழைக்கவும்",
        te: "కాల్ చేయండి",
        bn: "কল করুন",
      );
  String get whatsApp => "WhatsApp";
  String get perPlant => tr(
        en: "/ plant",
        mr: "/ रोप",
        hi: "/ पौधा",
        gu: "/ છોડ",
        kn: "/ ಸಸ್ಯ",
        ta: "/ செடி",
        te: "/ మొక్క",
        bn: "/ গাছ",
      );
  String get varieties => tr(
        en: "Varieties",
        mr: "प्रकार",
        hi: "प्रकार",
        gu: "પ્રકારો",
        kn: "ವಿಧಗಳು",
        ta: "வகைகள்",
        te: "రకాలు",
        bn: "প্রজাতি",
      );
  String get availableCount => tr(
        en: "Available",
        mr: "उपलब्ध",
        hi: "उपलब्ध",
        gu: "ઉપલબ્ધ",
        kn: "ಲಭ್ಯವಿದೆ",
        ta: "கிடைக்கும்",
        te: "అందుబాటులో ఉంది",
        bn: "উপলব্ধ",
      );

  // Festive Banner
  String get bannerBadge => tr(
        en: "Special Offer • All Plant Varieties",
        mr: "विशेष ऑफर • सर्व प्रकारची रोपे",
        hi: "विशेष ऑफर • सभी प्रकार के पौधे",
        gu: "ખાસ ઓફર • તમામ પ્રકારના છોડ",
        kn: "ವಿಶೇಷ ಆಫರ್ • ಎಲ್ಲಾ ಸಸ್ಯ ಪ್ರಭೇದಗಳು",
        ta: "சிறப்பு சலுகை • அனைத்து தாவர வகைகள்",
        te: "ప్రత్యేక ఆఫర్ • అన్ని మొక్కల రకాలు",
        bn: "বিশেষ অফার • সব ধরণের গাছপালা",
      );
  String get bannerTitle => tr(
        en: "Fruit Trees, Ornamental Plants & Blooming Flowers!",
        mr: "सर्व प्रकारची कलमी झाडे व फुलझाडे उपलब्ध!",
        hi: "सभी प्रकार के फलदार पौधे व फूल उपलब्ध!",
        gu: "તમામ પ્રકારના ફળો અને ફૂલના છોડ ઉપલબ્ધ!",
        kn: "ಎಲ್ಲಾ ರೀತಿಯ ಹಣ್ಣಿನ ಗಿಡಗಳು ಮತ್ತು ಹೂವಿನ ಸಸ್ಯಗಳು ಲಭ್ಯ!",
        ta: "அனைத்து வகையான பழ மரங்கள் மற்றும் மலர்கள்!",
        te: "అన్ని రకాల పండ్ల మొక్కలు మరియు పూలు అందుబాటులో ఉన్నాయి!",
        bn: "সব ধরণের ফল ও ফুলের গাছ উপলব্ধ!",
      );
  String get bannerSubtitle => tr(
        en: "Mango, Guava, Areca Palm, Coconut, Roses & Marigold — direct from local nurseries",
        mr: "केशर आंबा, पेरू, अरेका पाम, नारळ, झेंडू व गुलाब — थेट जवळच्या नर्सरीतून",
        hi: "केसर आम, अमरूद, अरेका पाम, नारियल, गेंदा और गुलाब — सीधे नजदीकी नर्सरी से",
        gu: "કેસર કેરી, જામફળ, પામ, નાળિયેર, ગુલાબ — નજીકની નર્સરીમાંથી",
        kn: "ಮಾವು, ಪೇರಲ, ಅರೆಕಾ ಪಾಮ್, ತೆಂಗು, ಗುಲಾಬಿ — ಸ್ಥಳೀಯ ನರ್ಸರಿಗಳಿಂದ",
        ta: "மாம்பழம், கொய்யா, பாம், தென்னை, ரோஜா — உள்ளூர் நர்சரிகளில் இருந்து",
        te: "మామిడి, జామ, పామ్, కొబ్బరి, గులాబీ — స్థానిక నర్సరీల నుండి",
        bn: "আম, পেয়ারা, নারকেল, গোলাপ — স্থানীয় নার্সারি থেকে",
      );
  String get bannerAction => tr(
        en: "View All Plants & Flowers ➔",
        mr: "सर्व रोपे पहा ➔",
        hi: "सभी पौधे देखें ➔",
        gu: "બધા છોડ જુઓ ➔",
        kn: "ಎಲ್ಲಾ ಸಸ್ಯಗಳನ್ನು ವೀಕ್ಷಿಸಿ ➔",
        ta: "அனைத்து தாவரங்களையும் காண்க ➔",
        te: "అన్ని మొక్కలను చూడండి ➔",
        bn: "সব গাছ দেখুন ➔",
      );

  // Search Results Screen
  String searchResultsFor(String query) => tr(
        en: "Results for '$query'",
        mr: "'$query' चे रिझल्ट्स",
        hi: "'$query' के परिणाम",
        gu: "'$query' ના પરિણામો",
        kn: "'$query' ಫಲಿತಾಂಶಗಳು",
        ta: "'$query' முடிவுகள்",
        te: "'$query' ఫలితాలు",
        bn: "'$query' এর ফলাফল",
      );
  String nearestFirstTag(String location) => tr(
        en: "Nearest options first ($location)",
        mr: "जवळचे पर्याय आधी ($location)",
        hi: "नजदीकी विकल्प पहले ($location)",
        gu: "નજીકના વિકલ્પો પહેલાં ($location)",
        kn: "ಹತ್ತಿರದ ಆಯ್ಕೆಗಳು ಮೊದಲು ($location)",
        ta: "அருகிலுள்ள விருப்பங்கள் முதலில் ($location)",
        te: "సమీప ఎంపికలు మొదట ($location)",
        bn: "কাছের বিকল্পগুলো প্রথমে ($location)",
      );
  String optionsFound(int count) => tr(
        en: "$count options found",
        mr: "$count पर्याय सापडले",
        hi: "$count विकल्प मिले",
        gu: "$count વિકલ્પો મળ્યા",
        kn: "$count ಆಯ್ಕೆಗಳು ದೊರೆತಿವೆ",
        ta: "$count விருப்பங்கள் கிடைத்தன",
        te: "$count ఎంపికలు దొరికాయి",
        bn: "$count টি বিকল্প পাওয়া গেছে",
      );
  String get noPlantsFound => tr(
        en: "No plants found",
        mr: "कोणतीही रोपे सापडली नाहीत",
        hi: "कोई पौधा नहीं मिला",
        gu: "કોઈ છોડ મળ્યા નથી",
        kn: "ಯಾವುದೇ ಸಸ್ಯಗಳು ಕಂಡುಬಂದಿಲ್ಲ",
        ta: "தாவரங்கள் எதுவும் கிடைக்கவில்லை",
        te: "మొక్కలు కనుగొనబడలేదు",
        bn: "কোনো গাছ পাওয়া যায়নি",
      );
  String get noPlantsFoundHint => tr(
        en: "Please check your spelling or try another keyword (e.g. Marigold, Rose, Mango).",
        mr: "कृपया स्पेलिंग तपासा किंवा वेगळे नाव वापरून शोधा (उदा. झेंडू, गुलाब, आंबा).",
        hi: "कृपया स्पेलिंग जांचें या दूसरा नाम खोजें (उदा. गेंदा, गुलाब, आम)।",
        gu: "કૃપા કરીને જોડણી તપાસો અથવા બીજો શબ્દ શોધો (દા.ત. ગુલાબ, કેરી).",
        kn: "ದಯವಿಟ್ಟು ಕಾಗುಣಿತ ಪರಿಶೀಲಿಸಿ ಅಥವಾ ಬೇರೆ ಹೆಸರನ್ನು ಪ್ರಯತ್ನಿಸಿ.",
        ta: "எழுத்துப் பிழையைச் சரிபார்க்கவும் அல்லது மற்றொரு வார்த்தையை முயற்சிக்கவும்.",
        te: "దయచేసి స్పెల్లింగ్ తనిఖీ చేయండి లేదా మరొక పదాన్ని ప్రయత్నించండి.",
        bn: "বানান পরীক্ষা করুন বা অন্য কোনো নাম চেষ্টা করুন।",
      );
  String get availableVarietiesAndPrices => tr(
        en: "Available Varieties & Prices:",
        mr: "उपलब्ध प्रकार व किमती:",
        hi: "उपलब्ध किस्में और कीमतें:",
        gu: "ઉપલબ્ધ જાતો અને કિંમતો:",
        kn: "ಲಭ್ಯವಿರುವ ಪ್ರಭೇದಗಳು ಮತ್ತು ಬೆಲೆಗಳು:",
        ta: "கிடைக்கும் வகைகள் மற்றும் விலைகள்:",
        te: "అందుబాటులో ఉన్న రకాలు మరియు ధరలు:",
        bn: "উপলব্ধ প্রজাতি এবং মূল্য:",
      );
  String get fullDetails => tr(
        en: "View Details",
        mr: "संपूर्ण माहिती पहा",
        hi: "पूरी जानकारी देखें",
        gu: "સંપૂર્ણ વિગતો જુઓ",
        kn: "ಸಂಪೂರ್ಣ ವಿವರಗಳನ್ನು ವೀಕ್ಷಿಸಿ",
        ta: "முழு விவரங்களையும் காண்க",
        te: "పూర్తి వివరాలను చూడండి",
        bn: "সম্পূর্ণ বিবরণ দেখুন",
      );

  // Plant Detail Screen
  String get selectVariety => tr(
        en: "Select Available Variety:",
        mr: "उपलब्ध प्रकार निवडा:",
        hi: "उपलब्ध किस्म चुनें:",
        gu: "ઉપલબ્ધ જાત પસંદ કરો:",
        kn: "ಲಭ್ಯವಿರುವ ವಿಧವನ್ನು ಆಯ್ಕೆಮಾಡಿ:",
        ta: "கிடைக்கும் வகையைத் தேர்ந்தெடுக்கவும்:",
        te: "అందుబాటులో ఉన్న రకాన్ని ఎంచుకోండి:",
        bn: "উপলব্ধ প্রজাতি নির্বাচন করুন:",
      );
  String get plantDetails => tr(
        en: "Plant Details & Features:",
        mr: "रोपाची माहिती व वैशिष्ट्ये:",
        hi: "पौधे की जानकारी और विशेषताएं:",
        gu: "છોડની માહિતી અને વિશેષતાઓ:",
        kn: "ಸಸ್ಯದ ಮಾಹಿತಿ ಮತ್ತು ವೈಶಿಷ್ಟ್ಯಗಳು:",
        ta: "தாவர தகவல் மற்றும் அம்சங்கள்:",
        te: "మొక్క సమాచారం మరియు లక్షణాలు:",
        bn: "গাছের তথ্য এবং বৈশিষ্ট্য:",
      );
  String get nurseryProviderDetails => tr(
        en: "Nursery Provider Details:",
        mr: "रोपवाटिका तपशील:",
        hi: "नर्सरी विवरण:",
        gu: "નર્સરી વિગતો:",
        kn: "ನರ್ಸರಿ ವಿವರಗಳು:",
        ta: "நர்சரி விவரங்கள்:",
        te: "నర్సరీ వివరాలు:",
        bn: "নার্সারি বিবরণ:",
      );
  String get nurseryProfileBtn => tr(
        en: "Nursery Profile",
        mr: "नर्सरी प्रोफाइल",
        hi: "नर्सरी प्रोफाइल",
        gu: "નર્સરી પ્રોફાઇલ",
        kn: "ನರ್ಸರಿ ಪ್ರೊಫೈಲ್",
        ta: "நர்சரி சுயவிவரம்",
        te: "నర్సరీ ప్రొఫైల్",
        bn: "নার্সারি প্রোফাইল",
      );
  String get askOnWhatsApp => "WhatsApp";
  String get inStockLong => inStock;
  String get outOfStockLong => outOfStock;
  String get ownerLabel => tr(
        en: "Owner",
        mr: "संचालक",
        hi: "मालिक",
        gu: "માલિક",
        kn: "ಮಾಲೀಕರು",
        ta: "உரிமையாளர்",
        te: "యజమాని",
        bn: "মালিক",
      );
  String get perPlantUnit => perPlant;

  // Planta Care & My Garden
  String get exploreTab => tr(
        en: "Explore",
        mr: "खरेदी",
        hi: "खरीदें",
        gu: "શોધો",
        kn: "ಅನ್ವೇಷಿಸಿ",
        ta: "ஆராயுங்கள்",
        te: "అన్వేషించండి",
        bn: "অন্বেষণ",
      );
  String get myGardenTab => tr(
        en: "My Plants",
        mr: "माझी बाग",
        hi: "मेरा बगीचा",
        gu: "મારો બગીચો",
        kn: "ನನ್ನ ತೋಟ",
        ta: "என் தோட்டம்",
        te: "నా తోట",
        bn: "আমার বাগান",
      );
  String get careGuidesTab => tr(
        en: "Plant Care",
        mr: "केअर गाईड",
        hi: "देखभाल गाइड",
        gu: "સંભાળ માર્ગદર્શિકા",
        kn: "ಆರೈಕೆ ಮಾರ್ಗದರ್ಶಿ",
        ta: "பராமரிப்பு வழிகாட்டி",
        te: "సంరక్షణ గైడ్",
        bn: "যত্ন নির্দেশিকা",
      );
  String get profileTab => tr(
        en: "Profile",
        mr: "खाते",
        hi: "खाता",
        gu: "પ્રોફાઇલ",
        kn: "ಪ್ರೊಫೈಲ್",
        ta: "சுயவிவரம்",
        te: "ప్రొఫైల్",
        bn: "প্রোফাইল",
      );

  String get addToMyGarden => tr(
        en: "Add to My Plants",
        mr: "माझ्या बागेत जोडा",
        hi: "मेरे बगीचे में जोड़ें",
        gu: "મારા બગીચામાં ઉમેરો",
        kn: "ನನ್ನ ತೋಟಕ್ಕೆ ಸೇರಿಸಿ",
        ta: "என் தோட்டத்தில் சேர்க்கவும்",
        te: "నా తోటకు జోడించండి",
        bn: "আমার বাগানে যোগ করুন",
      );
  String get inMyGarden => tr(
        en: "In My Plants ✓",
        mr: "बागेत जोडले आहे ✓",
        hi: "बगीचे में जोड़ा गया ✓",
        gu: "બગીચામાં ઉમેરાયેલ છે ✓",
        kn: "ತೋಟಕ್ಕೆ ಸೇರಿಸಲಾಗಿದೆ ✓",
        ta: "தோட்டத்தில் சேர்க்கப்பட்டது ✓",
        te: "తోటకు జోడించబడింది ✓",
        bn: "বাগানে যুক্ত হয়েছে ✓",
      );
  String get addedToGardenSuccess => tr(
        en: "Added to your plants!",
        mr: "हे रोप तुमच्या बागेत जोडले गेले!",
        hi: "यह पौधा आपके बगीचे में जोड़ दिया गया!",
        gu: "આ છોડ તમારા બગીચામાં ઉમેરાઈ ગયો!",
        kn: "ಈ ಸಸ್ಯವನ್ನು ನಿಮ್ಮ ತೋಟಕ್ಕೆ ಸೇರಿಸಲಾಗಿದೆ!",
        ta: "உங்கள் தோட்டத்தில் சேர்க்கப்பட்டது!",
        te: "ఈ మొక్క మీ తోటకు జోడించబడింది!",
        bn: "গাছটি আপনার বাগানে যোগ করা হয়েছে!",
      );
  String get quickSpecs => tr(
        en: "Plant Care Specs",
        mr: "रोपाची निगा व वैशिष्ट्ये",
        hi: "पौधे की देखभाल व विशेषताएँ",
        gu: "છોડની સંભાળ અને વિશેષતાઓ",
        kn: "ಸಸ್ಯ ಆರೈಕೆ ವಿವರಗಳು",
        ta: "தாவர பராமரிப்பு விவரங்கள்",
        te: "మొక్క సంరక్షణ వివరాలు",
        bn: "গাছের যত্ন ও বৈশিষ্ট্য",
      );
  String get sunlight => tr(
        en: "Sunlight",
        mr: "सूर्यप्रकाश",
        hi: "धूप (सूर्यप्रकाश)",
        gu: "સૂર્યપ્રકાશ",
        kn: "ಸೂರ್ಯನ ಬೆಳಕು",
        ta: "சூரிய ஒளி",
        te: "సూర్యరశ్మి",
        bn: "সূর্যালোক",
      );
  String get watering => tr(
        en: "Watering",
        mr: "पाणी",
        hi: "पानी",
        gu: "પાણી",
        kn: "ನೀರು",
        ta: "நீர்",
        te: "నీరు",
        bn: "পানি",
      );
  String get humidity => tr(
        en: "Climate",
        mr: "हवामान",
        hi: "जलवायु",
        gu: "આબોહવા",
        kn: "ಹವಾಮಾನ",
        ta: "காலநிலை",
        te: "వాతావరణం",
        bn: "আবহাওয়া",
      );
  String get size => tr(
        en: "Size",
        mr: "आकार",
        hi: "आकार",
        gu: "કદ",
        kn: "ಗಾತ್ರ",
        ta: "அளவு",
        te: "పరిమాణం",
        bn: "আকার",
      );
  String get howToCare => tr(
        en: "How to Water & Care?",
        mr: "पाणी व काळजी कशी घ्यावी?",
        hi: "पानी और देखभाल कैसे करें?",
        gu: "પાણી અને સંભાળ કેવી રીતે લેવી?",
        kn: "ನೀರು ಮತ್ತು ಆರೈಕೆ ಹೇಗೆ ಮಾಡುವುದು?",
        ta: "தண்ணீர் மற்றும் பராமரிப்பு எப்படி?",
        te: "నీరు మరియు సంరక్షణ ఎలా తీసుకోవాలి?",
        bn: "পানি ও যত্ন কীভাবে নেবেন?",
      );
  String get waterAllPlants => tr(
        en: "Water All",
        mr: "सर्वांना पाणी द्या",
        hi: "सभी को पानी दें",
        gu: "બધાને પાણી આપો",
        kn: "ಎಲ್ಲಕ್ಕೂ ನೀರು ಹಾಕಿ",
        ta: "அனைத்திற்கும் தண்ணீர் ஊற்றவும்",
        te: "అన్నింటికీ నీరు పెట్టండి",
        bn: "সবগুলোতে পানি দিন",
      );
  String get waterNow => tr(
        en: "Water Now",
        mr: "पाणी द्या",
        hi: "पानी दें",
        gu: "પાણી આપો",
        kn: "ನೀರು ಹಾಕಿ",
        ta: "தண்ணீர் ஊற்றவும்",
        te: "నీరు పెట్టండి",
        bn: "পানি দিন",
      );
  String get fertilize => tr(
        en: "Fertilize",
        mr: "खत द्या",
        hi: "खाद दें",
        gu: "ખાતર આપો",
        kn: "ಗೊಬ್ಬರ ಹಾಕಿ",
        ta: "உரமிடுங்கள்",
        te: "ఎరువు వేయండి",
        bn: "সার দিন",
      );
  String get addNoteAndPhoto => tr(
        en: "Add Note & Photo",
        mr: "नोंद व फोटो जोडा",
        hi: "नोट और फोटो जोड़ें",
        gu: "નોંધ અને ફોટો ઉમેરો",
        kn: "ಟಿಪ್ಪಣಿ ಮತ್ತು ಫೋಟೋ ಸೇರಿಸಿ",
        ta: "குறிப்பு மற்றும் புகைப்படத்தைச் சேர்க்கவும்",
        te: "గమనిక మరియు ఫోటోను జోడించండి",
        bn: "নোট ও ছবি যোগ করুন",
      );
  String get careSchedule => tr(
        en: "Care Schedule",
        mr: "काळजी वेळापत्रक",
        hi: "देखभाल अनुसूची",
        gu: "સંભાળનું સમયપત્રક",
        kn: "ಆರೈಕೆ ವೇಳಾಪಟ್ಟಿ",
        ta: "பராமரிப்பு அட்டவணை",
        te: "సంరక్షణ షెడ్యూల్",
        bn: "যত্নের সময়সূচী",
      );
  String get healthyStatus => tr(
        en: "Thriving",
        mr: "तजेलदार",
        hi: "स्वस्थ",
        gu: "તંદુરસ્ત",
        kn: "ಆರೋಗ್ಯಕರ",
        ta: "செழிப்பானது",
        te: "ఆరోగ్యకరమైనది",
        bn: "সতেজ",
      );
  String get thirstyStatus => tr(
        en: "Needs Water!",
        mr: "पाणी हवे आहे!",
        hi: "पानी की आवश्यकता!",
        gu: "પાણીની જરૂર છે!",
        kn: "ನೀರು ಬೇಕಾಗಿದೆ!",
        ta: "தண்ணீர் தேவை!",
        te: "నీరు కావాలి!",
        bn: "পানি প্রয়োজন!",
      );
  String get myPlantsTitle => tr(
        en: "My Plants",
        mr: "माझी रोपे व बाग",
        hi: "मेरे पौधे और बगीचा",
        gu: "મારા છોડ અને બગીચો",
        kn: "ನನ್ನ ಸಸ್ಯಗಳು ಮತ್ತು ತೋಟ",
        ta: "என் தாவரங்கள் மற்றும் தோட்டம்",
        te: "నా మొక్కలు మరియు తోట",
        bn: "আমার গাছপালা ও বাগান",
      );
  String get myPlantsSubtitle => tr(
        en: "Manage your plants, watering & care schedules",
        mr: "तुमच्या झाडांची काळजी व पाणी देण्याचे वेळापत्रक",
        hi: "पौधों की देखभाल और पानी देने का शेड्यूल",
        gu: "તમારા છોડની સંભાળ અને પાણી આપવાનું સમયપત્રક",
        kn: "ನಿಮ್ಮ ಸಸ್ಯಗಳ ಆರೈಕೆ ಮತ್ತು ನೀರಿನ ವೇಳಾಪಟ್ಟಿ",
        ta: "தாவர பராமரிப்பு மற்றும் நீர்ப்பாசன அட்டவணை",
        te: "మొక్కల సంరక్షణ మరియు నీటి షెడ్యూల్",
        bn: "গাছপালার যত্ন এবং পানি দেওয়ার সময়সূচী",
      );
  String get popularPlantsTitle => popularPlants;
  String get seeAll => viewAll;
  String get livingRoomTag => tr(
        en: "Indoor",
        mr: "घरामध्ये",
        hi: "घर के अंदर",
        gu: "ઘરની અંદર",
        kn: "ಒಳಾಂಗಣ",
        ta: "உட்புறம்",
        te: "ఇండోర్",
        bn: "ঘরের ভিতরে",
      );
  String get outdoorTag => tr(
        en: "Outdoor",
        mr: "बाहेर / परसात",
        hi: "बाहर / बगीचे में",
        gu: "બહાર / બગીચામાં",
        kn: "ಹೊರಾಂಗಣ",
        ta: "வெளிப்புறம்",
        te: "బయట / తోటలో",
        bn: "বাইরে / বাগানে",
      );
  String get allPlantsFilter => tr(
        en: "All",
        mr: "सर्व",
        hi: "सभी",
        gu: "બધા",
        kn: "ಎಲ್ಲಾ",
        ta: "அனைத்தும்",
        te: "అన్నీ",
        bn: "সব",
      );

  // Nursery Profile Screen
  String get allPlantsTitle => availablePlants;
  String plantCountText(int count) => tr(
        en: "$count plants",
        mr: "$count रोपे",
        hi: "$count पौधे",
        gu: "$count છોડ",
        kn: "$count ಸಸ್ಯಗಳು",
        ta: "$count தாவரங்கள்",
        te: "$count మొక్కలు",
        bn: "$count টি গাছ",
      );
  String get noPlantsListed => tr(
        en: "No plants listed in this nursery yet.",
        mr: "सध्या या रोपवाटिकेत रोपे लिस्ट केलेली नाहीत.",
        hi: "इस नर्सरी में अभी कोई पौधा सूचीबद्ध नहीं है।",
        gu: "આ નર્સરીમાં હજુ સુધી કોઈ છોડ સૂચિબદ્ધ નથી.",
        kn: "ಈ ನರ್ಸರಿಯಲ್ಲಿ ಇನ್ನೂ ಯಾವುದೇ ಸಸ್ಯಗಳು ಪಟ್ಟಿ ಮಾಡಲಾಗಿಲ್ಲ.",
        ta: "இந்த நர்சரியில் இன்னும் தாவரங்கள் பட்டியலிடப்படவில்லை.",
        te: "ఈ నర్సరీలో ఇంకా మొక్కలు జాబితా చేయబడలేదు.",
        bn: "এই নার্সারিতে এখনও কোনো গাছ তালিকাভুক্ত করা হয়নি।",
      );

  // Nursery Registration & Details
  String get nurseryRegistrationTitle => tr(
        en: "New Nursery Registration",
        mr: "नवीन रोपवाटिका नोंदणी",
        hi: "नई नर्सरी पंजीकरण",
        gu: "નવી નર્સરી નોંધણી",
        kn: "ಹೊಸ ನರ್ಸರಿ ನೋಂದಣಿ",
        ta: "புதிய நர்சரி பதிவு",
        te: "కొత్త నర్సరీ నమోదు",
        bn: "নতুন নার্সারি নিবন্ধন",
      );
  String get registrationNotice => tr(
        en: "After submission, registration will be reviewed by Super Admin. Your nursery will go live upon approval.",
        mr: "नोंदणी पूर्ण झाल्यानंतर Super Admin कडून पडताळणी केली जाईल. मंजुरी मिळाल्यानंतर तुमची नर्सरी ग्राहकांना दिसेल.",
        hi: "पंजीकरण के बाद सुपर एडमिन द्वारा सत्यापन किया जाएगा। अनुमोदन के बाद आपकी नर्सरी लाइव होगी।",
        gu: "નોંધણી પછી સુપર એડમિન દ્વારા ચકાસણી કરવામાં આવશે. મંજૂરી પછી તમારી નર્સરી લાઈવ થશે.",
        kn: "ನೋಂದಣಿಯ ನಂತರ ಸೂಪರ್ ಅಡ್ಮಿನ್ ಪರಿಶೀಲಿಸುತ್ತಾರೆ. ಅನುಮೋದನೆಯ ನಂತರ ನಿಮ್ಮ ನರ್ಸರಿ ಲೈವ್ ಆಗುತ್ತದೆ.",
        ta: "பதிவுக்குப் பிறகு சூப்பர் அட்மின் சரிபார்ப்பார். ஒப்புதலுக்குப் பிறகு நேரலை செய்யப்படும்.",
        te: "నమోదు తర్వాత సూపర్ అడ్మిన్ సమీక్షిస్తారు. ఆమోదం పొందిన తర్వాత లైవ్ అవుతుంది.",
        bn: "নিবন্ধনের পরে সুপার অ্যাডমিন যাচাই করবেন। অনুমোদনের পরে লাইভ হবে।",
      );
  String get nurseryAndOwnerDetails => tr(
        en: "Nursery & Owner Details",
        mr: "नर्सरी व मालकाचा तपशील",
        hi: "नर्सरी और मालिक का विवरण",
        gu: "નર્સરી અને માલિકની વિગતો",
        kn: "ನರ್ಸರಿ ಮತ್ತು ಮಾಲೀಕರ ವಿವರಗಳು",
        ta: "நர்சரி மற்றும் உரிமையாளர் விவரங்கள்",
        te: "నర్సరీ మరియు యజమాని వివరాలు",
        bn: "নার্সারি এবং মালিকের বিবরণ",
      );
  String get nurseryNameLabel => tr(
        en: "Nursery / Business Name *",
        mr: "रोपवाटिकेचे / नर्सरीचे नाव *",
        hi: "नर्सरी का नाम *",
        gu: "નર્સરીનું નામ *",
        kn: "ನರ್ಸರಿಯ ಹೆಸರು *",
        ta: "நர்சரி பெயர் *",
        te: "నర్సరీ పేరు *",
        bn: "নার্সারির নাম *",
      );
  String get nurseryNameHint => tr(
        en: "e.g. Green Hi-Tech Nursery",
        mr: "उदा. भूषण हायटेक रोपवाटिका",
        hi: "उदा. ग्रीन हाई-टेक नर्सरी",
        gu: "દા.ત. ગ્રીન હાઇ-ટેક નર્સરી",
        kn: "ಉದಾ. ಹೈಟೆಕ್ ನರ್ಸರಿ",
        ta: "எ.கா. கிரீன் ஹை-டெக் நர்சரி",
        te: "ఉదా. గ్రీన్ హైటెక్ నర్సరీ",
        bn: "যেমন গ্রীন হাই-টেক নার্সারি",
      );
  String get ownerNameLabel => tr(
        en: "Owner's Full Name *",
        mr: "मालकाचे पूर्ण नाव *",
        hi: "मालिक का पूरा नाम *",
        gu: "માલિકનું પૂરું નામ *",
        kn: "ಮಾಲೀಕರ ಪೂರ್ಣ ಹೆಸರು *",
        ta: "உரிமையாளரின் முழுப் பெயர் *",
        te: "యజమాని పూర్తి పేరు *",
        bn: "মালিকের পুরো নাম *",
      );
  String get ownerNameHint => tr(
        en: "e.g. Rajesh Patil",
        mr: "उदा. भूषण राजाराम पाटील",
        hi: "उदा. राजेश पाटिल",
        gu: "દા.ત. રાજેશ પટેલ",
        kn: "ಉದಾ. ರಾಜೇಶ್ ಪಾಟೀಲ್",
        ta: "எ.கா. ராஜேஷ்",
        te: "ఉదా. రాజేష్ పాటిల్",
        bn: "যেমন রাজেশ পাটিল",
      );
  String get phoneLabel => tr(
        en: "Phone Number (for calls) *",
        mr: "मोबाईल नंबर (कॉलसाठी) *",
        hi: "मोबाइल नंबर (कॉल के लिए) *",
        gu: "મોબાઇલ નંબર (કોલ માટે) *",
        kn: "ಮೊಬೈಲ್ ಸಂಖ್ಯೆ (ಕರೆಗಳಿಗಾಗಿ) *",
        ta: "தொலைபேசி எண் *",
        te: "మొబైల్ నంబర్ *",
        bn: "মোবাইল নম্বর *",
      );
  String get whatsappLabel => tr(
        en: "WhatsApp Number *",
        mr: "WhatsApp नंबर *",
        hi: "व्हाट्सएप नंबर *",
        gu: "વોટ્સએપ નંબર *",
        kn: "ವಾಟ್ಸಾಪ್ ಸಂಖ್ಯೆ *",
        ta: "வாட்ஸ்அப் எண் *",
        te: "వాట్సాప్ నంబర్ *",
        bn: "হোয়াটসঅ্যাপ নম্বর *",
      );
  String get whatsappHint => tr(
        en: "10-digit WhatsApp number (e.g. 9822012345)",
        mr: "१० अंकी WhatsApp नंबर (उदा. 9822012345)",
        hi: "10 अंकों का व्हाट्सएप नंबर (उदा. 9822012345)",
        gu: "10 અંકનો વોટ્સએપ નંબર (દા.ત. 9822012345)",
        kn: "10 ಅಂಕಿಗಳ ವಾಟ್ಸಾಪ್ ಸಂಖ್ಯೆ (ಉದಾ. 9822012345)",
        ta: "10 இலக்க வாட்ஸ்அப் எண் (எ.கா. 9822012345)",
        te: "10 అంకెల వాట్సాప్ నంబర్ (ఉదా. 9822012345)",
        bn: "১০ অঙ্কের হোয়াটসঅ্যাপ নম্বর (যেমন 9822012345)",
      );
  String get countryLabel => tr(
        en: "Country *",
        mr: "देश *",
        hi: "देश *",
        gu: "દેશ *",
        kn: "ದೇಶ *",
        ta: "நாடு *",
        te: "దేశం *",
        bn: "দেশ *",
      );
  String get countryHint => tr(
        en: "e.g. India",
        mr: "उदा. भारत",
        hi: "उदा. भारत",
        gu: "દા.ત. ભારત",
        kn: "ಉದಾ. ಭಾರತ",
        ta: "எ.கா. இந்தியா",
        te: "ఉదా. భారతదేశం",
        bn: "যেমন ভারত",
      );
  String get stateLabel => tr(
        en: "State *",
        mr: "राज्य *",
        hi: "राज्य *",
        gu: "રાજ્ય *",
        kn: "ರಾಜ್ಯ *",
        ta: "மாநிலம் *",
        te: "రాష్ట్రం *",
        bn: "রাজ্য *",
      );
  String get stateHint => tr(
        en: "e.g. Maharashtra",
        mr: "उदा. महाराष्ट्र",
        hi: "उदा. महाराष्ट्र",
        gu: "દા.ત. મહારાષ્ટ્ર",
        kn: "ಉದಾ. ಮಹಾರಾಷ್ಟ್ರ",
        ta: "எ.கா. மகாராஷ்டிரா",
        te: "ఉదా. మహారాష్ట్ర",
        bn: "যেমন মহারাষ্ট্র",
      );
  String get addressLabel => tr(
        en: "Full Nursery Address *",
        mr: "नर्सरीचा संपूर्ण पत्ता *",
        hi: "नर्सरी का पूरा पता *",
        gu: "નર્સરીનું પૂરું સરનામું *",
        kn: "ನರ್ಸರಿಯ ಪೂರ್ಣ ವಿಳಾಸ *",
        ta: "முழு நர்சரி முகவரி *",
        te: "పూర్తి నర్సరీ చిరునామా *",
        bn: "নার্সারির সম্পূর্ণ ঠিকানা *",
      );
  String get addressHint => tr(
        en: "e.g. Station Road, Sangli",
        mr: "उदा. कवलापूर रोड, सांगली",
        hi: "उदा. स्टेशन रोड, सांगली",
        gu: "દા.ત. સ્ટેશન રોડ",
        kn: "ಉದಾ. ಸ್ಟೇಷನ್ ರಸ್ತೆ",
        ta: "எ.கா. ஸ்டேஷன் ரோடு",
        te: "ఉదా. స్టేషన్ రోడ్",
        bn: "যেমন স্টেশন রোড",
      );
  String get cityLabel => tr(
        en: "City / Taluka *",
        mr: "तालुका / शहर *",
        hi: "तालुका / शहर *",
        gu: "તાલુકો / શહેર *",
        kn: "ತಾಲೂಕು / ನಗರ *",
        ta: "நகரம் / தாலுகா *",
        te: "తాలూకా / నగరం *",
        bn: "শহর / উপজেলা *",
      );
  String get districtLabel => tr(
        en: "District *",
        mr: "जिल्हा *",
        hi: "जिला *",
        gu: "જિલ્લો *",
        kn: "ಜಿಲ್ಲೆ *",
        ta: "மாவட்டம் *",
        te: "జిల్లా *",
        bn: "জেলা *",
      );
  String get gpsLocationTitle => tr(
        en: "GPS Location (for distance calculation)",
        mr: "GPS लोकेशन (ग्राहकांपासून अंतर मोजण्यासाठी)",
        hi: "जीपीएस स्थान (दूरी गणना के लिए)",
        gu: "GPS સ્થાન (અંતર ગણતરી માટે)",
        kn: "ಜಿಪಿಎಸ್ ಸ್ಥಳ",
        ta: "ஜிபிஎஸ் இடம்",
        te: "GPS స్థానం",
        bn: "জিপিএস অবস্থান",
      );
  String get useCurrentGps => tr(
        en: "Use current GPS location",
        mr: "सध्याचे GPS लोकेशन वापरा",
        hi: "वर्तमान जीपीएस स्थान का उपयोग करें",
        gu: "હાલનું GPS સ્થાન વાપરો",
        kn: "ಪ್ರಸ್ತುತ ಜಿಪಿಎಸ್ ಸ್ಥಳ ಬಳಸಿ",
        ta: "தற்போதைய ஜிபிஎஸ் இருப்பிடத்தைப் பயன்படுத்தவும்",
        te: "ప్రస్తుత GPS స్థానాన్ని ఉపయోగించండి",
        bn: "বর্তমান জিপিএস অবস্থান ব্যবহার করুন",
      );
  String get submitRegistration => tr(
        en: "Submit Registration Application",
        mr: "नोंदणी अर्ज पाठवा",
        hi: "पंजीकरण आवेदन जमा करें",
        gu: "નોંધણી અરજી સબમિટ કરો",
        kn: "ನೋಂದಣಿ ಅರ್ಜಿಯನ್ನು ಸಲ್ಲಿಸಿ",
        ta: "பதிவு விண்ணப்பத்தை சமர்ப்பிக்கவும்",
        te: "నమోదు దరఖాస్తును సమర్పించండి",
        bn: "নিবন্ধন আবেদন জমা দিন",
      );

  // Nursery Pending Approval
  String get approvalStatusTitle => tr(
        en: "Registration Approval Status",
        mr: "नोंदणी स्थिती",
        hi: "पंजीकरण स्थिति",
        gu: "નોંધણી સ્થિતિ",
        kn: "ನೋಂದಣಿ ಸ್ಥಿತಿ",
        ta: "பதிவு நிலை",
        te: "నమోదు స్థితి",
        bn: "নিবন্ধন স্থিতি",
      );
  String get verificationInProgress => tr(
        en: "Registration Under Review",
        mr: "नोंदणी पडताळणी सुरू आहे",
        hi: "पंजीकरण समीक्षाधीन है",
        gu: "નોંધણી સમીક્ષા હેઠળ છે",
        kn: "ನೋಂದಣಿ ಪರಿಶೀಲನೆಯಲ್ಲಿದೆ",
        ta: "சரிபார்ப்பு செயலில் உள்ளது",
        te: "నమోదు సమీక్షలో ఉంది",
        bn: "নিবন্ধন পর্যালোচনার অধীন",
      );
  String get verificationNotice => tr(
        en: "Your application has been submitted to Super Admin. Once approved, your nursery will be live for customers.",
        mr: "तुमचा अर्ज Super Admin कडे पाठवण्यात आला आहे. पडताळणी पूर्ण झाल्यानंतर तुमची रोपवाटिका ग्राहकांसाठी थेट उपलब्ध होईल.",
        hi: "आपका आवेदन सुपर एडमिन को भेज दिया गया है। अनुमोदन के बाद आपकी नर्सरी ग्राहकों के लिए लाइव होगी।",
        gu: "તમારી અરજી સુપર એડમિનને મોકલવામાં આવી છે. મંજૂરી પછી નર્સરી ગ્રાહકો માટે ઉપલબ્ધ થશે.",
        kn: "ನಿಮ್ಮ ಅರ್ಜಿಯನ್ನು ಸಲ್ಲಿಸಲಾಗಿದೆ. ಅನುಮೋದನೆಯ ನಂತರ ನರ್ಸರಿ ಲೈವ್ ಆಗುತ್ತದೆ.",
        ta: "விண்ணப்பம் சமர்ப்பிக்கப்பட்டது. ஒப்புதலுக்குப் பிறகு நேரலை செய்யப்படும்.",
        te: "మీ దరఖాస్తు సమర్పించబడింది. ఆమోదం తర్వాత ప్రత్యక్ష ప్రసారం చేయబడుతుంది.",
        bn: "আপনার আবেদন জমা দেওয়া হয়েছে। অনুমোদনের পর লাইভ হবে।",
      );
  String get submittedDetails => tr(
        en: "Submitted Details",
        mr: "नोंदणी तपशील",
        hi: "जमा किए गए विवरण",
        gu: "સબમિટ કરેલી વિગતો",
        kn: "ಸಲ್ಲಿಸಲಾದ ವಿವರಗಳು",
        ta: "சமர்ப்பிக்கப்பட்ட விவரங்கள்",
        te: "సమర్పించిన వివరాలు",
        bn: "জমা দেওয়া বিবরণ",
      );
  String get demoTestingTitle => "🧪 Demo Mode";
  String get demoTestingNotice => tr(
        en: "Simulate Super Admin approval and preview the dashboard by tapping below:",
        mr: "सुपर ॲडमिन वेब पोर्टलवरून मंजुरी मिळाल्यावर डॅशबोर्ड कसा दिसतो हे पाहण्यासाठी खालील बटण दाबा:",
        hi: "सुपर एडमिन अनुमोदन का अनुकरण करने के लिए नीचे टैप करें:",
        gu: "સુપર એડમિન મંજૂરીનું પૂર્વાવલોકન કરવા નીચે ટેપ કરો:",
        kn: "ಅನುಮೋದನೆಯನ್ನು ಪೂರ್ವವೀಕ್ಷಣೆ ಮಾಡಲು ಕೆಳಗೆ ಟ್ಯಾಪ್ ಮಾಡಿ:",
        ta: "முன்னோட்டமிட கீழே தட்டவும்:",
        te: "ప్రివ్యూ చేయడానికి క్రింద నొక్కండి:",
        bn: "প্রিভিউ দেখতে নিচে ট্যাপ করুন:",
      );
  String get approveAndOpenDashboard => tr(
        en: "Approve & Open Dashboard",
        mr: "मंजूर करा आणि डॅशबोर्ड उघडा",
        hi: "स्वीकृत करें और डैशबोर्ड खोलें",
        gu: "મંજૂર કરો અને ડેશબોર્ડ ખોલો",
        kn: "ಅನುಮೋದಿಸಿ ಮತ್ತು ಡ್ಯಾಶ್‌ಬೋರ್ಡ್ ತೆರೆಯಿರಿ",
        ta: "ஒப்புதல் அளித்து டாஷ்போர்டைத் திறக்கவும்",
        te: "ఆమోదించండి మరియు డాష్‌బోర్డ్ తెరవండి",
        bn: "অনুমোদন করুন এবং ড্যাশবোর্ড খুলুন",
      );
  String get backToRoleSelection => tr(
        en: "Switch Role",
        mr: "मागे जा",
        hi: "वापस जाएं",
        gu: "પાછા જાઓ",
        kn: "ಹಿಂದೆ ಹೋಗಿ",
        ta: "பின்செல்",
        te: "వెనుకకు వెళ్లండి",
        bn: "ফিরে যান",
      );

  // Nursery Dashboard
  String get activeAndApproved => tr(
        en: "Active & Approved",
        mr: "सक्रिय व प्रमाणित",
        hi: "सक्रिय और स्वीकृत",
        gu: "સક્રિય અને મંજૂર",
        kn: "ಸಕ್ರಿಯ ಮತ್ತು ಅನುಮೋದಿತ",
        ta: "செயலில் மற்றும் அங்கீகரிக்கப்பட்டது",
        te: "యాక్టివ్ మరియు ఆమోదించబడింది",
        bn: "সক্রিয় ও অনুমোদিত",
      );
  String get totalPlants => tr(
        en: "Total Plants",
        mr: "एकूण रोपे",
        hi: "कुल पौधे",
        gu: "કુલ છોડ",
        kn: "ಒಟ್ಟು ಸಸ್ಯಗಳು",
        ta: "மொத்த தாவரங்கள்",
        te: "మొత్తం మొక్కలు",
        bn: "মোট গাছ",
      );
  String get inStockPlants => inStock;
  String get totalVarieties => tr(
        en: "Total Varieties",
        mr: "एकूण प्रकार",
        hi: "कुल किस्में",
        gu: "કુલ જાતો",
        kn: "ಒಟ್ಟು ಪ್ರಭೇದಗಳು",
        ta: "மொத்த வகைகள்",
        te: "మొత్తం రకాలు",
        bn: "মোট প্রজাতি",
      );
  String get addPlantBannerTitle => tr(
        en: "Add New Plant or Variety",
        mr: "नवीन रोप किंवा व्हरायटी जोडा",
        hi: "नया पौधा या किस्म जोड़ें",
        gu: "નવો છોડ અથવા જાત ઉમેરો",
        kn: "ಹೊಸ ಸಸ್ಯ ಅಥವಾ ವಿಧವನ್ನು ಸೇರಿಸಿ",
        ta: "புதிய ஆலை அல்லது வகையைச் சேர்க்கவும்",
        te: "కొత్త మొక్క లేదా రకాన్ని జోడించండి",
        bn: "নতুন গাছ বা প্রজাতি যোগ করুন",
      );
  String get addPlantBannerSubtitle => tr(
        en: "Add marigold, rose, fruit plant varieties, photos and prices.",
        mr: "झेंडू, गुलाब, फळझाडांचे प्रकार, फोटो आणि किमती अपडेट करा.",
        hi: "गेंदा, गुलाब, फलदार पौधों की किस्में, फोटो और कीमतें अपडेट करें।",
        gu: "ગુલાબ, ફળોના છોડની જાતો, ફોટા અને કિંમતો અપડેટ કરો.",
        kn: "ಗುಲಾಬಿ, ಹಣ್ಣಿನ ಗಿಡಗಳ ಪ್ರಭೇದಗಳು, ಫೋಟೋಗಳು ಮತ್ತು ಬೆಲೆಗಳನ್ನು ನವೀಕರಿಸಿ.",
        ta: "ரோஜா, பழ வகைகள், புகைப்படங்கள் மற்றும் விலைகளைப் புதுப்பிக்கவும்.",
        te: "గులాబీ, పండ్ల మొక్కల రకాలు, ఫోటోలు మరియు ధరలను నవీకరించండి.",
        bn: "গোলাপ, ফলের জাত, ছবি ও দাম আপডেট করুন।",
      );
  String get addBtn => tr(
        en: "Add",
        mr: "जोडा",
        hi: "जोड़ें",
        gu: "ઉમેરો",
        kn: "ಸೇರಿಸಿ",
        ta: "சேர்",
        te: "జోడించండి",
        bn: "যোগ করুন",
      );
  String get inventoryTitle => tr(
        en: "My Inventory & Plant Stock",
        mr: "माझा स्टॉक व रोपांची यादी",
        hi: "मेरी सूची और पौधों का स्टॉक",
        gu: "મારો સ્ટોક અને છોડની યાદી",
        kn: "ನನ್ನ ದಾಸ್ತಾನು ಮತ್ತು ಸಸ್ಯಗಳು",
        ta: "எனது தாவரங்களின் இருப்பு",
        te: "నా మొక్కల స్టాక్",
        bn: "আমার স্টক ও গাছপালার তালিকা",
      );
  String get addNewPlantFab => tr(
        en: "Add New Plant",
        mr: "नवीन रोप जोडा",
        hi: "नया पौधा जोड़ें",
        gu: "નવો છોડ ઉમેરો",
        kn: "ಹೊಸ ಸಸ್ಯ ಸೇರಿಸಿ",
        ta: "புதிய தாவரத்தைச் சேர்க்கவும்",
        te: "కొత్త మొక్కను జోడించండి",
        bn: "নতুন গাছ যোগ করুন",
      );
  String get editBtn => tr(
        en: "Edit",
        mr: "संपादित करा",
        hi: "संपादित करें",
        gu: "સંપાદિત કરો",
        kn: "ತಿದ್ದು",
        ta: "திருத்து",
        te: "సవరించండి",
        bn: "সম্পাদনা করুন",
      );
  String get deleteBtn => tr(
        en: "Delete",
        mr: "हटवा",
        hi: "हटाएं",
        gu: "કાઢી નાખો",
        kn: "ಅಳಿಸಿ",
        ta: "நீக்கு",
        te: "తొలగించండి",
        bn: "মুছুন",
      );
  String get cancelBtn => tr(
        en: "Cancel",
        mr: "रद्द करा",
        hi: "रद्द करें",
        gu: "રદ કરો",
        kn: "ರದ್ದುಮಾಡಿ",
        ta: "ரத்து செய்",
        te: "రద్దు చేయండి",
        bn: "বাতিল করুন",
      );
  String varietiesSummary(int total, int available) => tr(
        en: "Total Varieties: $total (Available: $available)",
        mr: "एकूण व्हरायटी: $total (उपलब्ध: $available)",
        hi: "कुल किस्में: $total (उपलब्ध: $available)",
        gu: "કુલ જાતો: $total (ઉપલબ્ધ: $available)",
        kn: "ಒಟ್ಟು ವಿಧಗಳು: $total (ಲಭ್ಯವಿದೆ: $available)",
        ta: "மொத்த வகைகள்: $total (இருப்பில்: $available)",
        te: "మొత్తం రకాలు: $total (అందుబాటులో ఉంది: $available)",
        bn: "মোট প্রজাতি: $total (উপলব্ধ: $available)",
      );
  String get stockToggleHint => tr(
        en: "Tap to toggle stock",
        mr: "स्टॉक बदलण्यासाठी टॅप करा",
        hi: "स्टॉक बदलने के लिए टैप करें",
        gu: "સ્ટોક બદલવા માટે ટેપ કરો",
        kn: "ಸ್ಟಾಕ್ ಬದಲಾಯಿಸಲು ಟ್ಯಾಪ್ ಮಾಡಿ",
        ta: "இருப்பை மாற்ற தட்டவும்",
        te: "స్టాక్ మార్చడానికి నొక్కండి",
        bn: "স্টক পরিবর্তন করতে ট্যাপ করুন",
      );
  String pricePerPlant(double price) => "₹${price.toStringAsFixed(0)} $perPlant";
  String get confirmDeletePlantTitle => tr(
        en: "Delete Plant?",
        mr: "झाड/रोप हटवायचे आहे का?",
        hi: "पौधा हटाएं?",
        gu: "છોડ કાઢી નાખવો છે?",
        kn: "ಸಸ್ಯವನ್ನು ಅಳಿಸುವುದೇ?",
        ta: "தாவரத்தை நீக்கவா?",
        te: "మొక్కను తొలగించాలా?",
        bn: "গাছটি মুছবেন?",
      );
  String confirmDeletePlantMessage(String plantName) => tr(
        en: "Are you sure you want to remove '$plantName'?",
        mr: "तुम्हाला '$plantName' हे रोप कायमचे काढून टाकायचे आहे का?",
        hi: "क्या आप वाकई '$plantName' को हटाना चाहते हैं?",
        gu: "શું તમે ખરેખર '$plantName' કાઢી નાખવા માંગો છો?",
        kn: "ನೀವು ಖಚಿತವಾಗಿ '$plantName' ತೆಗೆದುಹಾಕಲು ಬಯಸುವಿರಾ?",
        ta: "'$plantName' ஐ நிச்சயமாக நீக்க விரும்புகிறீர்களா?",
        te: "మీరు నిజంగా '$plantName' ను తొలగించాలనుకుంటున్నారా?",
        bn: "আপনি কি সত্যিই '$plantName' মুছে ফেলতে চান?",
      );
  String plantDeletedSnackbar(String plantName) => tr(
        en: "'$plantName' was removed.",
        mr: "'$plantName' हटवले गेले.",
        hi: "'$plantName' हटा दिया गया।",
        gu: "'$plantName' કાઢી નાખવામાં આવ્યું.",
        kn: "'$plantName' ತೆಗೆದುಹಾಕಲಾಗಿದೆ.",
        ta: "'$plantName' நீக்கப்பட்டது.",
        te: "'$plantName' తొలగించబడింది.",
        bn: "'$plantName' মুছে ফেলা হয়েছে।",
      );

  // Add / Edit Plant Screen
  String get updatePlantTitle => tr(
        en: "Update Plant",
        mr: "रोप अपडेट करा",
        hi: "पौधा अपडेट करें",
        gu: "છોડ અપડેટ કરો",
        kn: "ಸಸ್ಯ ನವೀಕರಿಸಿ",
        ta: "தாவரத்தைப் புதுப்பிக்கவும்",
        te: "మొక్కను అప్‌డేట్ చేయండి",
        bn: "গাছ আপডেট করুন",
      );
  String get addPlantTitle => tr(
        en: "Add New Plant",
        mr: "नवीन रोप जोडा",
        hi: "नया पौधा जोड़ें",
        gu: "નવો છોડ ઉમેરો",
        kn: "ಹೊಸ ಸಸ್ಯ ಸೇರಿಸಿ",
        ta: "புதிய தாவரத்தைச் சேர்க்கவும்",
        te: "కొత్త మొక్కను జోడించండి",
        bn: "নতুন গাছ যোগ করুন",
      );
  String get plantBasicInfo => tr(
        en: "Plant Basic Information",
        mr: "रोपाची मूलभूत माहिती",
        hi: "पौधे की मूल जानकारी",
        gu: "છોડની મૂળભૂત માહિતી",
        kn: "ಸಸ್ಯದ ಮೂಲ ಮಾಹಿತಿ",
        ta: "தாவர அடிப்படை தகவல்",
        te: "మొక్క ప్రాథమిక సమాచారం",
        bn: "গাছের প্রাথমিক তথ্য",
      );
  String get marathiNameLabel => tr(
        en: "Plant Local / Regional Name *",
        mr: "रोपाचे मराठी नाव *",
        hi: "पौधे का नाम *",
        gu: "છોડનું નામ *",
        kn: "ಸಸ್ಯದ ಹೆಸರು *",
        ta: "தாவர பெயர் *",
        te: "మొక్క పేరు *",
        bn: "গাছের নাম *",
      );
  String get englishNameLabel => tr(
        en: "English Name (Optional)",
        mr: "इंग्रजी नाव (पर्यायी)",
        hi: "अंग्रेजी नाम (वैकल्पिक)",
        gu: "અંગ્રેજી નામ (વૈકલ્પિક)",
        kn: "ಇಂಗ್ಲಿಷ್ ಹೆಸರು (ಐಚ್ಛಿಕ)",
        ta: "ஆங்கில பெயர் (விருப்பமானது)",
        te: "ఇంగ్లీష్ పేరు (ఐచ్ఛికం)",
        bn: "ইংরেজি নাম (ঐচ্ছিক)",
      );
  String get scientificNameLabel => tr(
        en: "Scientific Name (Optional)",
        mr: "शास्त्रीय / बॉटनिकल नाव (पर्यायी)",
        hi: "वैज्ञानिक नाम (वैकल्पिक)",
        gu: "વૈજ્ઞાનિક નામ (વૈકલ્પિક)",
        kn: "ವೈಜ್ಞಾನಿಕ ಹೆಸರು (ಐಚ್ಛಿಕ)",
        ta: "அறிவியல் பெயர் (விருப்பமானது)",
        te: "శాస్త్రీయ నామం (ఐచ్ఛికం)",
        bn: "বৈজ্ঞানিক নাম (ঐচ্ছিক)",
      );
  String get subcategoryLabel => tr(
        en: "Subcategory (Select or Type)",
        mr: "उप-कॅटेगरी निवडा किंवा टाइप करा",
        hi: "उप-श्रेणी चुनें या टाइप करें",
        gu: "પેટા-કેટેગરી પસંદ કરો અથવા ટાઈપ કરો",
        kn: "ಉಪವರ್ಗವನ್ನು ಆಯ್ಕೆಮಾಡಿ ಅಥವಾ ಟೈಪ್ ಮಾಡಿ",
        ta: "துணைப்பிரிவை தேர்ந்தெடுக்கவும் அல்லது தட்டச்சு செய்யவும்",
        te: "ఉప-వర్గాన్ని ఎంచుకోండి లేదా టైప్ చేయండి",
        bn: "উপ-বিভাগ নির্বাচন করুন বা টাইপ করুন",
      );
  String get plantDetailsSectionTitle => tr(
        en: "Plant Details (Specifications)",
        mr: "रोपाची सविस्तर माहिती (Plant Details)",
        hi: "पौधे का विस्तृत विवरण",
        gu: "છોડની વિગતવાર માહિતી",
        kn: "ಸಸ್ಯದ ವಿವರವಾದ ಮಾಹಿತಿ",
        ta: "தாவர விவரங்கள்",
        te: "మొక్క వివరాలు",
        bn: "গাছের বিস্তারিত তথ্য",
      );
  String get plantAgeLabel => tr(
        en: "Plant Age",
        mr: "रोपाचे वय",
        hi: "पौधे की उम्र",
        gu: "છોડની ઉંમર",
        kn: "ಸಸ್ಯದ ವಯಸ್ಸು",
        ta: "தாவர வயது",
        te: "మొక్క వయస్సు",
        bn: "গাছের বয়স",
      );
  String get plantHeightLabel => tr(
        en: "Plant Height",
        mr: "रोपाची उंची",
        hi: "पौधे की ऊंचाई",
        gu: "છોડની ઊંચાઈ",
        kn: "ಸಸ್ಯದ ಎತ್ತರ",
        ta: "தாவர உயரம்",
        te: "మొక్క ఎత్తు",
        bn: "গাছের উচ্চতা",
      );
  String get potSizeLabel => tr(
        en: "Pot Size / Bag Size",
        mr: "कुंडी / बॅगचा आकार",
        hi: "गमले / बैग का आकार",
        gu: "કૂંડા / બેગનું કદ",
        kn: "ಮಡಕೆ / ಬ್ಯಾಗ್ ಗಾತ್ರ",
        ta: "தொட்டி / பை அளவு",
        te: "కుండీ / బ్యాగ్ పరిమాణం",
        bn: "টব / ব্যাগের আকার",
      );
  String get potTypeLabel => tr(
        en: "Pot Type / Container",
        mr: "कुंडीचा प्रकार / कंटेनर",
        hi: "गमले का प्रकार",
        gu: "કૂંડાનો પ્રકાર",
        kn: "ಮಡಕೆ ಪ್ರಕಾರ",
        ta: "தொட்டி வகை",
        te: "కుండీ రకం",
        bn: "টবের ধরণ",
      );
  String get selectCategoryLabel => tr(
        en: "Select Category *",
        mr: "कॅटेगिरी निवडा *",
        hi: "श्रेणी चुनें *",
        gu: "કેટેગરી પસંદ કરો *",
        kn: "ವರ್ಗ ಆಯ್ಕೆಮಾಡಿ *",
        ta: "வகையைத் தேர்ந்தெடுக்கவும் *",
        te: "వర్గాన్ని ఎంచుకోండి *",
        bn: "বিভাগ নির্বাচন করুন *",
      );
  String get plantDescriptionLabel => tr(
        en: "Plant Description",
        mr: "रोपाचे वर्णन",
        hi: "पौधे का विवरण",
        gu: "છોડનું વર્ણન",
        kn: "ಸಸ್ಯದ ವಿವರಣೆ",
        ta: "தாவர விளக்கம்",
        te: "మొక్క వివరణ",
        bn: "গাছের বিবরণ",
      );
  String get varietiesAndPricesHeader => tr(
        en: "Varieties & Prices",
        mr: "प्रकार व किमती",
        hi: "किस्में और कीमतें",
        gu: "જાતો અને કિંમતો",
        kn: "ವಿಧಗಳು ಮತ್ತು ಬೆಲೆಗಳು",
        ta: "வகைகள் மற்றும் விலைகள்",
        te: "రకాలు మరియు ధరలు",
        bn: "প্রজাতি ও মূল্য",
      );
  String get addVarietyBtn => tr(
        en: "Add Variety",
        mr: "प्रकार जोडा",
        hi: "किस्म जोड़ें",
        gu: "જાત ઉમેરો",
        kn: "ವಿಧ ಸೇರಿಸಿ",
        ta: "வகையைச் சேர்க்கவும்",
        te: "రకాన్ని జోడించండి",
        bn: "প্রজাতি যোগ করুন",
      );
  String get varietyNameLabel => tr(
        en: "Variety Name",
        mr: "प्रकाराचे नाव",
        hi: "किस्म का नाम",
        gu: "જાતનું નામ",
        kn: "ವಿಧದ ಹೆಸರು",
        ta: "வகையின் பெயர்",
        te: "రకం పేరు",
        bn: "প্রজাতির নাম",
      );
  String get priceLabel => tr(
        en: "Price (₹)",
        mr: "किंमत (₹)",
        hi: "कीमत (₹)",
        gu: "કિંમત (₹)",
        kn: "ಬೆಲೆ (₹)",
        ta: "விலை (₹)",
        te: "ధర (₹)",
        bn: "মূল্য (₹)",
      );
  String get noteLabel => tr(
        en: "Note (e.g. Tray seedling, Pot)",
        mr: "टीप (उदा. ट्रे रोप, कुंडी)",
        hi: "नोट (उदा. ट्रे पौधा, गमला)",
        gu: "નોંધ (દા.ત. ટ્રે રોપ, કૂંડું)",
        kn: "ಟಿಪ್ಪಣಿ (ಉದಾ. ಟ್ರೇ, ಮಡಕೆ)",
        ta: "குறிப்பு",
        te: "గమనిక",
        bn: "নোট (যেমন ট্রে চারা, টব)",
      );
  String get saveChanges => tr(
        en: "Save Changes",
        mr: "बदल सेव्ह करा",
        hi: "परिवर्तन सहेजें",
        gu: "ફેરફારો સાચવો",
        kn: "ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ",
        ta: "மாற்றங்களைச் சேமிக்கவும்",
        te: "మార్పులను సేవ్ చేయండి",
        bn: "পরিবর্তন সংরক্ষণ করুন",
      );
  String get listPlant => tr(
        en: "List Plant",
        mr: "रोप लिस्ट करा",
        hi: "पौधा सूचीबद्ध करें",
        gu: "છોડ યાદી કરો",
        kn: "ಸಸ್ಯವನ್ನು ಪಟ್ಟಿ ಮಾಡಿ",
        ta: "தாவரத்தை பட்டியலிடுங்கள்",
        te: "మొక్కను జాబితా చేయండి",
        bn: "গাছ তালিকাভুক্ত করুন",
      );
  String get suggestedVarietiesHeader => tr(
        en: "⚡ Suggested Options for this Plant (Tap to Add):",
        mr: "⚡ या रोपाशी संबंधित सुचवलेले प्रकार (टॅप करून जोडा):",
        hi: "⚡ इस पौधे के लिए सुझाए गए प्रकार (टैप करके जोड़ें):",
        gu: "⚡ આ છોડ માટે સૂચવેલ વિકલ્પો (ટેપ કરીને ઉમેરો):",
        kn: "⚡ ಸೂಚಿಸಲಾದ ಆಯ್ಕೆಗಳು (ಸೇರಿಸಲು ಟ್ಯಾಪ್ ಮಾಡಿ):",
        ta: "⚡ பரிந்துரைக்கப்பட்ட விருப்பங்கள்:",
        te: "⚡ సూచించబడిన ఎంపికలు:",
        bn: "⚡ প্রস্তাবিত বিকল্প (যোগ করতে ট্যাপ করুন):",
      );
  String get autoFillSuggestionsBtn => tr(
        en: "Auto-fill Options",
        mr: "सुचवलेले पर्याय भरा",
        hi: "सुझाए गए विकल्प भरें",
        gu: "સૂચવેલ વિકલ્પો ભરો",
        kn: "ಆಯ್ಕೆಗಳನ್ನು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಭರ್ತಿ ಮಾಡಿ",
        ta: "விருப்பங்களை நிரப்பவும்",
        te: "ఎంపికలను పూరించండి",
        bn: "বিকল্প পূরণ করুন",
      );
  String get resetToCategoryPresets => tr(
        en: "Apply Category Defaults",
        mr: "या वर्गवारीचे प्रकार लागू करा",
        hi: "श्रेणी डिफ़ॉल्ट लागू करें",
        gu: "ડિફૉલ્ટ્સ લાગુ કરો",
        kn: "ವರ್ಗದ ಡೀಫಾಲ್ಟ್‌ಗಳನ್ನು ಅನ್ವಯಿಸಿ",
        ta: "வகை இயல்புநிலைகளைப் பயன்படுத்துங்கள்",
        te: "వర్గం డిఫాల్ట్‌లను వర్తింపజేయండి",
        bn: "বিভাগের ডিফল্ট প্রয়োগ করুন",
      );
  String get varietyAlreadyAdded => tr(
        en: "This variety is already added.",
        mr: "हा प्रकार आधीच जोडलेला आहे.",
        hi: "यह किस्म पहले से जोड़ी गई है।",
        gu: "આ જાત પહેલેથી ઉમેરેલી છે.",
        kn: "ಈ ವಿಧವನ್ನು ಈಗಾಗಲೇ ಸೇರಿಸಲಾಗಿದೆ.",
        ta: "இந்த வகை ஏற்கனவே சேர்க்கப்பட்டுள்ளது.",
        te: "ఈ రకం ఇప్పటికే జోడించబడింది.",
        bn: "এই জাতটি ইতিমধ্যে যোগ করা হয়েছে।",
      );

  // Category translation across all 8 languages
  String translateCategory(String cat) {
    final clean = cat.trim().toLowerCase();
    String key = "all";
    if (clean == "all" ||
        clean == "सर्व" ||
        clean == "सभी" ||
        clean == "બધા" ||
        clean == "ಎಲ್ಲಾ" ||
        clean == "அனைத்தும்" ||
        clean == "అన్నీ" ||
        clean == "সব" ||
        clean.isEmpty) {
      key = "all";
    } else if (clean.contains("फूल") ||
        clean.contains("फुल") ||
        clean.contains("flower") ||
        clean.contains("ફૂલ") ||
        clean.contains("ಹೂವು") ||
        clean.contains("பூ") ||
        clean.contains("పూల")) {
      key = "flowers";
    } else if (clean.contains("फळ") ||
        clean.contains("फल") ||
        clean.contains("fruit") ||
        clean.contains("ફળ") ||
        clean.contains("ಹಣ್ಣು") ||
        clean.contains("பழ") ||
        clean.contains("పండ్ల")) {
      key = "fruits";
    } else if (clean.contains("शोभ") ||
        clean.contains("सजावट") ||
        clean.contains("ornamental") ||
        clean.contains("indoor") ||
        clean.contains("અલંકાર") ||
        clean.contains("ಅಲಂಕಾರ") ||
        clean.contains("அலங்கார")) {
      key = "ornamental";
    } else if (clean.contains("भाजी") ||
        clean.contains("सब्जी") ||
        clean.contains("vegetable") ||
        clean.contains("શાકભાજી") ||
        clean.contains("ತರಕಾರಿ") ||
        clean.contains("காய்கறி") ||
        clean.contains("కూరగాయ")) {
      key = "vegetables";
    } else if (clean.contains("शेती") ||
        clean.contains("खेती") ||
        clean.contains("farm") ||
        clean.contains("timber") ||
        clean.contains("કૃષિ") ||
        clean.contains("ಕೃಷಿ") ||
        clean.contains("விவசாய") ||
        clean.contains("వ్యవసాయ")) {
      key = "farm";
    } else if (clean.contains("खत") ||
        clean.contains("खाद") ||
        clean.contains("fertilizer") ||
        clean.contains("pot") ||
        clean.contains("ગમલે") ||
        clean.contains("ಗೊಬ್ಬರ") ||
        clean.contains("உரம்") ||
        clean.contains("ఎరువు")) {
      key = "fertilizers";
    } else if (clean.contains("बियाणे") ||
        clean.contains("बीज") ||
        clean.contains("seed") ||
        clean.contains("બીજ") ||
        clean.contains("ಬೀಜ") ||
        clean.contains("விதை") ||
        clean.contains("విత్తన") ||
        clean.contains("বীজ")) {
      key = "seeds";
    } else if (clean.contains("औषधी") ||
        clean.contains("medicinal") ||
        clean.contains("ઔષધી") ||
        clean.contains("ಔಷಧೀಯ") ||
        clean.contains("மூலிகை") ||
        clean.contains("ఔషధ") ||
        clean.contains("ভেষজ")) {
      key = "medicinal";
    } else {
      return cat;
    }

    switch (lang) {
      case AppLanguage.mr:
        switch (key) {
          case "all": return "सर्व";
          case "flowers": return "फुलझाडे";
          case "fruits": return "फळझाडे";
          case "ornamental": return "शोभेची झाडे";
          case "vegetables": return "भाजीपाला रोपे";
          case "farm": return "शेती व सावलीची झाडे";
          case "fertilizers": return "खते व कुंडी";
          case "seeds": return "बियाणे";
          case "medicinal": return "औषधी वनस्पती";
        }
        break;
      case AppLanguage.hi:
        switch (key) {
          case "all": return "सभी";
          case "flowers": return "फूल वाले पौधे";
          case "fruits": return "फलदार पौधे";
          case "ornamental": return "सजावटी पौधे";
          case "vegetables": return "सब्जी के पौधे";
          case "farm": return "खेती और छायादार पेड़";
          case "fertilizers": return "खाद और गमले";
          case "seeds": return "बीज";
          case "medicinal": return "औषधीय पौधे";
        }
        break;
      case AppLanguage.gu:
        switch (key) {
          case "all": return "બધા";
          case "flowers": return "ફૂલના છોડ";
          case "fruits": return "ફળોના વૃક્ષો";
          case "ornamental": return "શોભાના છોડ";
          case "vegetables": return "શાકભાજીના છોડ";
          case "farm": return "ખેતી અને છાંયડાના વૃક્ષો";
          case "fertilizers": return "ખાતર અને કૂંડાં";
          case "seeds": return "બીજ";
          case "medicinal": return "ઔષધીય વનસ્પતિ";
        }
        break;
      case AppLanguage.kn:
        switch (key) {
          case "all": return "ಎಲ್ಲಾ";
          case "flowers": return "ಹೂವಿನ ಗಿಡಗಳು";
          case "fruits": return "ಹಣ್ಣಿನ ಗಿಡಗಳು";
          case "ornamental": return "ಅಲಂಕಾರಿಕ ಸಸ್ಯಗಳು";
          case "vegetables": return "ತರಕಾರಿ ಸಸಿಗಳು";
          case "farm": return "ಕೃಷಿ ಮತ್ತು ನೆರಳಿನ ಮರಗಳು";
          case "fertilizers": return "ಗೊಬ್ಬರ ಮತ್ತು ಮಡಕೆಗಳು";
          case "seeds": return "ಬೀಜಗಳು";
          case "medicinal": return "ಔಷಧೀಯ ಸಸ್ಯಗಳು";
        }
        break;
      case AppLanguage.ta:
        switch (key) {
          case "all": return "அனைத்தும்";
          case "flowers": return "பூச்செடிகள்";
          case "fruits": return "பழ மரங்கள்";
          case "ornamental": return "அலங்கார செடிகள்";
          case "vegetables": return "காய்கறி நாற்றுகள்";
          case "farm": return "விவசாய மற்றும் நிழல் மரங்கள்";
          case "fertilizers": return "உரம் மற்றும் தொட்டிகள்";
          case "seeds": return "விதைகள்";
          case "medicinal": return "மூலிகைத் தாவரங்கள்";
        }
        break;
      case AppLanguage.te:
        switch (key) {
          case "all": return "అన్నీ";
          case "flowers": return "పూల మొక్కలు";
          case "fruits": return "పండ్ల మొక్కలు";
          case "ornamental": return "అలంకార మొక్కలు";
          case "vegetables": return "కూరగాయల మొక్కలు";
          case "farm": return "వ్యవసాయ మరియు నీడ చెట్లు";
          case "fertilizers": return "ఎరువులు మరియు కుండీలు";
          case "seeds": return "విత్తనాలు";
          case "medicinal": return "ఔషధ మొక్కలు";
        }
        break;
      case AppLanguage.bn:
        switch (key) {
          case "all": return "সব";
          case "flowers": return "ফুলের গাছ";
          case "fruits": return "ফলের গাছ";
          case "ornamental": return "শোভাময় গাছ";
          case "vegetables": return "শাকসবজির চারা";
          case "farm": return "কৃষি ও ছায়া গাছ";
          case "fertilizers": return "সার ও টব";
          case "seeds": return "বীজ";
          case "medicinal": return "ঔষধি গাছ";
        }
        break;
      case AppLanguage.en:
        switch (key) {
          case "all": return "All";
          case "flowers": return "Flower Plants";
          case "fruits": return "Fruit Trees";
          case "ornamental": return "Ornamental Plants";
          case "vegetables": return "Vegetable Seedlings";
          case "farm": return "Timber & Farm Trees";
          case "fertilizers": return "Fertilizers & Pots";
          case "seeds": return "Seeds";
          case "medicinal": return "Medicinal Plants";
        }
    }
    return cat;
  }

  // Distance formatter
  String formatDistance(double km) {
    if (isMr) {
      if (km < 1.0) return "${(km * 1000).round()} मी. दूर";
      return "${km.toStringAsFixed(1)} किमी दूर";
    } else if (isHi) {
      if (km < 1.0) return "${(km * 1000).round()} मी. दूर";
      return "${km.toStringAsFixed(1)} किमी दूर";
    } else if (isGu) {
      if (km < 1.0) return "${(km * 1000).round()} મી. દૂર";
      return "${km.toStringAsFixed(1)} કિમી દૂર";
    } else if (isKn) {
      if (km < 1.0) return "${(km * 1000).round()} ಮೀ. ದೂರ";
      return "${km.toStringAsFixed(1)} ಕಿಮೀ ದೂರ";
    } else if (isTa) {
      if (km < 1.0) return "${(km * 1000).round()} மீ தூரம்";
      return "${km.toStringAsFixed(1)} கிமீ தூரம்";
    } else if (isTe) {
      if (km < 1.0) return "${(km * 1000).round()} మీ. దూరం";
      return "${km.toStringAsFixed(1)} కి.మీ దూరం";
    } else if (isBn) {
      if (km < 1.0) return "${(km * 1000).round()} মিটার দূরে";
      return "${km.toStringAsFixed(1)} কিমি দূরে";
    } else {
      if (km < 1.0) return "${(km * 1000).round()} m away";
      return "${km.toStringAsFixed(1)} km away";
    }
  }

  // Plant Name display helper based on language
  String getPlantName({required String nameMr, required String nameEn}) {
    if (isEn) {
      if (nameEn.isNotEmpty && !Plant.isDevanagari(nameEn)) return nameEn;
      if (nameEn.isNotEmpty) return Plant.resolveEnglishName(nameEn);
      return Plant.resolveEnglishName(nameMr);
    } else {
      if (nameMr.isNotEmpty && Plant.isDevanagari(nameMr)) return nameMr;
      if (nameMr.isNotEmpty) return Plant.resolveMarathiName(nameMr);
      return Plant.resolveMarathiName(nameEn);
    }
  }

  String get viewAll => tr(
        en: "View All",
        mr: "सर्व पहा",
        hi: "सभी देखें",
        gu: "બધા જુઓ",
        kn: "ಎಲ್ಲವನ್ನೂ ವೀಕ್ಷಿಸಿ",
        ta: "அனைத்தையும் காண்க",
        te: "అన్నీ చూడండి",
        bn: "সব দেখুন",
      );
  String get popularPlants => tr(
        en: "Popular Plants",
        mr: "लोकप्रिय रोपे",
        hi: "लोकप्रिय पौधे",
        gu: "લોકપ્રિય છોડ",
        kn: "ಜನಪ್ರಿಯ ಸಸ್ಯಗಳು",
        ta: "பிரபலமான தாவரங்கள்",
        te: "ప్రసిద్ధ మొక్కలు",
        bn: "জনপ্রিয় গাছপালা",
      );
  String get addedToGardenShort => tr(
        en: "Added to garden! ✓",
        mr: "बागेत जोडले! ✓",
        hi: "बगीचे में जोड़ा गया! ✓",
        gu: "બગીચામાં ઉમેરાયું! ✓",
        kn: "ತೋಟಕ್ಕೆ ಸೇರಿಸಲಾಗಿದೆ! ✓",
        ta: "தோட்டத்தில் சேர்க்கப்பட்டது! ✓",
        te: "తోటకు జోడించబడింది! ✓",
        bn: "বাগানে যোগ করা হয়েছে! ✓",
      );
  String get profileAndSettings => tr(
        en: "Profile & Settings",
        mr: "माझे खाते व सेटिंग्ज",
        hi: "प्रोफ़ाइल और सेटिंग्स",
        gu: "પ્રોફાઇલ અને સેટિંગ્સ",
        kn: "ಪ್ರೊಫೈಲ್ ಮತ್ತು ಸೆಟ್ಟಿಂಗ್‌ಗಳು",
        ta: "சுயவிவரம் மற்றும் அமைப்புகள்",
        te: "ప్రొఫైల్ మరియు సెట్టింగ్‌లు",
        bn: "প্রোফাইল এবং সেটিংস",
      );
  String get guestCustomer => tr(
        en: "Guest Customer",
        mr: "अतिथी ग्राहक",
        hi: "अतिथि ग्राहक",
        gu: "અતિથિ ગ્રાહક",
        kn: "ಅತಿಥಿ ಗ್ರಾಹಕ",
        ta: "விருந்தினர் வாடிக்கையாளர்",
        te: "అతిథి కస్టమర్",
        bn: "অতিথি গ্রাহক",
      );
  String get changeOrRefreshLocation => tr(
        en: "Change / Refresh Location",
        mr: "लोकेशन बदला / रिफ्रेश",
        hi: "स्थान बदलें / रिफ्रेश",
        gu: "સ્થાન બદલો / રિફ્રેશ",
        kn: "ಸ್ಥಳ ಬದಲಾಯಿಸಿ / ರಿಫ್ರೆಶ್",
        ta: "இருப்பிடத்தை மாற்றவும் / புதுப்பிக்கவும்",
        te: "స్థానాన్ని మార్చండి / రిఫ్రెష్",
        bn: "অবস্থান পরিবর্তন / রিফ্রেশ",
      );
  String get nurseryAdminPanel => tr(
        en: "Nursery Admin Panel",
        mr: "रोपवाटिका चालक पॅनेल",
        hi: "नर्सरी एडमिन पैनल",
        gu: "નર્સરી એડમિન પેનલ",
        kn: "ನರ್ಸರಿ ನಿರ್ವಾಹಕ ಫಲಕ",
        ta: "நர்சரி நிர்வாக குழு",
        te: "నర్సరీ నిర్వాహక ప్యానెల్",
        bn: "নার্সারি অ্যাডমিন প্যানেল",
      );
  String get manageYourPlants => tr(
        en: "Manage your plants & stock",
        mr: "आपली नर्सरी व रोपे मॅनेज करा",
        hi: "अपनी नर्सरी और पौधे प्रबंधित करें",
        gu: "તમારી નર્સરી અને છોડનું સંચાલન કરો",
        kn: "ನಿಮ್ಮ ಸಸ್ಯಗಳು ಮತ್ತು ದಾಸ್ತಾನು ನಿರ್ವಹಿಸಿ",
        ta: "உங்கள் தாவரங்களை நிர்வகிக்கவும்",
        te: "మీ మొక్కలను నిర్వహించండి",
        bn: "আপনার গাছপালা পরিচালনা করুন",
      );
  String get open => tr(
        en: "Open",
        mr: "उघडा",
        hi: "खोलें",
        gu: "ખોલો",
        kn: "ತೆರೆಯಿರಿ",
        ta: "திற",
        te: "తెరవండి",
        bn: "খুলুন",
      );
  String get essentialCareTips => tr(
        en: "Essential Care Tips",
        mr: "महत्त्वाचे बागकाम सल्ले",
        hi: "आवश्यक बागवानी टिप्स",
        gu: "મહત્વપૂર્ણ બાગકામ ટિપ્સ",
        kn: "ಅಗತ್ಯ ಆರೈಕೆ ಸಲಹೆಗಳು",
        ta: "அத்தியாவசிய பராமரிப்பு குறிப்புகள்",
        te: "ముఖ్యమైన సంరక్షణ చిట్కాలు",
        bn: "প্রয়োজনীয় যত্ন টিপস",
      );
  String get plantCareGuides => tr(
        en: "Plant Care Guides",
        mr: "रोपांची निगा व सल्ला",
        hi: "पौधों की देखभाल और सलाह",
        gu: "છોડની સંભાળ અને માર્ગદર્શન",
        kn: "ಸಸ್ಯ ಆರೈಕೆ ಮಾರ್ಗದರ್ಶಿಗಳು",
        ta: "தாவர பராமரிப்பு வழிகாட்டிகள்",
        te: "మొక్కల సంరక్షణ గైడ్‌లు",
        bn: "গাছের যত্ন নির্দেশিকা",
      );
  String get noNurseriesAvailable => tr(
        en: "No nurseries currently available.",
        mr: "सध्या कोणतीही रोपवाटिका उपलब्ध नाही.",
        hi: "वर्तमान में कोई नर्सरी उपलब्ध नहीं है।",
        gu: "હાલમાં કોઈ નર્સરી ઉપલબ્ધ નથી.",
        kn: "ಪ್ರಸ್ತುತ ಯಾವುದೇ ನರ್ಸರಿಗಳು ಲಭ್ಯವಿಲ್ಲ.",
        ta: "தற்போது நர்சரிகள் எதுவும் இல்லை.",
        te: "ప్రస్తుతం నర్సరీలు అందుబాటులో లేవు.",
        bn: "বর্তমানে কোনো নার্সারি উপলব্ধ নেই।",
      );
  String get noPlantsAvailable => tr(
        en: "No plants available",
        mr: "कोणतीही रोपे उपलब्ध नाहीत",
        hi: "कोई पौधा उपलब्ध नहीं है",
        gu: "કોઈ છોડ ઉપલબ્ધ નથી",
        kn: "ಯಾವುದೇ ಸಸ್ಯಗಳು ಲಭ್ಯವಿಲ್ಲ",
        ta: "தாவரங்கள் எதுவும் கிடைக்கவில்லை",
        te: "మొక్కలు అందుబాటులో లేవు",
        bn: "কোনো গাছ উপলব্ধ নেই",
      );
  String get languageSelectedNotification => tr(
        en: "English language selected ✓",
        mr: "मराठी भाषा निवडली ✓",
        hi: "हिन्दी भाषा चुनी गई ✓",
        gu: "ગુજરાતી ભાષા પસંદ કરી ✓",
        kn: "ಕನ್ನಡ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಲಾಗಿದೆ ✓",
        ta: "தமிழ் மொழி தேர்ந்தெடுக்கப்பட்டது ✓",
        te: "తెలుగు భాష ఎంపిక చేయబడింది ✓",
        bn: "বাংলা ভাষা নির্বাচিত হয়েছে ✓",
      );
  String get verifiedPlant => tr(
        en: "Verified Plant",
        mr: "प्रमाणित रोप",
        hi: "प्रमाणित पौधा",
        gu: "પ્રમાણિત છોડ",
        kn: "ದೃಢೀಕೃತ ಸಸ್ಯ",
        ta: "சரிபார்க்கப்பட்ட ஆலை",
        te: "ధృవీకరించబడిన మొక్క",
        bn: "যাচাইকৃত গাছ",
      );
  String get certifiedNurseryPartner => tr(
        en: "TreeBazzar Verified Partner",
        mr: "TreeBazzar प्रमाणित विक्रेता",
        hi: "TreeBazzar सत्यापित भागीदार",
        gu: "TreeBazzar પ્રમાણિત ભાગીદાર",
        kn: "TreeBazzar ದೃಢೀಕೃತ ಪಾಲುದಾರ",
        ta: "TreeBazzar சரிபார்க்கப்பட்ட கூட்டாளர்",
        te: "TreeBazzar ధృవీకరించబడిన భాగస్వామి",
        bn: "TreeBazzar যাচাইকৃত অংশীদার",
      );
  String get certifiedFarmerSeller => tr(
        en: "Certified Nursery Seller",
        mr: "खात्रीशीर शेतकरी / रोपवाटिका",
        hi: "सत्यापित किसान / नर्सरी",
        gu: "પ્રમાણિત નર્સરી વિક્રેતા",
        kn: "ಪ್ರಮಾಣೀಕೃತ ನರ್ಸರಿ ಮಾರಾಟಗಾರ",
        ta: "சான்றளிக்கப்பட்ட நர்சரி விற்பனையாளர்",
        te: "సర్టిఫైడ్ నర్సరీ విక్రేత",
        bn: "প্রত্যয়িত নার্সারি বিক্রেতা",
      );
  String get regionalLocation => tr(
        en: "Sangli & Kolhapur Region, Maharashtra",
        mr: "सांगली व कोल्हापूर परिसर, महाराष्ट्र",
        hi: "सांगली और कोल्हापुर क्षेत्र, महाराष्ट्र",
        gu: "સાંગલી અને કોલ્હાપુર પ્રદેશ, મહારાષ્ટ્ર",
        kn: "ಸಾಂಗ್ಲಿ ಮತ್ತು ಕೊಲ್ಹಾಪುರ ಪ್ರದೇಶ, ಮಹಾರಾಷ್ಟ್ರ",
        ta: "சாங்லி மற்றும் கோலாப்பூர் பகுதி, மகாராஷ்டிரா",
        te: "సాంగ్లీ మరియు కొల్హాపూర్ ప్రాంతం, మహారాష్ట్ర",
        bn: "সাংলি ও কোলাপুর অঞ্চল, মহারাষ্ট্র",
      );
  String get defaultWorkingHours => tr(
        en: "8:00 AM - 7:00 PM",
        mr: "सकाळी ८:०० ते संध्याकाळी ७:००",
        hi: "सुबह 8:00 से शाम 7:00 तक",
        gu: "સવારે ૮:૦૦ થી સાંજે ૭:૦૦",
        kn: "ಬೆಳಿಗ್ಗೆ ೮:೦೦ ರಿಂದ ಸಂಜೆ ೭:೦೦",
        ta: "காலை 8:00 முதல் இரவு 7:00 வரை",
        te: "ఉదయం 8:00 నుండి సాయంత్రం 7:00 వరకు",
        bn: "সকাল ৮:০০ থেকে সন্ধ্যা ৭:০০",
      );
  String get defaultSunlightSpec => tr(
        en: "6+ hrs Direct Sun",
        mr: "६+ तास ऊन",
        hi: "6+ घंटे सीधी धूप",
        gu: "૬+ કલાક સીધો તડકો",
        kn: "೬+ ಗಂಟೆಗಳ ಬಿಸಿಲು",
        ta: "6+ மணி நேர நேரடி சூரிய ஒளி",
        te: "6+ గంటల ప్రత్యక్ష ఎండ",
        bn: "৬+ ঘন্টা সরাসরি রোদ",
      );
  String get defaultWateringSpec => tr(
        en: "Every 2 days",
        mr: "२ दिवसांनी",
        hi: "हर 2 दिन में",
        gu: "દર ૨ દિવસે",
        kn: "ಪ್ರತಿ ೨ ದಿನಗಳಿಗೊಮ್ಮೆ",
        ta: "2 நாட்களுக்கு ஒரு முறை",
        te: "ప్రతి 2 రోజులకు ఒకసారి",
        bn: "প্রতি ২ দিন পর",
      );
  String get defaultSizeSpec => "1 - 2 ft";
  String get defaultHumiditySpec => tr(
        en: "Moderate",
        mr: "साधारण",
        hi: "मध्यम",
        gu: "સાધારણ",
        kn: "ಮಧ್ಯಮ",
        ta: "மிதமான",
        te: "మితమైన",
        bn: "মাঝারি",
      );

  String get biodata => tr(
        en: "Profile / Details",
        mr: "तपशील / प्रोफाइल",
        hi: "विवरण / प्रोफ़ाइल",
        gu: "વિગતો / પ્રોફાઇલ",
        kn: "ವಿವರಗಳು / ಪ್ರೊಫೈಲ್",
        ta: "விவரங்கள் / சுயவிவரம்",
        te: "వివరాలు / ప్రొఫైల్",
        bn: "বিবরণ / প্রোফাইল",
      );
  String get changeLanguage => tr(
        en: "Change Language",
        mr: "भाषा बदला",
        hi: "भाषा बदलें",
        gu: "ભાષા બદલો",
        kn: "ಭಾಷೆ ಬದಲಾಯಿಸಿ",
        ta: "மொழியை மாற்றவும்",
        te: "భాషను మార్చండి",
        bn: "ভাষা পরিবর্তন করুন",
      );
  String get selectLanguageTitle => tr(
        en: "Select Your Language",
        mr: "आपली भाषा निवडा",
        hi: "अपनी भाषा चुनें",
        gu: "તમારી ભાષા પસંદ કરો",
        kn: "ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ",
        ta: "உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்",
        te: "మీ భాషను ఎంచుకోండి",
        bn: "আপনার ভাষা নির্বাচন করুন",
      );
  String get selectLanguageSubtitle => tr(
        en: "Choose your preferred language for Tree Bazaar",
        mr: "Tree Bazaar वापरण्यासाठी तुमची पसंतीची भाषा निवडा",
        hi: "Tree Bazaar के लिए अपनी पसंदीदा भाषा चुनें",
        gu: "Tree Bazaar માટે તમારી પસંદગીની ભાષા પસંદ કરો",
        kn: "Tree Bazaar ಗಾಗಿ ನಿಮ್ಮ ಆದ್ಯತೆಯ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ",
        ta: "Tree Bazaar க்கான உங்கள் விருப்ப மொழியைத் தேர்ந்தெடுக்கவும்",
        te: "Tree Bazaar కోసం మీ ప్రాధాన్యత భాషను ఎంచుకోండి",
        bn: "Tree Bazaar এর জন্য আপনার পছন্দের ভাষা নির্বাচন করুন",
      );
  String get continueBtn => tr(
        en: "Continue ➔",
        mr: "पुढे जा ➔",
        hi: "आगे बढ़ें ➔",
        gu: "આગળ વધો ➔",
        kn: "ಮುಂದುವರಿಯಿರಿ ➔",
        ta: "தொடரவும் ➔",
        te: "కొనసాగించండి ➔",
        bn: "এগিয়ে যান ➔",
      );
  String get logout => tr(
        en: "Log out",
        mr: "लॉगआउट करा",
        hi: "लॉग आउट करें",
        gu: "લૉગ આઉટ કરો",
        kn: "ಲಾಗ್ ಔಟ್",
        ta: "வெளியேறு",
        te: "లాగ్ అవుట్",
        bn: "লগ আউট",
      );
  String loggedIn(String name) => tr(
        en: "Logged in: $name",
        mr: "लॉगिन: $name",
        hi: "लॉग इन: $name",
        gu: "લૉગ ઇન: $name",
        kn: "ಲಾಗಿನ್: $name",
        ta: "உள்நுழைந்துள்ளீர்கள்: $name",
        te: "లాగిన్ అయ్యారు: $name",
        bn: "লগ ইন: $name",
      );
  String reviewsCount(int count) => tr(
        en: "$count Reviews",
        mr: "$count अभिप्राय",
        hi: "$count समीक्षाएँ",
        gu: "$count સમીક્ષાઓ",
        kn: "$count ವಿಮರ್ಶೆಗಳು",
        ta: "$count மதிப்புரைகள்",
        te: "$count సమీక్షలు",
        bn: "$count টি পর্যালোচনা",
      );
  String get pendingReview => tr(
        en: "Pending Review",
        mr: "पडताळणी प्रलंबित",
        hi: "समीक्षा लंबित",
        gu: "ચકાસણી બાકી",
        kn: "ಪರಿಶೀಲನೆ ಬಾಕಿ ಇದೆ",
        ta: "சரிபார்ப்பு நிலுவையில் உள்ளது",
        te: "సమీక్ష పెండింగ్‌లో ఉంది",
        bn: "পর্যালোচনা মুলতুবি",
      );
}
