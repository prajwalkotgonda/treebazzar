import 'app_strings.dart';

class PlantTranslationEntry {
  final String mr;
  final String en;
  final String hi;
  final String gu;
  final String kn;
  final String ta;
  final String? te;
  final String? bn;
  final String? scientific;
  final List<String> aliases;

  const PlantTranslationEntry({
    required this.mr,
    required this.en,
    required this.hi,
    required this.gu,
    required this.kn,
    required this.ta,
    this.te,
    this.bn,
    this.scientific,
    required this.aliases,
  });

  String getFor(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.mr:
        return mr;
      case AppLanguage.en:
        return en;
      case AppLanguage.hi:
        return hi.isNotEmpty ? hi : mr;
      case AppLanguage.gu:
        return gu.isNotEmpty ? gu : mr;
      case AppLanguage.kn:
        return kn.isNotEmpty ? kn : en;
      case AppLanguage.ta:
        return ta.isNotEmpty ? ta : en;
      case AppLanguage.te:
        return (te != null && te!.isNotEmpty) ? te! : en;
      case AppLanguage.bn:
        return (bn != null && bn!.isNotEmpty) ? bn! : hi;
    }
  }
}

class PlantTranslationHelper {
  static const List<PlantTranslationEntry> entries = [
    // 0. Major Categories & Nursery Essentials
    PlantTranslationEntry(
      mr: "फुलझाडे",
      en: "Flowering Plants",
      hi: "फूलों के पौधे",
      gu: "ફૂલના છોડ",
      kn: "ಹೂವಿನ ಗಿಡಗಳು",
      ta: "பூச்செடிகள்",
      aliases: [
        "फुलझाडे", "फुलझाड", "फूलझाडे", "फूल झाडे", "फुल झाडे", "फूल", "फुले", "फुल",
        "flowering plants", "flower plants", "flower plant", "flowering plant", "flowers", "flower",
        "फूलों के पौधे", "फूल पौधे", "ફૂલના છોડ", "ಹೂವಿನ ಗಿಡಗಳು", "பூச்செடிகள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "फळझाडे",
      en: "Fruit Plants",
      hi: "फलदार पौधे",
      gu: "ફળના છોડ",
      kn: "ಹಣ್ಣಿನ ಗಿಡಗಳು",
      ta: "பழச்செடிகள்",
      aliases: [
        "फळझाडे", "फळझाड", "फळ झाडे", "फळ झाड", "फळे", "फळ",
        "fruit plants", "fruit plant", "fruit trees", "fruit tree", "fruits", "fruit",
        "फलदार पौधे", "फल पौधे", "ફળના છોડ", "ફળના ઝાડ", "ಹಣ್ಣಿನ ಗಿಡಗಳು", "பழச்செடிகள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "शोभेची झाडे",
      en: "Ornamental Plants",
      hi: "शोभादार पौधे",
      gu: "સુશોભન છોડ",
      kn: "ಅಲಂಕಾರಿಕ ಗಿಡಗಳು",
      ta: "அலங்கார செடிகள்",
      aliases: [
        "शोभेची झाडे", "शोभेची रोपे", "शोभेची", "शोभिवंत झाडे",
        "ornamental plants", "ornamental plant", "decorative plants", "decorative plant", "ornamental",
        "शोभादार पौधे", "સુશોભન છોડ", "ಅಲಂಕಾರಿಕ ಗಿಡಗಳು", "அலங்கார செடிகள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "इनडोअर झाडे",
      en: "Indoor Plants",
      hi: "इनडोर पौधे",
      gu: "ઇન્ડોર છોડ",
      kn: "ಇಂಡೋರ್ ಗಿಡಗಳು",
      ta: "உட்புற தாவரங்கள்",
      aliases: [
        "इनडोअर झाडे", "इनडोअर रोपे", "इनडोअर", "इन्डोअर झाडे", "इन्डोअर",
        "indoor plants", "indoor plant", "indoor",
        "इनडोर पौधे", "ઇન્ડોર છોડ", "ಇಂಡೋರ್ ಗಿಡಗಳು", "உட்புற தாவரங்கள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "आउटडोअर झाडे",
      en: "Outdoor Plants",
      hi: "आउटडोर पौधे",
      gu: "આઉટડોર છોડ",
      kn: "ಹೊರಾಂಗಣ ಗಿಡಗಳು",
      ta: "வெளிப்புற தாவரங்கள்",
      aliases: [
        "आउटडोअर झाडे", "आउटडोअर रोपे", "आउटडोअर", "आऊटडोअर",
        "outdoor plants", "outdoor plant", "outdoor",
        "आउटडोर पौधे", "આઉટડોર છોડ", "ಹೊರಾಂಗಣ ಗಿಡಗಳು", "வெளிப்புற தாவரங்கள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "औषधी वनस्पती",
      en: "Medicinal Plants",
      hi: "औषधीय पौधे",
      gu: "ઔષધીય વનસ્પતિ",
      kn: "ಔಷಧೀಯ ಸಸ್ಯಗಳು",
      ta: "மூலிகை செடிகள்",
      aliases: [
        "औषधी वनस्पती", "औषधी झाडे", "औषधी रोपे", "औषधी",
        "medicinal plants", "medicinal plant", "herbal plants", "ayurvedic plants",
        "औषधीय पौधे", "ઔષધીય વનસ્પતિ", "ಔಷಧೀಯ ಸಸ್ಯಗಳು", "மூலிகை செடிகள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "कलमे",
      en: "Grafted Plants",
      hi: "कलमी पौधे",
      gu: "કલમી છોડ",
      kn: "ಕಸಿ ಗಿಡಗಳು",
      ta: "ஒட்டுக்கன்றுகள்",
      aliases: [
        "कलमे", "कलम", "कलमी", "कलमी रोपे", "कलमी झाडे",
        "grafts", "graft", "grafted", "grafted plants", "grafted plant",
        "कलमी पौधे", "कलमें", "કલમી છોડ", "ಕಸಿ ಗಿಡಗಳು", "ஒட்டுக்கன்றுகள்"
      ],
    ),
    PlantTranslationEntry(
      mr: "टिश्युकल्चर वनस्पती",
      en: "Tissue Culture Plants",
      hi: "टिशू कल्चर पौधे",
      gu: "ટીશ્યુ કલ્ચર છોડ",
      kn: "ಟಿಶ್ಯೂ ಕಲ್ಚರ್ ಸಸ್ಯಗಳು",
      ta: "திசு வளர்ப்பு செடிகள்",
      aliases: [
        "टिश्युकल्चर वनस्पती", "टिश्युकल्चर रोपे", "टिश्युकल्चर", "टिशू कल्चर",
        "tissue culture plants", "tissue culture", "tissue culture plant"
      ],
    ),
    PlantTranslationEntry(
      mr: "कोकोपीट ब्लॉक",
      en: "Cocopeat Block",
      hi: "कोकोपीट ब्लॉक",
      gu: "કોકોપીટ બ્લોક",
      kn: "ಕೊಕೊಪೀಟ್ ಬ್ಲಾಕ್",
      ta: "கொக்கோபீட் பிளாக்",
      aliases: ["कोकोपीट ब्लॉक", "कोकोपीट", "cocopeat block", "cocopeat", "coco peat"],
    ),
    PlantTranslationEntry(
      mr: "बियाणे व खते",
      en: "Seeds & Fertilizers",
      hi: "बीज और खाद",
      gu: "બીજ અને ખાતર",
      kn: "ಬೀಜಗಳು ಮತ್ತು ಗೊಬ್ಬರ",
      ta: "விதைகள் மற்றும் உரங்கள்",
      aliases: [
        "बियाणे व खते", "बियाणे", "खते", "seeds & fertilizers", "seeds", "fertilizers",
        "बीज और खाद", "બીજ અને ખાતર"
      ],
    ),
    PlantTranslationEntry(
      mr: "नर्सरी ट्रे",
      en: "Nursery Trays",
      hi: "नर्सरी ट्रे",
      gu: "નર્સરી ટ્રે",
      kn: "ನರ್ಸರಿ ಟ್ರೇಗಳು",
      ta: "நர்சரி தட்டுகள்",
      aliases: ["नर्सरी ट्रे", "ट्रे", "प्रोट्रे", "प्रो ट्रे", "nursery trays", "pro tray", "seedling tray"],
    ),
    PlantTranslationEntry(
      mr: "नर्सरी मशिनरी",
      en: "Nursery Machinery",
      hi: "नर्सरी मशीनरी",
      gu: "નર્સરી મશીનરી",
      kn: "ನರ್ಸರಿ ಯಂತ್ರೋಪಕರಣ",
      ta: "நர்சரி இயந்திரங்கள்",
      aliases: ["नर्सरी मशिनरी", "मशिनरी", "उपकरणे", "nursery machinery", "machinery", "equipment"],
    ),
    PlantTranslationEntry(
      mr: "माती व पाणी परीक्षण",
      en: "Soil & Water Testing",
      hi: "मिट्टी और जल परीक्षण",
      gu: "માટી અને પાણી પરીક્ષણ",
      kn: "ಮಣ್ಣು ಮತ್ತು ನೀರು ಪರೀಕ್ಷೆ",
      ta: "மண் மற்றும் நீர் பரிசோதனை",
      aliases: [
        "माती व पाणी परीक्षण", "माती परीक्षण", "पाणी परीक्षण",
        "soil & water testing", "soil testing", "water testing"
      ],
    ),

    // 1. Rose
    PlantTranslationEntry(
      mr: "गुलाब",
      en: "Rose",
      hi: "गुलाब",
      gu: "ગુલાબ",
      kn: "ಗುಲಾಬಿ",
      ta: "ரோஜா",
      te: "గులాబీ",
      bn: "গোলাপ",
      scientific: "Rosa indica",
      aliases: [
        "rose", "roses", "rosa", "rosa indica", "gulab", "gulaab", "roja", "gulabi",
        "गुलाब", "गुलाबाचे फूल", "गुलाबाचे रोप", "ગુલાબ", "ಗುಲಾಬಿ", "ரோஜா", "గులాబీ", "গোলাপ"
      ],
    ),

    // 2. Dutch Rose
    PlantTranslationEntry(
      mr: "डच गुलाब",
      en: "Dutch Rose",
      hi: "डच गुलाब",
      gu: "ડચ ગુલાબ",
      kn: "ಡಚ್ ಗುಲಾಬಿ",
      ta: "டச்சு ரோஜா",
      scientific: "Rosa hybrida 'Dutch'",
      aliases: ["dutch rose", "dutch gulab", "डच गुलाब"],
    ),

    // 3. Kashmiri Rose
    PlantTranslationEntry(
      mr: "काश्मिरी गुलाब",
      en: "Kashmiri Rose",
      hi: "कश्मीरी गुलाब",
      gu: "કાશ્મીરી ગુલાબ",
      kn: "ಕಾಶ್ಮೀರಿ ಗುಲಾಬಿ",
      ta: "காஷ்மீரி ரோஜா",
      scientific: "Rosa damascena",
      aliases: ["kashmiri rose", "kashmiri gulab", "काश्मिरी गुलाब", "कश्मीरी गुलाब"],
    ),

    // 4. Mango
    PlantTranslationEntry(
      mr: "आंबा",
      en: "Mango",
      hi: "आम",
      gu: "કેરી",
      kn: "ಮಾವು",
      ta: "மாம்பழம்",
      te: "మామిడి",
      bn: "আম",
      scientific: "Mangifera indica",
      aliases: [
        "mango", "mangoes", "mangifera", "amba", "aamba", "aam", "keri", "mavina",
        "mambazham", "mamidi", "आंबा", "आम", "કેરી", "ಮಾವು", "மாம்பழம்", "మామిడి", "আম"
      ],
    ),

    // 5. Kesar Mango
    PlantTranslationEntry(
      mr: "केशर आंबा",
      en: "Kesar Mango",
      hi: "केसर आम",
      gu: "કેસર કેરી",
      kn: "ಕೇಸರ್ ಮಾವು",
      ta: "கேசர் மாம்பழம்",
      scientific: "Mangifera indica 'Kesar'",
      aliases: ["kesar mango", "kesar", "keshar", "keshar amba", "kesar amba", "केशर आंबा", "केसर आम", "કેસર કેરી"],
    ),

    // 6. Alphonso Mango
    PlantTranslationEntry(
      mr: "हापूस आंबा",
      en: "Alphonso Mango",
      hi: "हापुस आम",
      gu: "હાફૂસ કેરી",
      kn: "ಆಲ್ಫೋನ್ಸೋ ಮಾವು",
      ta: "அல்போன்சா மாம்பழம்",
      scientific: "Mangifera indica 'Alphonso'",
      aliases: ["alphonso mango", "alphonso", "hapus", "haapus", "हापूस", "हापूस आंबा", "हापुस आम", "હાફૂસ કેરી"],
    ),

    // 7. Guava / Peru
    PlantTranslationEntry(
      mr: "पेरू",
      en: "Guava",
      hi: "अमरूद",
      gu: "જામફળ",
      kn: "ಸೀಬೆಹಣ್ಣು",
      ta: "கொய்யா",
      te: "జామ",
      bn: "পেয়ারা",
      scientific: "Psidium guajava",
      aliases: [
        "guava", "guavas", "peru", "amrud", "amrood", "jamfal", "jamrukh", "seebe",
        "koyya", "jama", "peyara", "पेरू", "अमरूद", "જામફળ", "ಸೀಬೆ", "கொய்யா", "జామ", "পেয়ারা"
      ],
    ),

    // 8. Sardar Guava / Taiwan Pink
    PlantTranslationEntry(
      mr: "सरदार पेरू",
      en: "Sardar Guava",
      hi: "सरदार अमरूद",
      gu: "સરદાર જામફળ",
      kn: "ಸರ್ದಾರ್ ಸೀಬೆ",
      ta: "சர்தார் கொய்யா",
      scientific: "Psidium guajava 'L-49'",
      aliases: ["sardar guava", "sardar peru", "l49", "lucknow 49", "taiwan guava", "सरदार पेरू"],
    ),

    // 9. Pomegranate / Dalimb
    PlantTranslationEntry(
      mr: "डाळिंब",
      en: "Pomegranate",
      hi: "अनार",
      gu: "દાડમ",
      kn: "ದಾಳಿಂಬೆ",
      ta: "மாதுளை",
      te: "దానిమ్మ",
      bn: "বেদানা",
      scientific: "Punica granatum",
      aliases: [
        "pomegranate", "dalimb", "daalimb", "anar", "anaar", "dadam", "dalimbe",
        "madhulai", "mathulai", "danimma", "bedana", "डाळिंब", "अनार", "દાડમ", "ದಾಳಿಂಬೆ", "மாதுளை", "దానిమ్మ"
      ],
    ),

    // 10. Bhagwa Pomegranate
    PlantTranslationEntry(
      mr: "भगवा डाळिंब",
      en: "Bhagwa Pomegranate",
      hi: "भगवा अनार",
      gu: "ભગવા દાડમ",
      kn: "ಭಗವಾ ದಾಳಿಂಬೆ",
      ta: "பகவா மாதுளை",
      scientific: "Punica granatum 'Bhagwa'",
      aliases: ["bhagwa pomegranate", "bhagwa dalimb", "भगवा डाळिंब", "भगवा अनार"],
    ),

    // 11. Lemon / Limbu
    PlantTranslationEntry(
      mr: "लिंबू",
      en: "Lemon",
      hi: "नींबू",
      gu: "લીંબુ",
      kn: "ನಿಂಬೆ",
      ta: "எலுமிச்சை",
      te: "నిమ్మ",
      bn: "লেবু",
      scientific: "Citrus limon",
      aliases: [
        "lemon", "lime", "limbu", "nimbu", "neembu", "kagzi", "elamichai", "nimma",
        "lebu", "लिंबू", "नींबू", "લીંબુ", "ನಿಂಬೆ", "எலுமிச்சை", "నిమ్మ", "লেবু"
      ],
    ),

    // 12. Marigold / Zendu
    PlantTranslationEntry(
      mr: "झेंडू",
      en: "Marigold",
      hi: "गेंदा",
      gu: "ગલગોટો",
      kn: "ಚೆಂಡು ಹೂ",
      ta: "சாமந்தி",
      te: "బంతి పువ్వు",
      bn: "গাঁদা",
      scientific: "Tagetes erecta",
      aliases: [
        "marigold", "zendu", "jhendu", "zhendu", "genda", "gainda", "galgoto",
        "chendu", "samandhi", "banthi", "झेंडू", "गेंदा", "ગલગોટો", "ಚೆಂಡು ಹೂ", "சாமந்தி"
      ],
    ),

    // 13. Jasmine / Mogra
    PlantTranslationEntry(
      mr: "मोगरा",
      en: "Mogra (Jasmine)",
      hi: "मोगरा",
      gu: "મોગરો",
      kn: "ಮಲ್ಲಿಗೆ",
      ta: "மல்லிகை",
      te: "మల్లెపువ్వు",
      bn: "বেলি ফুল",
      scientific: "Jasminum sambac",
      aliases: [
        "jasmine", "mogra", "chameli", "bela", "mallige", "malligai", "malle", "beli",
        "मोगरा", "चमेली", "મોગરો", "ಮಲ್ಲಿಗೆ", "மல்லிகை"
      ],
    ),

    // 14. Hibiscus / Jaswand
    PlantTranslationEntry(
      mr: "जास्वंद",
      en: "Hibiscus",
      hi: "गुड़हल",
      gu: "જાસૂદ",
      kn: "ದಾಸವಾಳ",
      ta: "செம்பருத்தி",
      te: "మందార",
      bn: "জবা",
      scientific: "Hibiscus rosa-sinensis",
      aliases: [
        "hibiscus", "jaswand", "jasvand", "gudhal", "gurhal", "jasud", "dasavala",
        "sembaruthi", "mandara", "joba", "जास्वंद", "गुड़हल", "જાસૂદ", "ದಾಸವಾಳ", "செம்பருத்தி"
      ],
    ),

    // 15. Champa / Plumeria
    PlantTranslationEntry(
      mr: "चाफा",
      en: "Champa (Plumeria)",
      hi: "चंपा",
      gu: "ચંપો",
      kn: "ಸಂಪಿಗೆ",
      ta: "செண்பகம்",
      te: "సంపెంగ",
      bn: "চাঁপা",
      scientific: "Plumeria rubra",
      aliases: ["champa", "chafa", "plumeria", "sonchafa", "sampige", "senbagam", "चाफा", "चंपा", "સંપો", "ಸಂಪಿಗೆ", "செண்பகம்"],
    ),

    // 16. Chrysanthemum / Shevanti
    PlantTranslationEntry(
      mr: "शेवंती",
      en: "Chrysanthemum (Shevanti)",
      hi: "गुलदाउदी",
      gu: "શેવંતી",
      kn: "ಶೇವಂತಿಗೆ",
      ta: "செவ்வந்தி",
      te: "చామంతి",
      bn: "চন্দ্রমল্লিকা",
      scientific: "Chrysanthemum indicum",
      aliases: [
        "chrysanthemum", "shevanti", "shewanti", "guldaudi", "shevanthige",
        "sevvanthi", "chamanthi", "शेवंती", "गुलदाउदी", "શેવંતી", "ಶೇವಂತಿಗೆ", "செவ்வந்தி"
      ],
    ),

    // 17. Tulsi / Holy Basil
    PlantTranslationEntry(
      mr: "तुळस",
      en: "Holy Basil (Tulsi)",
      hi: "तुलसी",
      gu: "તુલસી",
      kn: "ತುಳಸಿ",
      ta: "துளசி",
      te: "తులసి",
      bn: "তুলসী",
      scientific: "Ocimum tenuiflorum",
      aliases: ["tulsi", "basil", "holy basil", "tulas", "thulasi", "तुळस", "तुलसी", "તુલસી", "ತುಳಸಿ", "துளசி"],
    ),

    // 18. Tomato
    PlantTranslationEntry(
      mr: "टोमॅटो",
      en: "Tomato",
      hi: "टमाटर",
      gu: "ટામેટા",
      kn: "ಟೊಮೆಟೊ",
      ta: "தக்காளி",
      te: "టమోటా",
      bn: "টমেটো",
      scientific: "Solanum lycopersicum",
      aliases: ["tomato", "tamatar", "tameta", "thakkali", "टोमॅटो", "टमाटर", "ટામેટા", "ಟೊಮೆಟೊ", "தக்காளி"],
    ),

    // 19. Chilli / Mirchi
    PlantTranslationEntry(
      mr: "मिरची",
      en: "Green Chilli",
      hi: "मिर्च",
      gu: "મરચું",
      kn: "ಮೆಣಸಿನಕಾಯಿ",
      ta: "மிளகாய்",
      te: "మిరపకాయ",
      bn: "মরিচ",
      scientific: "Capsicum annuum",
      aliases: [
        "chilli", "chili", "mirchi", "mirch", "marchu", "menasinakayi", "milagai",
        "mirapakaya", "morich", "मिरची", "मिर्च", "મરચું", "ಮೆಣಸಿನಕಾಯಿ", "மிளகாய்"
      ],
    ),

    // 20. Brinjal / Eggplant
    PlantTranslationEntry(
      mr: "वांगी",
      en: "Brinjal (Eggplant)",
      hi: "बैंगन",
      gu: "રીંગણ",
      kn: "ಬದನೆಕಾಯಿ",
      ta: "கத்தரிக்காய்",
      te: "వంకాయ",
      bn: "বেগুন",
      scientific: "Solanum melongena",
      aliases: [
        "brinjal", "eggplant", "aubergine", "vangi", "baingan", "ringan", "badanekayi",
        "kathirikai", "vankaya", "begun", "वांगी", "बैंगन", "રીંગણ", "ಬದನೆಕಾಯಿ", "கத்தரிக்காய்"
      ],
    ),

    // 21. Onion / Kanda
    PlantTranslationEntry(
      mr: "कांदा",
      en: "Onion",
      hi: "प्याज",
      gu: "ડુંગળી",
      kn: "ಈರುಳ್ಳಿ",
      ta: "வெங்காயம்",
      te: "ఉల్లిపాయ",
      bn: "পেঁয়াজ",
      scientific: "Allium cepa",
      aliases: [
        "onion", "kanda", "pyaz", "dungli", "eerulli", "vengayam", "ullipaya",
        "peyaj", "कांदा", "प्याज", "ડુંગળી", "ಈರುಳ್ಳಿ", "வெங்காயம்"
      ],
    ),

    // 21b. Cabbage / Kobi
    PlantTranslationEntry(
      mr: "कोबी",
      en: "Cabbage",
      hi: "पत्ता गोभी",
      gu: "કોબીજ",
      kn: "ಎಲೆಕೋಸು",
      ta: "முட்டைகோஸ்",
      te: "క్యాబేజీ",
      bn: "বাঁধাকপি",
      scientific: "Brassica oleracea var. capitata",
      aliases: [
        "kobi", "cabbage", "gobhi", "patta gobhi", "patta kobi", "pankobi", "kobij",
        "elekosu", "muttaikose", "bandhakopi", "कोबी", "पत्ता कोबी", "पानकोबी",
        "पत्ता गोभी", "बंद गोभी", "કોબીજ", "કોબી", "ಎಲೆಕೋಸು", "முட்டைகோஸ்",
        "క్యాబేజీ", "বাঁধাকপি"
      ],
    ),

    // 21c. Cauliflower / Phulkobi
    PlantTranslationEntry(
      mr: "फ्लॉवर (फुलकोबी)",
      en: "Cauliflower",
      hi: "फूलगोभी",
      gu: "ફ્લાવર (ફૂલકોબી)",
      kn: "ಹೂಕೋಸು",
      ta: "காலிஃபிளவர்",
      te: "కాలిఫ్లవర్",
      bn: "ফুলকপি",
      scientific: "Brassica oleracea var. botrytis",
      aliases: [
        "cauliflower", "fulkobi", "phulkobi", "fulgobi", "phoolgobhi", "phool gobhi",
        "gobi", "फ्लॉवर", "फुलकोबी", "फूलगोभी", "ફ્લાવર", "ફૂલકોબી", "ಹೂಕೋಸು",
        "காலிஃபிளவர்", "కాలిఫ్లవర్", "ফুলকপি"
      ],
    ),

    // 21d. Lady Finger / Okra / Bhendi
    PlantTranslationEntry(
      mr: "भेंडी",
      en: "Lady Finger (Okra)",
      hi: "भिंडी",
      gu: "ભીંડા",
      kn: "ಬೆಂಡೆಕಾಯಿ",
      ta: "வெண்டைக்காய்",
      te: "బెండకాయ",
      bn: "ঢেঁড়স",
      scientific: "Abelmoschus esculentus",
      aliases: [
        "bhendi", "bhindi", "okra", "lady finger", "ladyfinger", "ladies finger",
        "bendekayi", "vendaikkai", "bendakaya", "dherosh", "भेंडी", "भिंडी",
        "ભીંડા", "ಬೆಂಡೆಕಾಯಿ", "வெண்டைக்காய்", "బెండకాయ", "ঢেঁড়স"
      ],
    ),

    // 21e. Potato / Batata
    PlantTranslationEntry(
      mr: "बटाटा",
      en: "Potato",
      hi: "आलू",
      gu: "બટાકા",
      kn: "ಆಲೂಗಡ್ಡೆ",
      ta: "உருளைக்கிழங்கு",
      te: "బంగాళాదుంప",
      bn: "আলু",
      scientific: "Solanum tuberosum",
      aliases: [
        "batata", "potato", "aloo", "alu", "bataka", "alugadde", "urulaikizhangu",
        "bangaladumpa", "बटाटा", "आलू", "બટાકા", "ಆಲೂಗಡ್ಡೆ", "உருளைக்கிழங்கு",
        "బంగాళాదుంప", "আলু"
      ],
    ),

    // 21f. Capsicum / Shimla Mirch
    PlantTranslationEntry(
      mr: "ढोबळी मिरची",
      en: "Capsicum (Bell Pepper)",
      hi: "शिमला मिर्च",
      gu: "કેપ્સિકમ (સિમલા મરચું)",
      kn: "ದೊಡ್ಡ ಮೆಣಸಿನಕಾಯಿ",
      ta: "குடைமிளகாய்",
      te: "క్యాప్సికం",
      bn: "ক্যাপসিকাম",
      scientific: "Capsicum annuum",
      aliases: [
        "capsicum", "bell pepper", "shimla mirch", "shimla mirchi", "dhobali mirchi",
        "dhobli mirchi", "simla mirchi", "kudaimilagai", "ढोबळी मिरची", "सिमला मिरची",
        "शिमला मिर्च", "કેપ્સિકમ", "સિમલા મરચું", "ದೊಡ್ಡ ಮೆಣಸಿನಕಾಯಿ", "குடைமிளகாய்",
        "క్యాప్సికం", "ক্যাপসিকাম"
      ],
    ),

    // 21g. Bottle Gourd / Dudhi
    PlantTranslationEntry(
      mr: "दुधी भोपळा",
      en: "Bottle Gourd",
      hi: "लौकी",
      gu: "દૂધી",
      kn: "ಸೋರೆಕಾಯಿ",
      ta: "சுரைக்காய்",
      te: "సొరకాయ",
      bn: "লাউ",
      scientific: "Lagenaria siceraria",
      aliases: [
        "dudhi", "dudhi bhopla", "bottle gourd", "lauki", "ghiya", "sorakaya",
        "sorekayi", "suraikkai", "lau", "दुधी", "दुधी भोपळा", "लौकी", "દૂધી",
        "ಸೋರೆಕಾಯಿ", "சுரைக்காய்", "సొరకాయ", "লাউ"
      ],
    ),

    // 21h. Bitter Gourd / Karle
    PlantTranslationEntry(
      mr: "कारले",
      en: "Bitter Gourd",
      hi: "करेला",
      gu: "કારેલા",
      kn: "ಹಾಗಲಕಾಯಿ",
      ta: "பாகற்காய்",
      te: "కాకరకాయ",
      bn: "করলা",
      scientific: "Momordica charantia",
      aliases: [
        "karle", "karli", "bitter gourd", "karela", "hagalakayi", "pavakkai",
        "kakarakaya", "korola", "कारले", "कारली", "करेला", "કારેલા", "ಹಾಗಲಕಾಯಿ",
        "பாகற்காய்", "కాకరకాయ", "করলা"
      ],
    ),

    // 21i. Cucumber / Kakdi
    PlantTranslationEntry(
      mr: "काकडी",
      en: "Cucumber",
      hi: "खीरा",
      gu: "કાકડી",
      kn: "ಸೌತೆಕಾಯಿ",
      ta: "வெள்ளரிக்காய்",
      te: "దోసకాయ",
      bn: "শসা",
      scientific: "Cucumis sativus",
      aliases: [
        "kakdi", "kakadi", "cucumber", "khira", "kheera", "soutekayi",
        "vellarikkai", "dosakaya", "shosha", "काकडी", "खीरा", "કાકડી",
        "ಸೌತೆಕಾಯಿ", "வெள்ளரிக்காய்", "దోసకాయ", "শসা"
      ],
    ),

    // 21j. Spinach / Palak
    PlantTranslationEntry(
      mr: "पालक",
      en: "Spinach",
      hi: "पालक",
      gu: "પાલક",
      kn: "ಪಾಲಕ್",
      ta: "பாலக் கீரை",
      te: "పాలకూర",
      bn: "পালং শাক",
      scientific: "Spinacia oleracea",
      aliases: [
        "palak", "spinach", "palakura", "palong shak", "पालक", "પાલક",
        "ಪಾಲಕ್", "பாலக் கீரை", "పాలకూర", "পালং শাক"
      ],
    ),

    // 21k. Fenugreek / Methi
    PlantTranslationEntry(
      mr: "मेथी",
      en: "Fenugreek",
      hi: "मेथी",
      gu: "મેથી",
      kn: "ಮೆಂತ್ಯ",
      ta: "வெந்தயம்",
      te: "మెంతి కూర",
      bn: "মেথি শাক",
      scientific: "Trigonella foenum-graecum",
      aliases: [
        "methi", "fenugreek", "menthya", "vendayam", "menthi", "मेथी",
        "મેથી", "ಮೆಂತ್ಯ", "வெந்தயம்", "మెంతి కూర", "মেথি শাক"
      ],
    ),

    // 21l. Coriander / Kothimbir
    PlantTranslationEntry(
      mr: "कोथिंबीर",
      en: "Coriander",
      hi: "धनिया",
      gu: "કોથમીર",
      kn: "ಕೊತ್ತಂಬರಿ",
      ta: "கொத்தமல்லி",
      te: "కొత్తిమీర",
      bn: "ধনেপাতা",
      scientific: "Coriandrum sativum",
      aliases: [
        "kothimbir", "coriander", "dhaniya", "dhania", "kothamir", "kothambari",
        "kothamalli", "kothimeera", "dhonepata", "कोथिंबीर", "धनिया", "કોથમીર",
        "ಕೊತ್ತಂಬರಿ", "கொத்தமல்லி", "కొత్తిమీర", "ধনেপাতা"
      ],
    ),

    // 22. Coconut / Naral
    PlantTranslationEntry(
      mr: "नारळ",
      en: "Coconut",
      hi: "नारियल",
      gu: "નાળિયેર",
      kn: "ತೆಂಗಿನಕಾಯಿ",
      ta: "தேங்காய்",
      te: "కొబ్బరికాయ",
      bn: "নারকেল",
      scientific: "Cocos nucifera",
      aliases: [
        "coconut", "naral", "nariyal", "naliyer", "tengu", "thengai", "kobbari",
        "narkel", "नारळ", "नारियल", "નાળિયેર", "ತೆಂಗಿನಕಾಯಿ", "தேங்காய்"
      ],
    ),

    // 23. Chikoo / Sapota
    PlantTranslationEntry(
      mr: "चिकू",
      en: "Chikoo (Sapota)",
      hi: "चीकू",
      gu: "ચીકુ",
      kn: "ಚಿಕ್ಕು",
      ta: "சப்போட்டா",
      te: "సపోటా",
      bn: "সফেদা",
      scientific: "Manilkara zapota",
      aliases: ["chikoo", "chiku", "sapota", "sapodilla", "sappota", "sofeda", "चिकू", "चीकू", "ચીકુ", "ಚಿಕ್ಕು", "சப்போட்டா"],
    ),

    // 24. Custard Apple / Sitafal
    PlantTranslationEntry(
      mr: "सीताफळ",
      en: "Custard Apple",
      hi: "शरीफा / सीताफल",
      gu: "સીતાફળ",
      kn: "ಸೀತಾಫಲ",
      ta: "சீதாப்பழம்",
      te: "సీతాఫలం",
      bn: "আতা",
      scientific: "Annona squamosa",
      aliases: ["custard apple", "sitafal", "sitaphal", "sharifa", "seethapazham", "सीताफळ", "सीताफल", "शरीफा", "સીતાફળ", "ಸೀತಾಫಲ", "சீதாப்பழம்"],
    ),

    // 25. Fig / Anjeer
    PlantTranslationEntry(
      mr: "अंजीर",
      en: "Fig",
      hi: "अंजीर",
      gu: "અંજીર",
      kn: "ಅಂಜೂರ",
      ta: "அத்திப்பழம்",
      te: "అంజీర",
      bn: "ডুমুর",
      scientific: "Ficus carica",
      aliases: ["fig", "anjeer", "anjir", "anjoora", "athipazham", "अंजीर", "અંજીર", "ಅಂಜೂರ", "அத்திப்பழம்"],
    ),

    // 26. Drumstick / Shevga
    PlantTranslationEntry(
      mr: "शेवगा",
      en: "Drumstick (Moringa)",
      hi: "सहजन",
      gu: "સરગવો",
      kn: "ನುಗ್ಗೆಕಾಯಿ",
      ta: "முருங்கை",
      te: "మునగకాయ",
      bn: "সজনে",
      scientific: "Moringa oleifera",
      aliases: ["drumstick", "moringa", "shevga", "sahjan", "sehjan", "saragvo", "nuggekayi", "murungai", "शेवगा", "सहजन", "સરગવો", "ನುಗ್ಗೆಕಾಯಿ", "முருங்கை"],
    ),

    // 27. Sweet Lime / Mosambi
    PlantTranslationEntry(
      mr: "मोसंबी",
      en: "Sweet Lime (Mosambi)",
      hi: "मौसमी",
      gu: "મોસંબી",
      kn: "ಮೋಸಂಬಿ",
      ta: "சாத்துக்குடி",
      te: "బత్తాయి",
      bn: "মৌসাম্বি",
      scientific: "Citrus limetta",
      aliases: ["mosambi", "mousambi", "mausami", "sweet lime", "sathukudi", "मोसंबी", "मौसमी", "મોસંબી", "ಮೋಸಂಬಿ", "சாத்துக்குடி"],
    ),

    // 28. Orange / Santra
    PlantTranslationEntry(
      mr: "संत्रा",
      en: "Orange",
      hi: "संतरा",
      gu: "સંતરા",
      kn: "ಕಿತ್ತಳೆ",
      ta: "ஆரஞ்சு",
      te: "నారింజ",
      bn: "কমলা",
      scientific: "Citrus sinensis",
      aliases: ["orange", "santra", "kittale", "orangeu", "narinja", "संत्रा", "संतरा", "સંતરા", "ಕಿತ್ತಳೆ", "ஆரஞ்சு"],
    ),

    // 29. Amla / Gooseberry
    PlantTranslationEntry(
      mr: "आवळा",
      en: "Amla (Gooseberry)",
      hi: "आंवला",
      gu: "આંબળા",
      kn: "ನೆಲ್ಲಿಕಾಯಿ",
      ta: "நெல்லிக்காய்",
      te: "ఉసిరికాయ",
      bn: "আমলকী",
      scientific: "Phyllanthus emblica",
      aliases: ["amla", "avla", "aawla", "nellikayi", "nellikkai", "usiri", "आवळा", "आंवला", "આંબળા", "ನೆಲ್ಲಿಕಾಯಿ", "நெல்லிக்காய்"],
    ),

    // 30. Jamun
    PlantTranslationEntry(
      mr: "जांभूळ",
      en: "Jamun (Black Plum)",
      hi: "जामुन",
      gu: "જાંબુ",
      kn: "ನೇರಳೆ ಹಣ್ಣು",
      ta: "நாகப்பழம்",
      te: "నేరేడు",
      bn: "জাম",
      scientific: "Syzygium cumini",
      aliases: ["jamun", "jambhul", "jambu", "nerale", "nagapazham", "neredu", "जांभूळ", "जामुन", "જાંબુ", "ನೇರಳೆ ಹಣ್ಣು", "நாகப்பழம்"],
    ),

    // 31. Papaya / Papai
    PlantTranslationEntry(
      mr: "पपई",
      en: "Papaya",
      hi: "पपीता",
      gu: "પપૈયું",
      kn: "ಪಪ್ಪಾಯಿ",
      ta: "பப்பாளி",
      te: "బొప్పాయి",
      bn: "পেঁপে",
      scientific: "Carica papaya",
      aliases: ["papaya", "papai", "papita", "papaiyu", "pappayi", "pappali", "पपई", "पपीता", "પપૈયું", "ಪಪ್ಪಾಯಿ", "பப்பாளி"],
    ),

    // 32. Aloe Vera / Korfad
    PlantTranslationEntry(
      mr: "कोरफड",
      en: "Aloe Vera",
      hi: "एलोवेरा",
      gu: "એલોવેરા",
      kn: "ಅಲೋವೆರಾ",
      ta: "கற்றாழை",
      te: "కలబంద",
      bn: "ঘৃতকুমারী",
      scientific: "Aloe barbadensis miller",
      aliases: ["aloe vera", "aloe", "korfad", "ghritkumari", "katralai", "kalabanda", "कोरफड", "एलोवेरा", "એલોવેરા", "ಅಲೋವೆರಾ", "கற்றாழை"],
    ),

    // 33. Neem / Kadulimb
    PlantTranslationEntry(
      mr: "कडुलिंब",
      en: "Neem Tree",
      hi: "नीम",
      gu: "લીમડો",
      kn: "ಬೇವಿನ ಮರ",
      ta: "வேப்ப மரம்",
      te: "వేప చెట్టు",
      bn: "নিম গাছ",
      scientific: "Azadirachta indica",
      aliases: ["neem", "kadulimb", "limdo", "bevu", "veppamaram", "vepa", "कडुलिंब", "नीम", "લીમડો", "ಬೇವಿನ ಮರ", "வேப்ப மரம்"],
    ),

    // 34. Bamboo / Bambu
    PlantTranslationEntry(
      mr: "बांबू",
      en: "Bamboo",
      hi: "बांस",
      gu: "વાંસ",
      kn: "ಬಿದಿರು",
      ta: "மூங்கில்",
      te: "వెదురు",
      bn: "বাঁশ",
      scientific: "Bambusa vulgaris",
      aliases: ["bamboo", "bambu", "baans", "vaans", "bidiru", "moongil", "veduru", "बांबू", "बांस", "વાંસ", "ಬಿದಿರು", "மூங்கில்"],
    ),

    // 35. Teak Wood / Sagwan
    PlantTranslationEntry(
      mr: "सागवान",
      en: "Teak Wood",
      hi: "सागौन",
      gu: "સાગ",
      kn: "ತೇಗ",
      ta: "தேக்கு",
      te: "టేకు",
      bn: "সেগুন",
      scientific: "Tectona grandis",
      aliases: ["teak", "sagwan", "saag", "sagaun", "tega", "thekku", "teku", "सागवान", "साग", "सागौन", "સાગ", "ತೇಗ", "தேக்கு"],
    ),

    // 36. Sandalwood / Chandan
    PlantTranslationEntry(
      mr: "चंदन",
      en: "Sandalwood",
      hi: "चंदन",
      gu: "ચંદન",
      kn: "ಶ್ರೀಗಂಧ",
      ta: "சந்தனம்",
      te: "చందనం",
      bn: "চন্দন",
      scientific: "Santalum album",
      aliases: ["sandalwood", "chandan", "shrigandha", "chandanam", "चंदन", "ચંદન", "ಶ್ರೀಗಂಧ", "சந்தனம்"],
    ),

    // 37. Areca Palm
    PlantTranslationEntry(
      mr: "अरेका पाम",
      en: "Areca Palm",
      hi: "अरेका पाम",
      gu: "અરેકા પામ",
      kn: "ಅರೆಕಾ ಪಾಮ್",
      ta: "அரேகா பாம்",
      scientific: "Dypsis lutescens",
      aliases: ["areca palm", "areca", "palm", "अरेका पाम", "पाम", "અરેકા પામ", "ಅರೆಕಾ ಪಾಮ್", "அரேகா பாம்"],
    ),

    // 38. Snake Plant
    PlantTranslationEntry(
      mr: "स्नेक प्लांट",
      en: "Snake Plant",
      hi: "स्नेक प्लांट",
      gu: "સ્નેક પ્લાન્ટ",
      kn: "ಸ್ನೇಕ್ ಪ್ಲಾಂಟ್",
      ta: "ஸ்நேக் பிளாண்ட்",
      scientific: "Dracaena trifasciata",
      aliases: ["snake plant", "sansevieria", "mother in law tongue", "स्नेक प्लांट", "સ્નેક પ્લાન્ટ", "ಸ್ನೇಕ್ ಪ್ಲಾಂಟ್", "ஸ்நேக் பிளாண்ட்"],
    ),

    // 39. Money Plant
    PlantTranslationEntry(
      mr: "मनी प्लांट",
      en: "Money Plant",
      hi: "मनी प्लांट",
      gu: "મની પ્લાન્ટ",
      kn: "ಮನಿ ಪ್ಲಾಂಟ್",
      ta: "மணி பிளாண்ட்",
      scientific: "Epipremnum aureum",
      aliases: ["money plant", "pothos", "मनी प्लांट", "મની પ્લાન્ટ", "ಮನಿ ಪ್ಲಾಂಟ್", "மணி பிளாண்ட்"],
    ),

    // 40. Rubber Plant
    PlantTranslationEntry(
      mr: "रबर प्लांट",
      en: "Rubber Plant",
      hi: "रबर प्लांट",
      gu: "રબર પ્લાન્ટ",
      kn: "ರಬ್ಬರ್ ಪ್ಲಾಂಟ್",
      ta: "ரப்பர் பிளாண்ட்",
      scientific: "Ficus elastica",
      aliases: ["rubber plant", "ficus elastica", "रबर प्लांट", "રબર પ્લાન્ટ", "ರಬ್ಬರ್ ಪ್ಲಾಂಟ್", "ரப்பர் பிளாண்ட்"],
    ),

    // 41. ZZ Plant
    PlantTranslationEntry(
      mr: "झेड प्लांट",
      en: "ZZ Plant",
      hi: "जेड जेड प्लांट",
      gu: "ઝેડ પ્લાન્ટ",
      kn: "ಝಡ್ ಪ್ಲಾಂಟ್",
      ta: "இசட் பிளாண்ட்",
      scientific: "Zamioculcas zamiifolia",
      aliases: ["zz plant", "zamioculcas", "zee zee plant", "झेड प्लांट", "झीझी प्लांट", "ઝેડ પ્લાન્ટ", "ಝಡ್ ಪ್ಲಾಂಟ್"],
    ),

    // 42. Plastic Pot
    PlantTranslationEntry(
      mr: "प्लास्टिक कुंडी",
      en: "Plastic Pot",
      hi: "प्लास्टिक गमला",
      gu: "પ્લાસ્ટિક કુંડું",
      kn: "ಪ್ಲಾಸ್ಟಿಕ್ ಪಾಟ್",
      ta: "பிளாஸ்டிக் தொட்டி",
      aliases: ["plastic pot", "pot", "gamla", "kundi", "kundu", "प्लास्टिक कुंडी", "कुंडी", "प्लास्टिक गमला", "પ્લાસ્ટિક કુંડું", "ಪ್ಲಾಸ್ಟಿಕ್ ಪಾಟ್", "பிளாஸ்டிக் தொட்டி"],
    ),

    // 43. Grow Bag
    PlantTranslationEntry(
      mr: "ग्रो बॅग",
      en: "Grow Bag",
      hi: "ग्रो बैग",
      gu: "ગ્રો બેગ",
      kn: "ಗ್ರೋ ಬ್ಯಾಗ್",
      ta: "க்ரோ பேக்",
      aliases: ["grow bag", "polybag", "gro bag", "growbag", "ग्रो बॅग", "पिशवी", "ग्रो बैग", "ગ્રો બેગ", "ಗ್ರೋ ಬ್ಯಾಗ್", "க்ரோ பேக்"],
    ),

    // 44. Agro Shade Net
    PlantTranslationEntry(
      mr: "शेडनेट",
      en: "Agro Shade Net",
      hi: "शेड नेट",
      gu: "શેડ નેટ",
      kn: "ಶೇಡ್ ನೆಟ್",
      ta: "நிழல் வலை",
      aliases: ["shade net", "shadenet", "green net", "agro net", "शेडनेट", "ग्रीन नेट", "शेड नेट", "શેડ નેટ", "ಶೇಡ್ ನೆಟ್", "நிழல் வலை"],
    ),

    // 45. Cocopeat
    PlantTranslationEntry(
      mr: "कोकोपीट",
      en: "Cocopeat",
      hi: "कोकोपीट",
      gu: "કોકોપીટ",
      kn: "ಕೊಕೊಪೀಟ್",
      ta: "கோகோபீட்",
      aliases: ["cocopeat", "coco peat", "coir pith", "कोकोपीट", "કોકોપીટ", "ಕೊಕೊಪೀಟ್", "கோகோபீட்"],
    ),

    // 46. Vermicompost
    PlantTranslationEntry(
      mr: "गांडूळ खत",
      en: "Vermicompost",
      hi: "केंचुआ खाद",
      gu: "અળસિયાનું ખાતર",
      kn: "ಎರೆಹುಳು ಗೊಬ್ಬರ",
      ta: "மண்புழு உரம்",
      aliases: ["vermicompost", "gandul khat", "organic manure", "गांडूळ खत", "सेंद्रिय खत", "केंचुआ खाद", "અળસિયાનું ખાતર", "ಎರೆಹುಳು ಗೊಬ್ಬರ", "மண்புழு உரம்"],
    ),

    // 47. G-9 Banana Tissue Culture
    PlantTranslationEntry(
      mr: "जी-9 केळी टिश्युकल्चर",
      en: "G-9 Banana Tissue Culture",
      hi: "जी-9 केला टिशू कल्चर",
      gu: "જી-9 કેળા ટીશ્યુ કલ્ચર",
      kn: "ಜಿ-9 ಬಾಳೆ ಟಿಶ್ಯೂ ಕಲ್ಚರ್",
      ta: "ஜி-9 வாழை திசு வளர்ப்பு",
      scientific: "Musa acuminata 'Grand Nain'",
      aliases: [
        "जी-9 केळी टिश्युकल्चर", "जी-९ केळी टिश्युकल्चर", "g9 banana tissue culture", "g-9 banana",
        "जी-9 केळी", "जी-९ केळी", "जी 9 केळी", "केळी टिश्युकल्चर", "banana tissue culture",
        "जी 9 केळी टिश्युकल्चर", "g-9 banana tissue culture", "g9 tissue culture"
      ],
    ),

    // 48. Banana
    PlantTranslationEntry(
      mr: "केळी",
      en: "Banana",
      hi: "केला",
      gu: "કેળા",
      kn: "ಬಾಳೆ",
      ta: "வாழை",
      scientific: "Musa acuminata",
      aliases: ["banana", "keli", "kela", "केळी", "केला", "કેળા", "ಬಾಳೆ", "வாழை", "केळीचे रोप", "केळी रोप"],
    ),

    // 49. Teak Tissue Culture
    PlantTranslationEntry(
      mr: "साग टिश्युकल्चर",
      en: "Teak Tissue Culture",
      hi: "सागवान टिशू कल्चर",
      gu: "સાગવાન ટીશ્યુ કલ્ચર",
      kn: "ತೇಗದ ಟಿಶ್ಯೂ ಕಲ್ಚರ್",
      ta: "தேக்கு திசு வளர்ப்பு",
      scientific: "Tectona grandis (Tissue Culture)",
      aliases: [
        "साग टिश्युकल्चर", "सागवान टिश्युकल्चर", "teak tissue culture", "sag tissue culture",
        "sagwan tissue culture", "टीश्यू कल्चर साग"
      ],
    ),

    // 50. Bamboo (Manvel)
    PlantTranslationEntry(
      mr: "बांबू (मानवेल)",
      en: "Bamboo (Manvel)",
      hi: "बांस (मानवेल)",
      gu: "વાંસ (માનવેલ)",
      kn: "ಬಿದಿರು (ಮಾನ್ವೇಲ್)",
      ta: "மூங்கில் (மான்வேல்)",
      scientific: "Dendrocalamus strictus",
      aliases: [
        "बांबू (मानवेल)", "मानवेल बांबू", "bamboo manvel", "manvel bamboo",
        "बांबू मानवेळ", "dendrocalamus strictus", "manvel", "मानवेल"
      ],
    ),

    // 51. Pomegranate Tissue Culture
    PlantTranslationEntry(
      mr: "डाळिंब टिश्युकल्चर",
      en: "Pomegranate Tissue Culture",
      hi: "अनार टिशू कल्चर",
      gu: "દાડમ ટીશ્યુ કલ્ચર",
      kn: "ದಾಳಿಂಬೆ ಟಿಶ್ಯೂ ಕಲ್ಚರ್",
      ta: "மாதுளை திசு வளர்ப்பு",
      scientific: "Punica granatum (Tissue Culture)",
      aliases: ["डाळिंब टिश्युकल्चर", "pomegranate tissue culture", "anar tissue culture", "dalimb tissue culture"],
    ),

    // 52. Sugarcane Tissue Culture Seedlings
    PlantTranslationEntry(
      mr: "ऊस टिश्युकल्चर बेणे",
      en: "Sugarcane Tissue Culture Seedlings",
      hi: "गन्ना टिशू कल्चर पौध",
      gu: "શેરડી ટીશ્યુ કલ્ચર રોપા",
      kn: "ಕಬ್ಬಿನ ಟಿಶ್ಯೂ ಕಲ್ಚರ್ ಸಸಿ",
      ta: "கரும்பு திசு வளர்ப்பு நாற்று",
      scientific: "Saccharum officinarum",
      aliases: ["ऊस टिश्युकल्चर बेणे", "sugarcane tissue culture", "ऊस बेणे", "ऊस टिश्युकल्चर", "ganna tissue culture"],
    ),

    // 53. Strawberry Tissue Culture
    PlantTranslationEntry(
      mr: "स्ट्रॉबेरी टिश्युकल्चर",
      en: "Strawberry Tissue Culture",
      hi: "स्ट्रॉबेरी टिशू कल्चर",
      gu: "સ્ટ્રોબેરી ટીશ્યુ કલ્ચર",
      kn: "ಸ್ಟ್ರಾಬೆರಿ ಟಿಶ್ಯೂ ಕಲ್ಚರ್",
      ta: "ஸ்ட்ராபெரி திசு வளர்ப்பு",
      scientific: "Fragaria ananassa",
      aliases: ["स्ट्रॉबेरी टिश्युकल्चर", "strawberry tissue culture", "स्ट्रॉबेरी रोप"],
    ),

    // 54. Kesar Mango Graft
    PlantTranslationEntry(
      mr: "केशर आंबा कलम",
      en: "Kesar Mango Graft",
      hi: "केसर आम कलमी",
      gu: "કેસર કેરી કલમ",
      kn: "ಕೇಸರ್ ಮಾವು ಕಸಿ",
      ta: "கேசர் மாம்பழம் ஒட்டு",
      scientific: "Mangifera indica 'Kesar'",
      aliases: ["केशर आंबा कलम", "kesar mango graft", "kesar amba kalam", "केशर कलम"],
    ),

    // 55. Dasheri Mango Graft
    PlantTranslationEntry(
      mr: "दशहरी आंबा कलम",
      en: "Dasheri Mango Graft",
      hi: "दशहरी आम कलमी",
      gu: "દશેરી કેરી કલમ",
      kn: "ದಶೇರಿ ಮಾವು ಕಸಿ",
      ta: "தசஹரி மாம்பழம் ஒட்டு",
      scientific: "Mangifera indica 'Dasheri'",
      aliases: ["दशहरी आंबा कलम", "dasheri mango graft", "dasheri kalam", "दशहरी कलम"],
    ),

    // 56. Hapus Mango Graft
    PlantTranslationEntry(
      mr: "हापूस आंबा कलम",
      en: "Alphonso Mango Graft",
      hi: "हापुस (अल्फांसो) आम कलमी",
      gu: "હાફૂસ કેરી કલમ",
      kn: "ಹಾಪುಸ್ ಮಾವು ಕಸಿ",
      ta: "அல்போன்சா மாம்பழம் ஒட்டு",
      scientific: "Mangifera indica 'Alphonso'",
      aliases: ["हापूस आंबा कलम", "alphonso mango graft", "hapus amba kalam", "हापूस कलम", "अल्फांसो कलम"],
    ),

    // 57. Sardar Guava (L-49)
    PlantTranslationEntry(
      mr: "सरदार (L-49) पेरू",
      en: "Sardar (L-49) Guava",
      hi: "सरदार (L-49) अमरूद",
      gu: "સરદાર (L-49) જામફળ",
      kn: "ಸರ್ದಾರ್ (L-49) ಸೀಬೆಹಣ್ಣು",
      ta: "சர்தார் (L-49) கொய்யா",
      scientific: "Psidium guajava 'Lucknow 49'",
      aliases: ["सरदार (l-49) पेरू", "sardar guava", "sardar l49", "l-49 peru", "सरदार पेरू"],
    ),

    // 58. Taiwan Pink Guava
    PlantTranslationEntry(
      mr: "तैवान पिंक पेरू",
      en: "Taiwan Pink Guava",
      hi: "ताइवान पिंक अमरूद",
      gu: "તાઇવાન પિંક જામફળ",
      kn: "ತೈವಾನ್ ಪಿಂಕ್ ಸೀಬೆಹಣ್ಣು",
      ta: "தைவான் பிங்க் கொய்யா",
      scientific: "Psidium guajava 'Taiwan Pink'",
      aliases: ["तैवान पिंक पेरू", "taiwan pink guava", "taiwan guava", "तैवान पेरू"],
    ),

    // 59. Kagzi Lemon
    PlantTranslationEntry(
      mr: "कागदी लिंबू",
      en: "Kagzi Lemon",
      hi: "कागजी नींबू",
      gu: "કાગદી લીંબુ",
      kn: "ಕಾಗಜಿ ನಿಂಬೆ",
      ta: "காகஜி எலுமிச்சை",
      scientific: "Citrus aurantifolia",
      aliases: ["कागदी लिंबू", "kagzi lemon", "kagzi nimbu", "कागदी लिंबू रोप"],
    ),

    // 60. Cricket Ball Chiku
    PlantTranslationEntry(
      mr: "चिकू (क्रिकेट बॉल)",
      en: "Chiku (Cricket Ball)",
      hi: "चीकू (क्रिकेट बॉल)",
      gu: "ચીકુ (ક્રિકેટ બોલ)",
      kn: "ಚಿಕ್ಕು (ಕ್ರಿಕೆಟ್ ಬಾಲ್)",
      ta: "சப்போட்டா (கிரிக்கெட் பால்)",
      scientific: "Manilkara zapota 'Cricket Ball'",
      aliases: ["चिकू (क्रिकेट बॉल)", "cricket ball chiku", "chiku cricket ball", "कालीपट्टी चिकू"],
    ),

    // 61. Bhagwa Pomegranate
    PlantTranslationEntry(
      mr: "भगवा डाळिंब",
      en: "Bhagwa Pomegranate",
      hi: "भगवा अनार",
      gu: "ભગવા દાડમ",
      kn: "ಭಗವಾ ದಾಳಿಂಬೆ",
      ta: "பகவா மாதுளை",
      scientific: "Punica granatum 'Bhagwa'",
      aliases: ["भगवा डाळिंब", "bhagwa pomegranate", "bhagwa anar", "सुपर भगवा डाळिंब"],
    ),

    // 62. Teak Seedlings
    PlantTranslationEntry(
      mr: "सागवान रोपे",
      en: "Teak Seedlings",
      hi: "सागवान पौधे",
      gu: "સાગવાન રોપા",
      kn: "ತೇಗದ ಗಿಡಗಳು",
      ta: "தேக்கு மரக் கன்றுகள்",
      scientific: "Tectona grandis",
      aliases: ["सागवान रोपे", "teak seedlings", "sagwan rope", "साग रोपे"],
    ),

    // 63. Drumstick (ODC Moringa)
    PlantTranslationEntry(
      mr: "शेवगा (ओडीसी)",
      en: "Drumstick (ODC Moringa)",
      hi: "सहजन (ओडीसी मोरिंगा)",
      gu: "સરગવો (ઓડીસી મોરિંગા)",
      kn: "ನುಗ್ಗೆಕಾಯಿ (ಒಡಿಸಿ)",
      ta: "முருங்கை (ஓடிசி)",
      scientific: "Moringa oleifera 'ODC'",
      aliases: ["शेवगा (ओडीसी)", "odc moringa", "drumstick odc", "शेवगा ओडीसी", "ओडीसी शेवगा"],
    ),

    // 64. Golden Champa
    PlantTranslationEntry(
      mr: "सोनचाफा",
      en: "Golden Champa",
      hi: "स्वर्ण चंपा",
      gu: "સોનચંપો",
      kn: "ಸಂಪಿಗೆ",
      ta: "செண்பகம்",
      scientific: "Magnolia champaca",
      aliases: ["सोनचाफा", "golden champa", "sonchafa", "सुवर्ण चंपा"],
    ),

    // 65. Desi Rose
    PlantTranslationEntry(
      mr: "देशी गुलाब",
      en: "Desi Rose",
      hi: "देसी गुलाब",
      gu: "દેશી ગુલાબ",
      kn: "ನಾಟಿ ಗುಲಾಬಿ",
      ta: "நாட்டு ரோஜா",
      scientific: "Rosa indica 'Desi'",
      aliases: ["देशी गुलाब", "desi rose", "desi gulab", "गावरान गुलाब"],
    ),

    // 66. Cocopeat 5Kg Block (Low EC)
    PlantTranslationEntry(
      mr: "५ किलो ब्लॉक (Low EC < 0.5)",
      en: "5 Kg Cocopeat Block (Low EC < 0.5)",
      hi: "5 किलो कोकोपीट ब्लॉक (Low EC < 0.5)",
      gu: "5 કિલો કોકોપીટ બ્લોક (Low EC < 0.5)",
      kn: "5 ಕೆಜಿ ಕೊಕೊಪೀಟ್ ಬ್ಲಾಕ್ (Low EC < 0.5)",
      ta: "5 கிலோ கொக்கோபீட் பிளாக் (Low EC < 0.5)",
      aliases: ["५ किलो ब्लॉक (low ec < 0.5)", "5kg low ec block", "5 किलो ब्लॉक low ec", "5 kg block"],
    ),

    // 67. Cocopeat 5Kg Block (High EC)
    PlantTranslationEntry(
      mr: "५ किलो ब्लॉक (High EC)",
      en: "5 Kg Cocopeat Block (High EC)",
      hi: "5 किलो कोकोपीट ब्लॉक (High EC)",
      gu: "5 કિલો કોકોપીટ બ્લોક (High EC)",
      kn: "5 ಕೆಜಿ ಕೊಕೊಪೀಟ್ ಬ್ಲಾಕ್ (High EC)",
      ta: "5 கிலோ கொக்கோபீட் பிளாக் (High EC)",
      aliases: ["५ किलो ब्लॉक (high ec)", "5kg high ec block", "5 किलो ब्लॉक high ec"],
    ),

    // 68. 650g Cocopeat Briquette
    PlantTranslationEntry(
      mr: "६५० ग्रॅम कोकोपीट ब्रिकेट",
      en: "650g Cocopeat Briquette",
      hi: "650 ग्राम कोकोपीट ब्रिकेट",
      gu: "650 ગ્રામ કોકોપીટ બ્રિકેટ",
      kn: "650 ಗ್ರಾಂ ಕೊಕೊಪೀಟ್ ಬ್ರಿಕೆಟ್",
      ta: "650 கிராம் கொக்கோபீட் பிரிகெட்",
      aliases: ["६५० ग्रॅम कोकोपीट ब्रिकेट", "650g briquette", "650g cocopeat", "६५० ग्रॅम ब्रिकेट"],
    ),

    // 69. Cocopeat Coin / Disc
    PlantTranslationEntry(
      mr: "कोकोपीट कॉईन / डिस्क",
      en: "Cocopeat Coin / Disc",
      hi: "कोकोपीट कॉइन / डिस्क",
      gu: "કોકોપીટ કોઈન / ડિસ્ક",
      kn: "ಕೊಕೊಪೀಟ್ ಕಾಯಿನ್ / ಡಿಸ್ಕ್",
      ta: "கொக்கோபீட் காயின் / டிஸ்க்",
      aliases: ["कोकोपीट कॉईन / डिस्क", "cocopeat coin", "cocopeat disc", "कोकोपीट डिस्क"],
    ),

    // 70. Washed Cocopeat
    PlantTranslationEntry(
      mr: "वाश केलेले कोकोपीट",
      en: "Washed Cocopeat",
      hi: "धुला हुआ कोकोपीट",
      gu: "વોશ કરેલ કોકોપીટ",
      kn: "ತೊಳೆದ ಕೊಕೊಪೀಟ್",
      ta: "கழுவப்பட்ட கொக்கோபீட்",
      aliases: ["वाश केलेले कोकोपीट", "washed cocopeat"],
    ),

    // 71. Buffered Cocopeat
    PlantTranslationEntry(
      mr: "बफर्ड कोकोपीट (Buffered)",
      en: "Buffered Cocopeat",
      hi: "बफर्ड कोकोपीट",
      gu: "બફર્ડ કોકોપીટ",
      kn: "ಬಫರ್ಡ್ ಕೊಕೊಪೀಟ್",
      ta: "பஃபர்டு கொக்கோபீட்",
      aliases: ["बफर्ड कोकोपीट (buffered)", "buffered cocopeat", "बफर्ड कोकोपीट"],
    ),

    // 72. Tomato Hybrid Seeds
    PlantTranslationEntry(
      mr: "टोमॅटो हायब्रिड बियाणे",
      en: "Tomato Hybrid Seeds",
      hi: "टमाटर हाइब्रिड बीज",
      gu: "ટામેટા હાઇબ્રિડ બીજ",
      kn: "ಟೊಮ್ಯಾಟೊ ಹೈಬ್ರಿಡ್ ಬೀಜಗಳು",
      ta: "தக்காளி கலப்பின விதைகள்",
      aliases: ["टोमॅटो हायब्रिड बियाणे", "tomato hybrid seeds", "tomato seeds", "टोमॅटो बियाणे"],
    ),

    // 73. Chilli Hybrid Seeds
    PlantTranslationEntry(
      mr: "मिरची हायब्रिड बियाणे",
      en: "Chilli Hybrid Seeds",
      hi: "मिर्च हाइब्रिड बीज",
      gu: "મરચાં હાઇબ્રિડ બીજ",
      kn: "ಮೆಣಸಿನಕಾಯಿ ಹೈಬ್ರಿಡ್ ಬೀಜಗಳು",
      ta: "மிளகாய் கலப்பின விதைகள்",
      aliases: ["मिरची हायब्रिड बियाणे", "chilli hybrid seeds", "mirchi seeds", "मिरची बियाणे"],
    ),

    // 74. Brinjal Seeds (Manjri Gota)
    PlantTranslationEntry(
      mr: "वांगी बियाणे (मांजरी गोटा)",
      en: "Brinjal Seeds (Manjri Gota)",
      hi: "बैंगन बीज (मांजरी गोटा)",
      gu: "રીંગણા બીજ (માંજરી ગોટા)",
      kn: "ಬದನೆಕಾಯಿ ಬೀಜಗಳು (ಮಾಂಜರಿ ಗೋಟಾ)",
      ta: "கத்தரிக்காய் விதைகள் (மஞ்சரி கோடா)",
      aliases: ["वांगी बियाणे (मांजरी गोटा)", "brinjal manjri gota", "manjri gota seeds", "वांगी बियाणे"],
    ),

    // 75. Onion Seeds (Phule Samarth)
    PlantTranslationEntry(
      mr: "कांदा बियाणे (फुले समर्थ)",
      en: "Onion Seeds (Phule Samarth)",
      hi: "प्याज बीज (फुले समर्थ)",
      gu: "ડુંગળી બીજ (ફૂલે સમર્થ)",
      kn: "ಈರುಳ್ಳಿ ಬೀಜಗಳು (ಫುಲೆ ಸಮರ್ಥ್)",
      ta: "வெங்காய விதைகள் (பூலே சமர்த்)",
      aliases: ["कांदा बियाणे (फुले समर्थ)", "phule samarth onion seeds", "kanda seeds", "कांदा बियाणे"],
    ),

    // 76. Marigold Seeds (Calcutta Orange)
    PlantTranslationEntry(
      mr: "झेंडू बियाणे (कलकत्ता ऑरेंज)",
      en: "Marigold Seeds (Calcutta Orange)",
      hi: "गेंदा बीज (कलकत्ता ऑरेंज)",
      gu: "ગલગોટો બીજ (કલકત્તા ઓરેન્જ)",
      kn: "ಚೆಂಡು ಹೂವಿನ ಬೀಜಗಳು (ಕಲ್ಕತ್ತಾ ಕಿತ್ತಳೆ)",
      ta: "சாமந்தி விதைகள் (கல்கத்தா ஆரஞ்சு)",
      aliases: ["झेंडू बियाणे (कलकत्ता ऑरेंज)", "calcutta orange marigold", "zendu seeds", "झेंडू बियाणे"],
    ),

    // 77. Drumstick Seeds (PKM-1)
    PlantTranslationEntry(
      mr: "शेवगा बियाणे (PKM-1)",
      en: "Drumstick Seeds (PKM-1)",
      hi: "सहजन बीज (PKM-1)",
      gu: "સરગવા બીજ (PKM-1)",
      kn: "ನುಗ್ಗೆಕಾಯಿ ಬೀಜಗಳು (PKM-1)",
      ta: "முருங்கை விதைகள் (PKM-1)",
      aliases: ["शेवगा बियाणे (pkm-1)", "shevga seeds", "pkm1 drumstick seeds", "शेवगा बियाणे"],
    ),

    // 78. Papaya Seeds (Taiwan 786)
    PlantTranslationEntry(
      mr: "पपई बियाणे (तैवान ७८६)",
      en: "Papaya Seeds (Taiwan 786)",
      hi: "पपीता बीज (ताइवान 786)",
      gu: "પપૈયા બીજ (તાઇવાન 786)",
      kn: "ಪರಂಗಿ ಬೀಜಗಳು (ತೈವಾನ್ 786)",
      ta: "பப்பாளி விதைகள் (தைவான் 786)",
      aliases: ["पपई बियाणे (तैवान ७८६)", "taiwan 786 papaya seeds", "red lady 786", "पपई बियाणे"],
    ),

    // 79. 104 Cavity Pro-Tray (0.8mm)
    PlantTranslationEntry(
      mr: "१०४ कॅव्हिटी प्रोट्रे (0.8mm)",
      en: "104 Cavity Pro-Tray (0.8mm)",
      hi: "104 कैविटी प्रोट्रे (0.8mm)",
      gu: "104 કેવીટી પ્રોટ્રે (0.8mm)",
      kn: "104 ಕ್ಯಾವಿಟಿ ಪ್ರೋಟ್ರೆ (0.8mm)",
      ta: "104 குழி புரோட்ரே (0.8mm)",
      aliases: ["१०४ कॅव्हिटी प्रोट्रे (0.8mm)", "104 cavity pro tray", "104 cavity tray", "१०४ कॅव्हिटी ट्रे"],
    ),

    // 80. 98 Cavity Pro-Tray
    PlantTranslationEntry(
      mr: "९८ कॅव्हिटी प्रोट्रे",
      en: "98 Cavity Pro-Tray",
      hi: "98 कैविटी प्रोट्रे",
      gu: "98 કેવીટી પ્રોટ્રે",
      kn: "98 ಕ್ಯಾವಿಟಿ ಪ್ರೋಟ್ರೆ",
      ta: "98 குழி புரோட்ரே",
      aliases: ["९८ कॅव्हिटी प्रोट्रे", "98 cavity tray", "९८ कॅव्हिटी ट्रे"],
    ),

    // 81. 72 Cavity Pro-Tray
    PlantTranslationEntry(
      mr: "७२ कॅव्हिटी प्रोट्रे",
      en: "72 Cavity Pro-Tray",
      hi: "72 कैविटी प्रोट्रे",
      gu: "72 કેવીટી પ્રોટ્રે",
      kn: "72 ಕ್ಯಾವಿಟಿ ಪ್ರೋಟ್ರೆ",
      ta: "72 குழி புரோட்ரே",
      aliases: ["७२ कॅव्हिटी प्रोट्रे", "72 cavity tray", "७२ कॅव्हिटी ट्रे"],
    ),

    // 82. 50 Cavity Pro-Tray
    PlantTranslationEntry(
      mr: "५० कॅव्हिटी प्रोट्रे",
      en: "50 Cavity Pro-Tray",
      hi: "50 कैविटी प्रोट्रे",
      gu: "50 કેવીટી પ્રોટ્રે",
      kn: "50 ಕ್ಯಾವಿಟಿ ಪ್ರೋಟ್ರೆ",
      ta: "50 குழி புரோட்ரே",
      aliases: ["५० कॅव्हिटी प्रोट्रे", "50 cavity tray", "५० कॅव्हिटी ट्रे"],
    ),

    // 83. 126 Cavity Tray
    PlantTranslationEntry(
      mr: "१२६ कॅव्हिटी ट्रे",
      en: "126 Cavity Tray",
      hi: "126 कैविटी ट्रे",
      gu: "126 કેવીટી ટ્રે",
      kn: "126 ಕ್ಯಾವಿಟಿ ಟ್ರೆ",
      ta: "126 குழி ட்ரே",
      aliases: ["१२६ कॅव्हिटी ट्रे", "126 cavity tray"],
    ),

    // 84. High-Density Virgin Plastic Tray
    PlantTranslationEntry(
      mr: "हाय-डेन्सिटी व्हर्जिन प्लॅस्टिक ट्रे",
      en: "High-Density Virgin Plastic Tray",
      hi: "हाई-डेंसिटी वर्जिन प्लास्टिक ट्रे",
      gu: "હાઇ-ડેન્સિટી વર્જિન પ્લાસ્ટિક ટ્રે",
      kn: "ಹೈ-ಡೆನ್ಸಿಟಿ ವರ್ಜಿನ್ ಪ್ಲಾಸ್ಟಿಕ್ ಟ್ರೆ",
      ta: "ஹை-டென்சிட்டி வெர்ஜின் பிளாஸ்டிக் ட்ரே",
      aliases: ["हाय-डेन्सिटी व्हर्जिन प्लॅस्टिक ट्रे", "virgin plastic tray", "hd virgin plastic tray"],
    ),

    // 85. Nursery Bag Filling Machine
    PlantTranslationEntry(
      mr: "नर्सरी बॅग फिलिंग मशिन",
      en: "Nursery Bag Filling Machine",
      hi: "नर्सरी बैग फिलिंग मशीन",
      gu: "નર્સરી બેગ ફિલિંગ મશીન",
      kn: "ನರ್ಸರಿ ಬ್ಯಾಗ್ ಫಿಲ್ಲಿಂಗ್ ಯಂತ್ರ",
      ta: "நர்சரி பை நிரப்பும் இயந்திரம்",
      aliases: ["नर्सरी बॅग फिलिंग मशिन", "bag filling machine", "नर्सरी बॅग मशिन"],
    ),

    // 86. Automatic Seeding Machine
    PlantTranslationEntry(
      mr: "ऑटोमॅटिक सीडिंग मशिन",
      en: "Automatic Seeding Machine",
      hi: "ऑटोमैटिक सीडिंग मशीन",
      gu: "ઓટોમેટિક સીડિંગ મશીન",
      kn: "ಸ್ವಯಂಚಾಲಿತ ಬಿತ್ತನೆ ಯಂತ್ರ",
      ta: "தானியங்கி விதைப்பு இயந்திரம்",
      aliases: ["ऑटोमॅटिक सीडिंग मशिन", "automatic seeding machine", "seeding machine"],
    ),

    // 87. Hydraulic Sprayer Pump
    PlantTranslationEntry(
      mr: "हायड्रॉलिक स्प्रेअर पंप",
      en: "Hydraulic Sprayer Pump",
      hi: "हाइड्रोलिक स्प्रेयर पंप",
      gu: "હાઇડ્રોલિક સ્પ્રેયર પંપ",
      kn: "ಹೈಡ್ರಾಲಿಕ್ ಸ್ಪ್ರೇಯರ್ ಪಂಪ್",
      ta: "ஹைட்ராலிக் தெளிப்பான் பம்ப்",
      aliases: ["हायड्रॉलिक स्प्रेअर पंप", "hydraulic sprayer pump", "sprayer pump", "स्प्रेअर पंप"],
    ),

    // 88. Grafting Cutter & Pruner
    PlantTranslationEntry(
      mr: "ग्राफ्टिंग कटर व प्रुनर",
      en: "Grafting Cutter & Pruner",
      hi: "ग्राफ्टिंग कटर और प्रूनर",
      gu: "ગ્રાફ્ટિંગ કટર અને પ્રુનર",
      kn: "ಕಸಿ ಕಟರ್ ಮತ್ತು ಪ್ರೂನರ್",
      ta: "ஒட்டு வெட்டும் கத்தி & புரூனர்",
      aliases: ["ग्राफ्टिंग कटर व प्रुनर", "grafting cutter", "pruner", "ग्राफ्टिंग कटर"],
    ),

    // 89. Shadenet Clips (Pack of 100)
    PlantTranslationEntry(
      mr: "शेडनेट क्लिप्स (१०० नग)",
      en: "Shadenet Clips (Pack of 100)",
      hi: "शेडनेट क्लिप्स (100 नग)",
      gu: "શેડનેટ ક્લિપ્સ (100 નંગ)",
      kn: "ಶೇಡ್ ನೆಟ್ ಕ್ಲಿಪ್ಸ್ (100 ತುಣುಕುಗಳು)",
      ta: "நிழல் வலை கிளிப்புகள் (100 எண்ணிக்கை)",
      aliases: ["शेडनेट क्लिप्स (१०० नग)", "shadenet clips", "शेडनेट क्लिप"],
    ),

    // 90. Fogger & Misting System Kit
    PlantTranslationEntry(
      mr: "फॉगर व मिस्टिंग सिस्टीम किट",
      en: "Fogger & Misting System Kit",
      hi: "फोगर और मिस्टिंग सिस्टम किट",
      gu: "ફોગર અને મિસ્ટિંગ સિસ્ટમ કીટ",
      kn: "ಫಾಗರ್ ಮತ್ತು ಮಿಸ್ಟಿಂಗ್ ಸಿಸ್ಟಮ್ ಕಿಟ್",
      ta: "ஃபாகர் & மூடுபனி அமைப்பு கிட்",
      aliases: ["फॉगर व मिस्टिंग सिस्टीम किट", "fogger misting kit", "misting system", "फॉगर सिस्टीम"],
    ),

    // 91. Complete Soil Health Test
    PlantTranslationEntry(
      mr: "संपूर्ण माती आरोग्य तपासणी",
      en: "Complete Soil Health Test",
      hi: "संपूर्ण मिट्टी स्वास्थ्य परीक्षण",
      gu: "સંપૂર્ણ જમીન આરોગ્ય ચકાસણી",
      kn: "ಸಂಪೂರ್ಣ ಮಣ್ಣಿನ ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ",
      ta: "முழுமையான மண் பரிசோதனை",
      aliases: ["संपूर्ण माती आरोग्य तपासणी", "soil health test", "माती तपासणी", "soil testing"],
    ),

    // 92. Agricultural Water Salinity & pH Test
    PlantTranslationEntry(
      mr: "शेती पाणी क्षारता व pH चाचणी",
      en: "Agricultural Water Salinity & pH Test",
      hi: "कृषि जल लवणता और pH परीक्षण",
      gu: "ખેતી પાણી ક્ષારતા અને pH ચકાસણી",
      kn: "ಕೃಷಿ ನೀರಿನ ಲವಣಾಂಶ ಮತ್ತು pH ಪರೀಕ್ಷೆ",
      ta: "விவசாய நீர் உப்புத்தன்மை & pH சோதனை",
      aliases: ["शेती पाणी क्षारता व ph चाचणी", "water testing", "पाणी तपासणी", "water ph test"],
    ),

    // 93. Soil Micronutrients Package Test
    PlantTranslationEntry(
      mr: "माती सूक्ष्म अन्नद्रव्य पॅकेज",
      en: "Soil Micronutrients Package Test",
      hi: "मिट्टी सूक्ष्म पोषक तत्व परीक्षण",
      gu: "જમીન સૂક્ષ્મ પોષકતત્વો પેકેજ ચકાસણી",
      kn: "ಮಣ್ಣಿನ ಸೂಕ್ಷ್ಮ ಪೋಷಕಾಂಶಗಳ ಪರೀಕ್ಷೆ",
      ta: "மண் நுண்ணூட்டச்சத்து பரிசோதனை",
      aliases: ["माती सूक्ष्म अन्नद्रव्य पॅकेज", "soil micronutrients test", "सूक्ष्म अन्नद्रव्य चाचणी"],
    ),

    // 94. Soil EC & Organic Carbon Test
    PlantTranslationEntry(
      mr: "सॉईल EC व सेंद्रिय कर्ब चाचणी",
      en: "Soil EC & Organic Carbon Test",
      hi: "सॉइल EC और कार्बन परीक्षण",
      gu: "સોઇલ EC અને સેન્દ્રિય કાર્બન ચકાસણી",
      kn: "ಮಣ್ಣಿನ EC ಮತ್ತು ಸಾವಯವ ಇಂಗಾಲ ಪರೀಕ್ಷೆ",
      ta: "மண் EC மற்றும் கரிம கார்பன் சோதனை",
      aliases: ["सॉईल ec व सेंद्रिय कर्ब चाचणी", "soil ec test", "organic carbon test"],
    ),

    // 95. Grapes
    PlantTranslationEntry(
      mr: "द्राक्षे",
      en: "Grapes",
      hi: "अंगूर",
      gu: "દ્રાક્ષ",
      kn: "ದ್ರಾಕ್ಷಿ",
      ta: "திராட்சை",
      scientific: "Vitis vinifera",
      aliases: ["द्राक्षे", "द्राक्ष", "grapes", "grape", "angoor", "draksh"],
    ),

    // 96. Apple
    PlantTranslationEntry(
      mr: "सफरचंद",
      en: "Apple",
      hi: "सेब",
      gu: "સફરજન",
      kn: "ಸೇಬು",
      ta: "ஆப்பிள்",
      scientific: "Malus domestica",
      aliases: ["सफरचंद", "apple", "seb", "safarchand"],
    ),

    // 97. Dragon Fruit
    PlantTranslationEntry(
      mr: "ड्रॅगन फ्रूट",
      en: "Dragon Fruit",
      hi: "ड्रैगन फ्रूट",
      gu: "ડ્રેગન ફ્રૂટ (કમલમ)",
      kn: "ಡ್ರ್ಯಾಗನ್ ಹಣ್ಣು",
      ta: "டிராகன் பழம்",
      scientific: "Selenicereus undatus",
      aliases: ["ड्रॅगन फ्रूट", "dragon fruit", "pitaya", "कमलम"],
    ),

    // 98. Sugarcane
    PlantTranslationEntry(
      mr: "ऊस",
      en: "Sugarcane",
      hi: "गन्ना",
      gu: "શેરડી",
      kn: "ಕಬ್ಬು",
      ta: "கரும்பு",
      scientific: "Saccharum officinarum",
      aliases: ["ऊस", "sugarcane", "ganna", "us"],
    ),

    // 99. Date Palm
    PlantTranslationEntry(
      mr: "खजूर",
      en: "Date Palm",
      hi: "खजूर",
      gu: "ખજૂર",
      kn: "ಖರ್ಜೂರ",
      ta: "பேரீச்சம்பழம்",
      scientific: "Phoenix dactylifera",
      aliases: ["खजूर", "date palm", "khajur"],
    ),

    // 100. Silver Oak
    PlantTranslationEntry(
      mr: "सिल्व्हर ओक",
      en: "Silver Oak",
      hi: "सिल्वर ओक",
      gu: "સિલ્વર ઓક",
      kn: "ಸಿಲ್ವರ್ ಓಕ್",
      ta: "சில்வர் ஓக்",
      scientific: "Grevillea robusta",
      aliases: ["सिल्व्हर ओक", "silver oak"],
    ),

    // 101. Mahogany
    PlantTranslationEntry(
      mr: "महोगनी",
      en: "Mahogany",
      hi: "महोगनी",
      gu: "મહોગની",
      kn: "ಮಹೋಗನಿ",
      ta: "மஹோகனி",
      scientific: "Swietenia macrophylla",
      aliases: ["महोगनी", "mahogany"],
    ),

    // 102. Melia Dubia (Malabar Neem)
    PlantTranslationEntry(
      mr: "मेलिया डुबिया",
      en: "Melia Dubia (Malabar Neem)",
      hi: "मेलिया डुबिया",
      gu: "મેલિયા ડુબિયા",
      kn: "ಹೆಬ್ಬೇವು",
      ta: "மலைவேம்பு",
      scientific: "Melia dubia",
      aliases: ["मेलिया डुबिया", "melia dubia", "malabar neem", "मलाबार निंब"],
    ),

    // 103. Cashew
    PlantTranslationEntry(
      mr: "काजू",
      en: "Cashew",
      hi: "काजू",
      gu: "કાજુ",
      kn: "ಗೋಡಂಬಿ",
      ta: "முந்திரி",
      scientific: "Anacardium occidentale",
      aliases: ["काजू", "cashew", "kaju"],
    ),

    // 104. Areca Nut / Betel Nut
    PlantTranslationEntry(
      mr: "सुपारी",
      en: "Areca Nut (Betel Nut)",
      hi: "सुपारी",
      gu: "સોપારી",
      kn: "ಅಡಿಕೆ",
      ta: "பாக்கு",
      scientific: "Areca catechu",
      aliases: ["सुपारी", "areca nut", "betel nut", "supari"],
    ),

  ];

  /// Find matching botanical entry by query across all languages / aliases
  static PlantTranslationEntry? findMatch(String rawQuery) {
    final clean = rawQuery.trim().toLowerCase();
    if (clean.isEmpty) return null;

    final normalized = clean
        .replaceAll('९', '9')
        .replaceAll('८', '8')
        .replaceAll('७', '7')
        .replaceAll('६', '6')
        .replaceAll('५', '5')
        .replaceAll('४', '4')
        .replaceAll('३', '3')
        .replaceAll('२', '2')
        .replaceAll('१', '1')
        .replaceAll('०', '0')
        .replaceAll(RegExp(r'\s+'), ' ');

    // 1. Exact canonical or alias match
    for (final entry in entries) {
      if (entry.en.toLowerCase() == clean ||
          entry.mr.toLowerCase() == clean ||
          entry.hi.toLowerCase() == clean ||
          entry.gu.toLowerCase() == clean ||
          entry.kn.toLowerCase() == clean ||
          entry.ta.toLowerCase() == clean ||
          entry.mr.toLowerCase() == normalized ||
          entry.en.toLowerCase() == normalized) {
        return entry;
      }
      for (final alias in entry.aliases) {
        final a = alias.toLowerCase();
        if (a == clean || a == normalized) {
          return entry;
        }
      }
    }

    // 2. Exact match only (prevent truncation of compound phrases)

    return null;
  }

  /// Multi-language Token Dictionary for Compound Expressions
  static const Map<String, Map<AppLanguage, String>> _tokenDictionary = {
    // Categories & Core Terms
    'फुलझाडे': {
      AppLanguage.mr: 'फुलझाडे',
      AppLanguage.en: 'Flowering Plants',
      AppLanguage.hi: 'फूलों के पौधे',
      AppLanguage.gu: 'ફૂલના છોડ',
      AppLanguage.kn: 'ಹೂವಿನ ಗಿಡಗಳು',
      AppLanguage.ta: 'பூச்செடிகள்',
    },
    'फुलझाड': {
      AppLanguage.mr: 'फुलझाड',
      AppLanguage.en: 'Flowering Plant',
      AppLanguage.hi: 'फूल का पौधा',
      AppLanguage.gu: 'ફૂલનો છોડ',
      AppLanguage.kn: 'ಹೂವಿನ ಗಿಡ',
      AppLanguage.ta: 'பூச்செடி',
    },
    'फूलझाडे': {
      AppLanguage.mr: 'फुलझाडे',
      AppLanguage.en: 'Flowering Plants',
      AppLanguage.hi: 'फूलों के पौधे',
      AppLanguage.gu: 'ફૂલના છોડ',
      AppLanguage.kn: 'ಹೂವಿನ ಗಿಡಗಳು',
      AppLanguage.ta: 'பூச்செடிகள்',
    },
    'फूल': {
      AppLanguage.mr: 'फूल',
      AppLanguage.en: 'Flower',
      AppLanguage.hi: 'फूल',
      AppLanguage.gu: 'ફૂલ',
      AppLanguage.kn: 'ಹೂವು',
      AppLanguage.ta: 'பூ',
    },
    'फुल': {
      AppLanguage.mr: 'फुल',
      AppLanguage.en: 'Flower',
      AppLanguage.hi: 'फूल',
      AppLanguage.gu: 'ફૂલ',
      AppLanguage.kn: 'ಹೂವು',
      AppLanguage.ta: 'பூ',
    },
    'फुले': {
      AppLanguage.mr: 'फुले',
      AppLanguage.en: 'Flowers',
      AppLanguage.hi: 'फूल',
      AppLanguage.gu: 'ફૂલો',
      AppLanguage.kn: 'ಹೂಗಳು',
      AppLanguage.ta: 'மலர்கள்',
    },
    'फळझाडे': {
      AppLanguage.mr: 'फळझाडे',
      AppLanguage.en: 'Fruit Plants',
      AppLanguage.hi: 'फलदार पौधे',
      AppLanguage.gu: 'ફળના છોડ',
      AppLanguage.kn: 'ಹಣ್ಣಿನ ಗಿಡಗಳು',
      AppLanguage.ta: 'பழச்செடிகள்',
    },
    'फळझाड': {
      AppLanguage.mr: 'फळझाड',
      AppLanguage.en: 'Fruit Plant',
      AppLanguage.hi: 'फलदार पौधा',
      AppLanguage.gu: 'ફળનો છોડ',
      AppLanguage.kn: 'ಹಣ್ಣಿನ ಗಿಡ',
      AppLanguage.ta: 'பழச்செடி',
    },
    'फळ': {
      AppLanguage.mr: 'फळ',
      AppLanguage.en: 'Fruit',
      AppLanguage.hi: 'फल',
      AppLanguage.gu: 'ફળ',
      AppLanguage.kn: 'ಹಣ್ಣು',
      AppLanguage.ta: 'பழம்',
    },
    'फळे': {
      AppLanguage.mr: 'फळे',
      AppLanguage.en: 'Fruits',
      AppLanguage.hi: 'फल',
      AppLanguage.gu: 'ફળો',
      AppLanguage.kn: 'ಹಣ್ಣುಗಳು',
      AppLanguage.ta: 'பழங்கள்',
    },
    'शोभेची': {
      AppLanguage.mr: 'शोभेची',
      AppLanguage.en: 'Ornamental',
      AppLanguage.hi: 'शोभादार',
      AppLanguage.gu: 'સુશોભન',
      AppLanguage.kn: 'ಅಲಂಕಾರಿಕ',
      AppLanguage.ta: 'அலங்கார',
    },
    'शोभिवंत': {
      AppLanguage.mr: 'शोभिवंत',
      AppLanguage.en: 'Ornamental',
      AppLanguage.hi: 'शोभादार',
      AppLanguage.gu: 'સુશોભન',
      AppLanguage.kn: 'ಅಲಂಕಾರಿಕ',
      AppLanguage.ta: 'அலங்கார',
    },
    'इनडोअर': {
      AppLanguage.mr: 'इनडोअर',
      AppLanguage.en: 'Indoor',
      AppLanguage.hi: 'इनडोर',
      AppLanguage.gu: 'ઇન્ડોર',
      AppLanguage.kn: 'ಇಂಡೋರ್',
      AppLanguage.ta: 'உட்புற',
    },
    'इन्डोअर': {
      AppLanguage.mr: 'इनडोअर',
      AppLanguage.en: 'Indoor',
      AppLanguage.hi: 'इनडोर',
      AppLanguage.gu: 'ઇન્ડોર',
      AppLanguage.kn: 'ಇಂಡೋರ್',
      AppLanguage.ta: 'உட்புற',
    },
    'आउटडोअर': {
      AppLanguage.mr: 'आउटडोअर',
      AppLanguage.en: 'Outdoor',
      AppLanguage.hi: 'आउटडोर',
      AppLanguage.gu: 'આઉટડોર',
      AppLanguage.kn: 'ಹೊರಾಂಗಣ',
      AppLanguage.ta: 'வெளிப்புற',
    },
    'आऊटडोअर': {
      AppLanguage.mr: 'आउटडोअर',
      AppLanguage.en: 'Outdoor',
      AppLanguage.hi: 'आउटडोर',
      AppLanguage.gu: 'આઉટડોર',
      AppLanguage.kn: 'ಹೊರಾಂಗಣ',
      AppLanguage.ta: 'வெளிப்புற',
    },
    'औषधी': {
      AppLanguage.mr: 'औषधी',
      AppLanguage.en: 'Medicinal',
      AppLanguage.hi: 'औषधीय',
      AppLanguage.gu: 'ઔષધીય',
      AppLanguage.kn: 'ಔಷಧೀಯ',
      AppLanguage.ta: 'மூலிகை',
    },
    'वनस्पती': {
      AppLanguage.mr: 'वनस्पती',
      AppLanguage.en: 'Plants',
      AppLanguage.hi: 'वनस्पति',
      AppLanguage.gu: 'વનસ્પતિ',
      AppLanguage.kn: 'ಸಸ್ಯಗಳು',
      AppLanguage.ta: 'தாவரங்கள்',
    },
    'कलमे': {
      AppLanguage.mr: 'कलमे',
      AppLanguage.en: 'Grafts',
      AppLanguage.hi: 'कलमें',
      AppLanguage.gu: 'કલમો',
      AppLanguage.kn: 'ಕಸಿಗಳು',
      AppLanguage.ta: 'ஒட்டுக்கள்',
    },
    'खते': {
      AppLanguage.mr: 'खते',
      AppLanguage.en: 'Fertilizers',
      AppLanguage.hi: 'खाद',
      AppLanguage.gu: 'ખાતરો',
      AppLanguage.kn: 'ಗೊಬ್ಬರಗಳು',
      AppLanguage.ta: 'உரங்கள்',
    },
    'औषधे': {
      AppLanguage.mr: 'औषधे',
      AppLanguage.en: 'Medicines',
      AppLanguage.hi: 'दवाएं',
      AppLanguage.gu: 'દવાઓ',
      AppLanguage.kn: 'ಔಷಧಿಗಳು',
      AppLanguage.ta: 'மருந்துகள்',
    },
    'कीटकनाशक': {
      AppLanguage.mr: 'कीटकनाशक',
      AppLanguage.en: 'Pesticide',
      AppLanguage.hi: 'कीटनाशक',
      AppLanguage.gu: 'જંતુનાશક',
      AppLanguage.kn: 'ಕೀಟನಾಶಕ',
      AppLanguage.ta: 'பூச்சிக்கொல்லி',
    },
    'कीटकनाशके': {
      AppLanguage.mr: 'कीटकनाशके',
      AppLanguage.en: 'Pesticides',
      AppLanguage.hi: 'कीटनाशक',
      AppLanguage.gu: 'જંતુનાશકો',
      AppLanguage.kn: 'ಕೀಟನಾಶಕಗಳು',
      AppLanguage.ta: 'பூச்சிக்கொல்லிகள்',
    },
    'सेंद्रिय': {
      AppLanguage.mr: 'सेंद्रिय',
      AppLanguage.en: 'Organic',
      AppLanguage.hi: 'जैविक',
      AppLanguage.gu: 'જૈવિક',
      AppLanguage.kn: 'ಸಾವಯವ',
      AppLanguage.ta: 'இயற்கை',
    },
    'गांडूळ': {
      AppLanguage.mr: 'गांडूळ',
      AppLanguage.en: 'Vermi',
      AppLanguage.hi: 'केंचुआ',
      AppLanguage.gu: 'અળસિયા',
      AppLanguage.kn: 'ಎರೆಹುಳು',
      AppLanguage.ta: 'மண்புழு',
    },
    'सुधारित': {
      AppLanguage.mr: 'सुधारित',
      AppLanguage.en: 'Improved',
      AppLanguage.hi: 'उन्नत',
      AppLanguage.gu: 'સુધારેલ',
      AppLanguage.kn: 'ಸುಧಾರಿತ',
      AppLanguage.ta: 'மேம்படுத்தப்பட்ட',
    },
    'रोपे': {
      AppLanguage.mr: 'रोपे',
      AppLanguage.en: 'Plants',
      AppLanguage.hi: 'पौधे',
      AppLanguage.gu: 'છોડ',
      AppLanguage.kn: 'ಗಿಡಗಳು',
      AppLanguage.ta: 'செடிகள்',
    },
    'रोप': {
      AppLanguage.mr: 'रोप',
      AppLanguage.en: 'Plant',
      AppLanguage.hi: 'पौधा',
      AppLanguage.gu: 'છોડ',
      AppLanguage.kn: 'ಗಿಡ',
      AppLanguage.ta: 'செடி',
    },
    'झाड': {
      AppLanguage.mr: 'झाड',
      AppLanguage.en: 'Tree',
      AppLanguage.hi: 'पेड़',
      AppLanguage.gu: 'વૃક્ષ',
      AppLanguage.kn: 'ಮರ',
      AppLanguage.ta: 'மரம்',
    },
    'झाडे': {
      AppLanguage.mr: 'झाडे',
      AppLanguage.en: 'Trees',
      AppLanguage.hi: 'पेड़',
      AppLanguage.gu: 'વૃક્ષો',
      AppLanguage.kn: 'ಮರಗಳು',
      AppLanguage.ta: 'மரங்கள்',
    },
    // English Keys for Reverse Translation
    'flowering': {
      AppLanguage.mr: 'फुलझाडे',
      AppLanguage.en: 'Flowering',
      AppLanguage.hi: 'फूलों के',
      AppLanguage.gu: 'ફૂલના',
      AppLanguage.kn: 'ಹೂವಿನ',
      AppLanguage.ta: 'பூக்கும்',
    },
    'flower': {
      AppLanguage.mr: 'फूल',
      AppLanguage.en: 'Flower',
      AppLanguage.hi: 'फूल',
      AppLanguage.gu: 'ફૂલ',
      AppLanguage.kn: 'ಹೂವು',
      AppLanguage.ta: 'பூ',
    },
    'flowers': {
      AppLanguage.mr: 'फुले',
      AppLanguage.en: 'Flowers',
      AppLanguage.hi: 'फूल',
      AppLanguage.gu: 'ફૂલો',
      AppLanguage.kn: 'ಹೂಗಳು',
      AppLanguage.ta: 'மலர்கள்',
    },
    'fruit': {
      AppLanguage.mr: 'फळ',
      AppLanguage.en: 'Fruit',
      AppLanguage.hi: 'फल',
      AppLanguage.gu: 'ફળ',
      AppLanguage.kn: 'ಹಣ್ಣು',
      AppLanguage.ta: 'பழம்',
    },
    'fruits': {
      AppLanguage.mr: 'फळे',
      AppLanguage.en: 'Fruits',
      AppLanguage.hi: 'फल',
      AppLanguage.gu: 'ફળો',
      AppLanguage.kn: 'ಹಣ್ಣುಗಳು',
      AppLanguage.ta: 'பழங்கள்',
    },
    'plants': {
      AppLanguage.mr: 'रोपे',
      AppLanguage.en: 'Plants',
      AppLanguage.hi: 'पौधे',
      AppLanguage.gu: 'છોડ',
      AppLanguage.kn: 'ಗಿಡಗಳು',
      AppLanguage.ta: 'செடிகள்',
    },
    'plant': {
      AppLanguage.mr: 'रोप',
      AppLanguage.en: 'Plant',
      AppLanguage.hi: 'पौधा',
      AppLanguage.gu: 'છોડ',
      AppLanguage.kn: 'ಗಿಡ',
      AppLanguage.ta: 'செடி',
    },
    'trees': {
      AppLanguage.mr: 'झाडे',
      AppLanguage.en: 'Trees',
      AppLanguage.hi: 'पेड़',
      AppLanguage.gu: 'વૃક્ષો',
      AppLanguage.kn: 'ಮರಗಳು',
      AppLanguage.ta: 'மரங்கள்',
    },
    'tree': {
      AppLanguage.mr: 'झाड',
      AppLanguage.en: 'Tree',
      AppLanguage.hi: 'पेड़',
      AppLanguage.gu: 'વૃક્ષ',
      AppLanguage.kn: 'ಮರ',
      AppLanguage.ta: 'மரம்',
    },
    'grafts': {
      AppLanguage.mr: 'कलमे',
      AppLanguage.en: 'Grafts',
      AppLanguage.hi: 'कलमें',
      AppLanguage.gu: 'કલમો',
      AppLanguage.kn: 'ಕಸಿಗಳು',
      AppLanguage.ta: 'ஒட்டுக்கள்',
    },
    'graft': {
      AppLanguage.mr: 'कलम',
      AppLanguage.en: 'Graft',
      AppLanguage.hi: 'कलमी',
      AppLanguage.gu: 'કલમ',
      AppLanguage.kn: 'ಕಸಿ',
      AppLanguage.ta: 'ஒட்டு',
    },
    'grafted': {
      AppLanguage.mr: 'कलमी',
      AppLanguage.en: 'Grafted',
      AppLanguage.hi: 'कलमी',
      AppLanguage.gu: 'કલમી',
      AppLanguage.kn: 'ಕಸಿ',
      AppLanguage.ta: 'ஒட்டு',
    },
    'indoor': {
      AppLanguage.mr: 'इनडोअर',
      AppLanguage.en: 'Indoor',
      AppLanguage.hi: 'इनडोर',
      AppLanguage.gu: 'ઇન્ડોર',
      AppLanguage.kn: 'ಇಂಡೋರ್',
      AppLanguage.ta: 'உட்புற',
    },
    'outdoor': {
      AppLanguage.mr: 'आउटडोअर',
      AppLanguage.en: 'Outdoor',
      AppLanguage.hi: 'आउटडोर',
      AppLanguage.gu: 'આઉટડોર',
      AppLanguage.kn: 'ಹೊರಾಂಗಣ',
      AppLanguage.ta: 'வெளிப்புற',
    },
    'ornamental': {
      AppLanguage.mr: 'शोभेची',
      AppLanguage.en: 'Ornamental',
      AppLanguage.hi: 'शोभादार',
      AppLanguage.gu: 'સુશોભન',
      AppLanguage.kn: 'ಅಲಂಕಾರಿಕ',
      AppLanguage.ta: 'அலங்கார',
    },
    'medicinal': {
      AppLanguage.mr: 'औषधी',
      AppLanguage.en: 'Medicinal',
      AppLanguage.hi: 'औषधीय',
      AppLanguage.gu: 'ઔષધીય',
      AppLanguage.kn: 'ಔಷಧೀಯ',
      AppLanguage.ta: 'மூலிகை',
    },
    'seeds': {
      AppLanguage.mr: 'बियाणे',
      AppLanguage.en: 'Seeds',
      AppLanguage.hi: 'बीज',
      AppLanguage.gu: 'બીજ',
      AppLanguage.kn: 'ಬೀಜಗಳು',
      AppLanguage.ta: 'விதைகள்',
    },
    'seed': {
      AppLanguage.mr: 'बी',
      AppLanguage.en: 'Seed',
      AppLanguage.hi: 'बीज',
      AppLanguage.gu: 'બીજ',
      AppLanguage.kn: 'ಬೀಜ',
      AppLanguage.ta: 'விதை',
    },
    'fertilizers': {
      AppLanguage.mr: 'खते',
      AppLanguage.en: 'Fertilizers',
      AppLanguage.hi: 'खाद',
      AppLanguage.gu: 'ખાતરો',
      AppLanguage.kn: 'ಗೊಬ್ಬರಗಳು',
      AppLanguage.ta: 'உரங்கள்',
    },
    'fertilizer': {
      AppLanguage.mr: 'खत',
      AppLanguage.en: 'Fertilizer',
      AppLanguage.hi: 'खाद',
      AppLanguage.gu: 'ખાતર',
      AppLanguage.kn: 'ಗೊಬ್ಬರ',
      AppLanguage.ta: 'உரம்',
    },
    'organic': {
      AppLanguage.mr: 'सेंद्रिय',
      AppLanguage.en: 'Organic',
      AppLanguage.hi: 'जैविक',
      AppLanguage.gu: 'જૈવિક',
      AppLanguage.kn: 'ಸಾವಯವ',
      AppLanguage.ta: 'இயற்கை',
    },
    'pesticides': {
      AppLanguage.mr: 'कीटकनाशके',
      AppLanguage.en: 'Pesticides',
      AppLanguage.hi: 'कीटनाशक',
      AppLanguage.gu: 'જંતુનાશકો',
      AppLanguage.kn: 'ಕೀಟನಾಶಕಗಳು',
      AppLanguage.ta: 'பூச்சிக்கொல்லிகள்',
    },
    'pesticide': {
      AppLanguage.mr: 'कीटकनाशक',
      AppLanguage.en: 'Pesticide',
      AppLanguage.hi: 'कीटनाशक',
      AppLanguage.gu: 'જંતુનાશક',
      AppLanguage.kn: 'ಕೀಟನಾಶಕ',
      AppLanguage.ta: 'பூச்சிக்கொல்லி',
    },
    'pots': {
      AppLanguage.mr: 'कुंड्या',
      AppLanguage.en: 'Pots',
      AppLanguage.hi: 'गमले',
      AppLanguage.gu: 'કુંડા',
      AppLanguage.kn: 'ಕುಂಡಗಳು',
      AppLanguage.ta: 'தொட்டிகள்',
    },
    'pot': {
      AppLanguage.mr: 'कुंडी',
      AppLanguage.en: 'Pot',
      AppLanguage.hi: 'गमला',
      AppLanguage.gu: 'કુંડું',
      AppLanguage.kn: 'ಕುಂಡ',
      AppLanguage.ta: 'தொட்டி',
    },
    'trays': {
      AppLanguage.mr: 'ट्रे',
      AppLanguage.en: 'Trays',
      AppLanguage.hi: 'ट्रे',
      AppLanguage.gu: 'ટ્રે',
      AppLanguage.kn: 'ಟ್ರೇಗಳು',
      AppLanguage.ta: 'தட்டுகள்',
    },
    'tray': {
      AppLanguage.mr: 'ट्रे',
      AppLanguage.en: 'Tray',
      AppLanguage.hi: 'ट्रे',
      AppLanguage.gu: 'ટ્રે',
      AppLanguage.kn: 'ಟ್ರೇ',
      AppLanguage.ta: 'தட்டு',
    },
    'soil': {
      AppLanguage.mr: 'माती',
      AppLanguage.en: 'Soil',
      AppLanguage.hi: 'मिट्टी',
      AppLanguage.gu: 'માટી',
      AppLanguage.kn: 'ಮಣ್ಣು',
      AppLanguage.ta: 'மண்',
    },
    'water': {
      AppLanguage.mr: 'पाणी',
      AppLanguage.en: 'Water',
      AppLanguage.hi: 'पानी',
      AppLanguage.gu: 'પાણી',
      AppLanguage.kn: 'ನೀರು',
      AppLanguage.ta: 'நீர்',
    },
    'testing': {
      AppLanguage.mr: 'परीक्षण',
      AppLanguage.en: 'Testing',
      AppLanguage.hi: 'परीक्षण',
      AppLanguage.gu: 'ચકાસણી',
      AppLanguage.kn: 'ಪರೀಕ್ಷೆ',
      AppLanguage.ta: 'பரிசோதனை',
    },
    'hybrid': {
      AppLanguage.mr: 'हायब्रिड',
      AppLanguage.en: 'Hybrid',
      AppLanguage.hi: 'हाइब्रिड',
      AppLanguage.gu: 'હાઇબ્રિડ',
      AppLanguage.kn: 'ಹೈಬ್ರಿಡ್',
      AppLanguage.ta: 'ஹைப்ரிட்',
    },
    'desi': {
      AppLanguage.mr: 'देशी',
      AppLanguage.en: 'Desi',
      AppLanguage.hi: 'देशी',
      AppLanguage.gu: 'દેશી',
      AppLanguage.kn: 'ನಾಟಿ',
      AppLanguage.ta: 'நாட்டு',
    },
    // Varieties and Botanical terms
    'जी-9': {
      AppLanguage.mr: 'जी-9',
      AppLanguage.en: 'G-9',
      AppLanguage.hi: 'जी-9',
      AppLanguage.gu: 'જી-9',
      AppLanguage.kn: 'ಜಿ-9',
      AppLanguage.ta: 'ஜி-9',
    },
    'जी-९': {
      AppLanguage.mr: 'जी-9',
      AppLanguage.en: 'G-9',
      AppLanguage.hi: 'जी-9',
      AppLanguage.gu: 'જી-9',
      AppLanguage.kn: 'ಜಿ-9',
      AppLanguage.ta: 'ஜி-9',
    },
    'g-9': {
      AppLanguage.mr: 'जी-9',
      AppLanguage.en: 'G-9',
      AppLanguage.hi: 'जी-9',
      AppLanguage.gu: 'જી-9',
      AppLanguage.kn: 'ಜಿ-9',
      AppLanguage.ta: 'ஜி-9',
    },
    'g9': {
      AppLanguage.mr: 'जी-9',
      AppLanguage.en: 'G-9',
      AppLanguage.hi: 'जी-9',
      AppLanguage.gu: 'જી-9',
      AppLanguage.kn: 'ಜಿ-9',
      AppLanguage.ta: 'ஜி-9',
    },
    'केळी': {
      AppLanguage.mr: 'केळी',
      AppLanguage.en: 'Banana',
      AppLanguage.hi: 'केला',
      AppLanguage.gu: 'કેળા',
      AppLanguage.kn: 'ಬಾಳೆ',
      AppLanguage.ta: 'வாழை',
    },
    'केळ': {
      AppLanguage.mr: 'केळी',
      AppLanguage.en: 'Banana',
      AppLanguage.hi: 'केला',
      AppLanguage.gu: 'કેળા',
      AppLanguage.kn: 'ಬಾಳೆ',
      AppLanguage.ta: 'வாழை',
    },
    'टिश्युकल्चर': {
      AppLanguage.mr: 'टिश्युकल्चर',
      AppLanguage.en: 'Tissue Culture',
      AppLanguage.hi: 'टिशू कल्चर',
      AppLanguage.gu: 'ટીશ્યુ કલ્ચર',
      AppLanguage.kn: 'ಟಿಶ್ಯೂ ಕಲ್ಚರ್',
      AppLanguage.ta: 'திசு வளர்ப்பு',
    },
    'टिश्यू': {
      AppLanguage.mr: 'टिश्युकल्चर',
      AppLanguage.en: 'Tissue Culture',
      AppLanguage.hi: 'टिशू कल्चर',
      AppLanguage.gu: 'ટીશ્યુ કલ્ચર',
      AppLanguage.kn: 'ಟಿಶ್ಯೂ ಕಲ್ಚರ್',
      AppLanguage.ta: 'திசு வளர்ப்பு',
    },
    'कल्चर': {
      AppLanguage.mr: 'कल्चर',
      AppLanguage.en: 'Culture',
      AppLanguage.hi: 'कल्चर',
      AppLanguage.gu: 'કલ્ચર',
      AppLanguage.kn: 'ಕಲ್ಚರ್',
      AppLanguage.ta: 'வளர்ப்பு',
    },
    'कलम': {
      AppLanguage.mr: 'कलम',
      AppLanguage.en: 'Graft',
      AppLanguage.hi: 'कलमी',
      AppLanguage.gu: 'કલમ',
      AppLanguage.kn: 'ಕಸಿ',
      AppLanguage.ta: 'ஒட்டு',
    },
    'कलमी': {
      AppLanguage.mr: 'कलमी',
      AppLanguage.en: 'Grafted',
      AppLanguage.hi: 'कलमी',
      AppLanguage.gu: 'કલમી',
      AppLanguage.kn: 'ಕಸಿ',
      AppLanguage.ta: 'ஒட்டு',
    },
    'बियाणे': {
      AppLanguage.mr: 'बियाणे',
      AppLanguage.en: 'Seeds',
      AppLanguage.hi: 'बीज',
      AppLanguage.gu: 'બીજ',
      AppLanguage.kn: 'ಬೀಜಗಳು',
      AppLanguage.ta: 'விதைகள்',
    },
    'बी': {
      AppLanguage.mr: 'बियाणे',
      AppLanguage.en: 'Seeds',
      AppLanguage.hi: 'बीज',
      AppLanguage.gu: 'બીજ',
      AppLanguage.kn: 'ಬೀಜಗಳು',
      AppLanguage.ta: 'விதைகள்',
    },
    'कुंडी': {
      AppLanguage.mr: 'कुंडी',
      AppLanguage.en: 'Pot',
      AppLanguage.hi: 'गमला',
      AppLanguage.gu: 'કુંડું',
      AppLanguage.kn: 'ಕುಂಡ',
      AppLanguage.ta: 'தொட்டி',
    },
    'कुंड्या': {
      AppLanguage.mr: 'कुंड्या',
      AppLanguage.en: 'Pots',
      AppLanguage.hi: 'गमले',
      AppLanguage.gu: 'કુંડા',
      AppLanguage.kn: 'ಕುಂಡಗಳು',
      AppLanguage.ta: 'தொட்டிகள்',
    },
    'प्लास्टिक': {
      AppLanguage.mr: 'प्लास्टिक',
      AppLanguage.en: 'Plastic',
      AppLanguage.hi: 'प्लास्टिक',
      AppLanguage.gu: 'પ્લાસ્ટિક',
      AppLanguage.kn: 'ಪ್ಲಾಸ್ಟಿಕ್',
      AppLanguage.ta: 'பிளாஸ்டிக்',
    },
    'प्लॅस्टिक': {
      AppLanguage.mr: 'प्लास्टिक',
      AppLanguage.en: 'Plastic',
      AppLanguage.hi: 'प्लास्टिक',
      AppLanguage.gu: 'પ્લાસ્ટિક',
      AppLanguage.kn: 'ಪ್ಲಾಸ್ಟಿಕ್',
      AppLanguage.ta: 'பிளாஸ்டிக்',
    },
    'खत': {
      AppLanguage.mr: 'खत',
      AppLanguage.en: 'Fertilizer',
      AppLanguage.hi: 'खाद',
      AppLanguage.gu: 'ખાતર',
      AppLanguage.kn: 'ಗೊಬ್ಬರ',
      AppLanguage.ta: 'உரம்',
    },
    'माती': {
      AppLanguage.mr: 'माती',
      AppLanguage.en: 'Soil',
      AppLanguage.hi: 'मिट्टी',
      AppLanguage.gu: 'જમીન / માટી',
      AppLanguage.kn: 'ಮಣ್ಣು',
      AppLanguage.ta: 'மண்',
    },
    'पाणी': {
      AppLanguage.mr: 'पाणी',
      AppLanguage.en: 'Water',
      AppLanguage.hi: 'जल / पानी',
      AppLanguage.gu: 'પાણી',
      AppLanguage.kn: 'ನೀರು',
      AppLanguage.ta: 'நீர்',
    },
    'चाचणी': {
      AppLanguage.mr: 'चाचणी',
      AppLanguage.en: 'Test',
      AppLanguage.hi: 'परीक्षण',
      AppLanguage.gu: 'ચકાસણી',
      AppLanguage.kn: 'ಪರೀಕ್ಷೆ',
      AppLanguage.ta: 'பரிசோதனை',
    },
    'तपासणी': {
      AppLanguage.mr: 'तपासणी',
      AppLanguage.en: 'Testing',
      AppLanguage.hi: 'जांच / परीक्षण',
      AppLanguage.gu: 'ચકાસણી',
      AppLanguage.kn: 'ಪರೀಕ್ಷೆ',
      AppLanguage.ta: 'பரிசோதனை',
    },
    'कोकोपीट': {
      AppLanguage.mr: 'कोकोपीट',
      AppLanguage.en: 'Cocopeat',
      AppLanguage.hi: 'कोकोपीट',
      AppLanguage.gu: 'કોકોપીટ',
      AppLanguage.kn: 'ಕೊಕೊಪೀಟ್',
      AppLanguage.ta: 'கொக்கோபீட்',
    },
    'शेडनेट': {
      AppLanguage.mr: 'शेडनेट',
      AppLanguage.en: 'Shadenet',
      AppLanguage.hi: 'शेडनेट',
      AppLanguage.gu: 'શેડનેટ',
      AppLanguage.kn: 'ಶೇಡ್ ನೆಟ್',
      AppLanguage.ta: 'நிழல் வலை',
    },
    'ट्रे': {
      AppLanguage.mr: 'ट्रे',
      AppLanguage.en: 'Tray',
      AppLanguage.hi: 'ट्रे',
      AppLanguage.gu: 'ટ્રે',
      AppLanguage.kn: 'ಟ್ರೆ',
      AppLanguage.ta: 'ட்ரே',
    },
    'मशिन': {
      AppLanguage.mr: 'मशिन',
      AppLanguage.en: 'Machine',
      AppLanguage.hi: 'मशीन',
      AppLanguage.gu: 'મશીન',
      AppLanguage.kn: 'ಯಂತ್ರ',
      AppLanguage.ta: 'இயந்திரம்',
    },
    'बॅग': {
      AppLanguage.mr: 'बॅग',
      AppLanguage.en: 'Bag',
      AppLanguage.hi: 'बैग',
      AppLanguage.gu: 'બેગ',
      AppLanguage.kn: 'ಬ್ಯಾಗ್',
      AppLanguage.ta: 'பை',
    },
    'पॉलीबॅग': {
      AppLanguage.mr: 'पॉलीबॅग',
      AppLanguage.en: 'Polybag',
      AppLanguage.hi: 'पॉलीबैग',
      AppLanguage.gu: 'પોલીબેગ',
      AppLanguage.kn: 'ಪಾಲಿಬ್ಯಾಗ್',
      AppLanguage.ta: 'பாலிபேக்',
    },
    'हायब्रिड': {
      AppLanguage.mr: 'हायब्रिड',
      AppLanguage.en: 'Hybrid',
      AppLanguage.hi: 'हाइब्रिड',
      AppLanguage.gu: 'હાઇબ્રિડ',
      AppLanguage.kn: 'ಹೈಬ್ರಿಡ್',
      AppLanguage.ta: 'கலப்பின',
    },
    'देशी': {
      AppLanguage.mr: 'देशी',
      AppLanguage.en: 'Desi',
      AppLanguage.hi: 'देसी',
      AppLanguage.gu: 'દેશી',
      AppLanguage.kn: 'ನಾಟಿ',
      AppLanguage.ta: 'நாட்டு',
    },
    'साग': {
      AppLanguage.mr: 'साग',
      AppLanguage.en: 'Teak',
      AppLanguage.hi: 'सागवान',
      AppLanguage.gu: 'સાગવાન',
      AppLanguage.kn: 'ತೇಗ',
      AppLanguage.ta: 'தேக்கு',
    },
    'सागवान': {
      AppLanguage.mr: 'सागवान',
      AppLanguage.en: 'Teak',
      AppLanguage.hi: 'सागवान',
      AppLanguage.gu: 'સાગવાન',
      AppLanguage.kn: 'ತೇಗ',
      AppLanguage.ta: 'தேக்கு',
    },
    'बांबू': {
      AppLanguage.mr: 'बांबू',
      AppLanguage.en: 'Bamboo',
      AppLanguage.hi: 'बांस',
      AppLanguage.gu: 'વાંસ',
      AppLanguage.kn: 'ಬಿದಿರು',
      AppLanguage.ta: 'மூங்கில்',
    },
    'मानवेल': {
      AppLanguage.mr: 'मानवेल',
      AppLanguage.en: 'Manvel',
      AppLanguage.hi: 'मानवेल',
      AppLanguage.gu: 'માનવેલ',
      AppLanguage.kn: 'ಮಾನ್ವೇಲ್',
      AppLanguage.ta: 'மான்வேல்',
    },
    'आंबा': {
      AppLanguage.mr: 'आंबा',
      AppLanguage.en: 'Mango',
      AppLanguage.hi: 'आम',
      AppLanguage.gu: 'કેરી',
      AppLanguage.kn: 'ಮಾವು',
      AppLanguage.ta: 'மாம்பழம்',
    },
    'केशर': {
      AppLanguage.mr: 'केशर',
      AppLanguage.en: 'Kesar',
      AppLanguage.hi: 'केसर',
      AppLanguage.gu: 'કેસર',
      AppLanguage.kn: 'ಕೇಸರ್',
      AppLanguage.ta: 'கேசர்',
    },
    'हापूस': {
      AppLanguage.mr: 'हापूस',
      AppLanguage.en: 'Alphonso',
      AppLanguage.hi: 'हापुस (अल्फांसो)',
      AppLanguage.gu: 'હાફૂસ',
      AppLanguage.kn: 'ಹಾಪುಸ್',
      AppLanguage.ta: 'அல்போன்சா',
    },
    'दशहरी': {
      AppLanguage.mr: 'दशहरी',
      AppLanguage.en: 'Dasheri',
      AppLanguage.hi: 'दशहरी',
      AppLanguage.gu: 'દશેરી',
      AppLanguage.kn: 'ದಶೇರಿ',
      AppLanguage.ta: 'தசஹரி',
    },
    'पेरू': {
      AppLanguage.mr: 'पेरू',
      AppLanguage.en: 'Guava',
      AppLanguage.hi: 'अमरूद',
      AppLanguage.gu: 'જામફળ',
      AppLanguage.kn: 'ಸೀಬೆ',
      AppLanguage.ta: 'கொய்யா',
    },
    'डाळिंब': {
      AppLanguage.mr: 'डाळिंब',
      AppLanguage.en: 'Pomegranate',
      AppLanguage.hi: 'अनार',
      AppLanguage.gu: 'દાડમ',
      AppLanguage.kn: 'ದಾಳಿಂಬೆ',
      AppLanguage.ta: 'மாதுளை',
    },
    'भगवा': {
      AppLanguage.mr: 'भगवा',
      AppLanguage.en: 'Bhagwa',
      AppLanguage.hi: 'भगवा',
      AppLanguage.gu: 'ભગવા',
      AppLanguage.kn: 'ಭಗವಾ',
      AppLanguage.ta: 'பகவா',
    },
    'सुपर': {
      AppLanguage.mr: 'सुपर',
      AppLanguage.en: 'Super',
      AppLanguage.hi: 'सुपर',
      AppLanguage.gu: 'સુપર',
      AppLanguage.kn: 'ಸೂಪರ್',
      AppLanguage.ta: 'சூப்பர்',
    },
    'लिंबू': {
      AppLanguage.mr: 'लिंबू',
      AppLanguage.en: 'Lemon',
      AppLanguage.hi: 'नींबू',
      AppLanguage.gu: 'લીંબુ',
      AppLanguage.kn: 'ನಿಂಬೆ',
      AppLanguage.ta: 'எலுமிச்சை',
    },
    'कागदी': {
      AppLanguage.mr: 'कागदी',
      AppLanguage.en: 'Kagzi',
      AppLanguage.hi: 'कागजी',
      AppLanguage.gu: 'કાગદી',
      AppLanguage.kn: 'ಕಾಗಜಿ',
      AppLanguage.ta: 'காகஜி',
    },
    'चिकू': {
      AppLanguage.mr: 'चिकू',
      AppLanguage.en: 'Chiku',
      AppLanguage.hi: 'चीकू',
      AppLanguage.gu: 'ચીકુ',
      AppLanguage.kn: 'ಚಿಕ್ಕು',
      AppLanguage.ta: 'சப்போட்டா',
    },
    'शेवगा': {
      AppLanguage.mr: 'शेवगा',
      AppLanguage.en: 'Drumstick',
      AppLanguage.hi: 'सहजन',
      AppLanguage.gu: 'સરગવો',
      AppLanguage.kn: 'ನುಗ್ಗೆಕಾಯಿ',
      AppLanguage.ta: 'முருங்கை',
    },
    'गुलाब': {
      AppLanguage.mr: 'गुलाब',
      AppLanguage.en: 'Rose',
      AppLanguage.hi: 'गुलाब',
      AppLanguage.gu: 'ગુલાબ',
      AppLanguage.kn: 'ಗುಲಾಬಿ',
      AppLanguage.ta: 'ரோஜா',
    },
    'मोगरा': {
      AppLanguage.mr: 'मोगरा',
      AppLanguage.en: 'Mogra Jasmine',
      AppLanguage.hi: 'मोगरा',
      AppLanguage.gu: 'મોગરો',
      AppLanguage.kn: 'ಮಲ್ಲಿಗೆ',
      AppLanguage.ta: 'மல்லிகை',
    },
    'झेंडू': {
      AppLanguage.mr: 'झेंडू',
      AppLanguage.en: 'Marigold',
      AppLanguage.hi: 'गेंदा',
      AppLanguage.gu: 'ગલગોટો',
      AppLanguage.kn: 'ಚೆಂಡು ಹೂವು',
      AppLanguage.ta: 'சாமந்தி',
    },
    'टोमॅटो': {
      AppLanguage.mr: 'टोमॅटो',
      AppLanguage.en: 'Tomato',
      AppLanguage.hi: 'टमाटर',
      AppLanguage.gu: 'ટામેટા',
      AppLanguage.kn: 'ಟೊಮ್ಯಾಟೊ',
      AppLanguage.ta: 'தக்காளி',
    },
    'मिरची': {
      AppLanguage.mr: 'मिरची',
      AppLanguage.en: 'Chilli',
      AppLanguage.hi: 'मिर्च',
      AppLanguage.gu: 'મરચાં',
      AppLanguage.kn: 'ಮೆಣಸಿನಕಾಯಿ',
      AppLanguage.ta: 'மிளகாய்',
    },
    'वांगी': {
      AppLanguage.mr: 'वांगी',
      AppLanguage.en: 'Brinjal',
      AppLanguage.hi: 'बैंगन',
      AppLanguage.gu: 'રીંગણા',
      AppLanguage.kn: 'ಬದನೆಕಾಯಿ',
      AppLanguage.ta: 'கத்தரிக்காய்',
    },
    'कांदा': {
      AppLanguage.mr: 'कांदा',
      AppLanguage.en: 'Onion',
      AppLanguage.hi: 'प्याज',
      AppLanguage.gu: 'ડુંગળી',
      AppLanguage.kn: 'ಈರುಳ್ಳಿ',
      AppLanguage.ta: 'வெங்காயம்',
    },
    'सफरचंद': {
      AppLanguage.mr: 'सफरचंद',
      AppLanguage.en: 'Apple',
      AppLanguage.hi: 'सेब',
      AppLanguage.gu: 'સફરજન',
      AppLanguage.kn: 'ಸೇಬು',
      AppLanguage.ta: 'ஆப்பிள்',
    },
    'द्राक्षे': {
      AppLanguage.mr: 'द्राक्षे',
      AppLanguage.en: 'Grapes',
      AppLanguage.hi: 'अंगूर',
      AppLanguage.gu: 'દ્રાક્ષ',
      AppLanguage.kn: 'ದ್ರಾಕ್ಷಿ',
      AppLanguage.ta: 'திராட்சை',
    },
    'पपई': {
      AppLanguage.mr: 'पपई',
      AppLanguage.en: 'Papaya',
      AppLanguage.hi: 'पपीता',
      AppLanguage.gu: 'પપૈયા',
      AppLanguage.kn: 'ಪರಂಗಿ',
      AppLanguage.ta: 'பப்பாளி',
    },
    'स्ट्रॉबेरी': {
      AppLanguage.mr: 'स्ट्रॉबेरी',
      AppLanguage.en: 'Strawberry',
      AppLanguage.hi: 'स्ट्रॉबेरी',
      AppLanguage.gu: 'સ્ટ્રોબેરી',
      AppLanguage.kn: 'ಸ್ಟ್ರಾಬೆರಿ',
      AppLanguage.ta: 'ஸ்ட்ராபெரி',
    },
    'नारळ': {
      AppLanguage.mr: 'नारळ',
      AppLanguage.en: 'Coconut',
      AppLanguage.hi: 'नारियल',
      AppLanguage.gu: 'નાળિયેર',
      AppLanguage.kn: 'ತೆಂಗು',
      AppLanguage.ta: 'தென்னை',
    },
    'ऊस': {
      AppLanguage.mr: 'ऊस',
      AppLanguage.en: 'Sugarcane',
      AppLanguage.hi: 'गन्ना',
      AppLanguage.gu: 'શેરડી',
      AppLanguage.kn: 'ಕಬ್ಬು',
      AppLanguage.ta: 'கரும்பு',
    },
    'बेणे': {
      AppLanguage.mr: 'बेणे',
      AppLanguage.en: 'Seedlings / Setts',
      AppLanguage.hi: 'पौध / बीज',
      AppLanguage.gu: 'રોપા',
      AppLanguage.kn: 'ಸಸಿ',
      AppLanguage.ta: 'நாற்று',
    },
    'ब्लॉक': {
      AppLanguage.mr: 'ब्लॉक',
      AppLanguage.en: 'Block',
      AppLanguage.hi: 'ब्लॉक',
      AppLanguage.gu: 'બ્લોક',
      AppLanguage.kn: 'ಬ್ಲಾಕ್',
      AppLanguage.ta: 'பிளாக்',
    },
    'ब्रिकेट': {
      AppLanguage.mr: 'ब्रिकेट',
      AppLanguage.en: 'Briquette',
      AppLanguage.hi: 'ब्रिकेट',
      AppLanguage.gu: 'બ્રિકેટ',
      AppLanguage.kn: 'ಬ್ರಿಕೆಟ್',
      AppLanguage.ta: 'பிரிகெட்',
    },
    'कॉईन': {
      AppLanguage.mr: 'कॉईन',
      AppLanguage.en: 'Coin',
      AppLanguage.hi: 'कॉइन',
      AppLanguage.gu: 'કોઈન',
      AppLanguage.kn: 'ಕಾಯಿನ್',
      AppLanguage.ta: 'காயின்',
    },
    'डिस्क': {
      AppLanguage.mr: 'डिस्क',
      AppLanguage.en: 'Disc',
      AppLanguage.hi: 'डिस्क',
      AppLanguage.gu: 'ડિસ્ક',
      AppLanguage.kn: 'ಡಿಸ್ಕ್',
      AppLanguage.ta: 'டிஸ்க்',
    },
    'किलो': {
      AppLanguage.mr: 'किलो',
      AppLanguage.en: 'Kg',
      AppLanguage.hi: 'किलो',
      AppLanguage.gu: 'કિલો',
      AppLanguage.kn: 'ಕೆಜಿ',
      AppLanguage.ta: 'கிலோ',
    },
    'ग्रॅम': {
      AppLanguage.mr: 'ग्रॅम',
      AppLanguage.en: 'g',
      AppLanguage.hi: 'ग्राम',
      AppLanguage.gu: 'ગ્રામ',
      AppLanguage.kn: 'ಗ್ರಾಂ',
      AppLanguage.ta: 'கிராம்',
    },
  };

  /// Resolve localized name in target language
  static String? resolveForLanguage(String rawQuery, AppLanguage lang) {
    final all = resolveAll(rawQuery);
    return all[lang];
  }

  /// Resolve a map of all supported languages for a given plant input
  static Map<AppLanguage, String> resolveAll(String rawQuery) {
    final clean = rawQuery.trim();
    if (clean.isEmpty) {
      return {
        AppLanguage.mr: "",
        AppLanguage.en: "",
        AppLanguage.hi: "",
        AppLanguage.gu: "",
        AppLanguage.kn: "",
        AppLanguage.ta: "",
        AppLanguage.te: "",
        AppLanguage.bn: "",
      };
    }

    // 1. Direct botanical entry lookup
    final match = findMatch(clean);
    if (match != null) {
      return {
        AppLanguage.mr: match.mr,
        AppLanguage.en: match.en,
        AppLanguage.hi: match.hi,
        AppLanguage.gu: match.gu,
        AppLanguage.kn: match.kn,
        AppLanguage.ta: match.ta,
        AppLanguage.te: match.getFor(AppLanguage.te),
        AppLanguage.bn: match.getFor(AppLanguage.bn),
      };
    }

    // 2. Tokenized Compound Translation Engine
    // Splits phrase by whitespace while preserving punctuation
    final words = clean.split(RegExp(r'\s+'));
    final enTokens = <String>[];
    final hiTokens = <String>[];
    final guTokens = <String>[];
    final knTokens = <String>[];
    final taTokens = <String>[];
    final teTokens = <String>[];
    final bnTokens = <String>[];
    final mrTokens = <String>[];

    for (final word in words) {
      // Normalize punctuation around word (e.g. "(मानवेल)" -> prefix "(", core "मानवेल", suffix ")")
      final match = RegExp(r'^([^\w\u0900-\u097F]*)([\w\u0900-\u097F\-]+)([^\w\u0900-\u097F]*)$').firstMatch(word);
      if (match != null) {
        final prefix = match.group(1) ?? '';
        final core = match.group(2) ?? word;
        final suffix = match.group(3) ?? '';
        final coreNorm = core.toLowerCase()
            .replaceAll('९', '9').replaceAll('८', '8').replaceAll('७', '7')
            .replaceAll('६', '6').replaceAll('५', '5').replaceAll('४', '4')
            .replaceAll('३', '3').replaceAll('२', '2').replaceAll('१', '1')
            .replaceAll('०', '0');

        if (_tokenDictionary.containsKey(core) || _tokenDictionary.containsKey(coreNorm)) {
          final tMap = _tokenDictionary[core] ?? _tokenDictionary[coreNorm]!;
          mrTokens.add("$prefix${tMap[AppLanguage.mr] ?? core}$suffix");
          enTokens.add("$prefix${tMap[AppLanguage.en] ?? core}$suffix");
          hiTokens.add("$prefix${tMap[AppLanguage.hi] ?? core}$suffix");
          guTokens.add("$prefix${tMap[AppLanguage.gu] ?? core}$suffix");
          knTokens.add("$prefix${tMap[AppLanguage.kn] ?? core}$suffix");
          taTokens.add("$prefix${tMap[AppLanguage.ta] ?? core}$suffix");
          teTokens.add("$prefix${tMap[AppLanguage.te] ?? tMap[AppLanguage.en] ?? core}$suffix");
          bnTokens.add("$prefix${tMap[AppLanguage.bn] ?? tMap[AppLanguage.hi] ?? core}$suffix");
          continue;
        }

        // Check for individual word entry match in entries
        final wordEntry = findMatch(coreNorm);
        if (wordEntry != null) {
          mrTokens.add("$prefix${wordEntry.mr}$suffix");
          enTokens.add("$prefix${wordEntry.en}$suffix");
          hiTokens.add("$prefix${wordEntry.hi}$suffix");
          guTokens.add("$prefix${wordEntry.gu}$suffix");
          knTokens.add("$prefix${wordEntry.kn}$suffix");
          taTokens.add("$prefix${wordEntry.ta}$suffix");
          teTokens.add("$prefix${wordEntry.getFor(AppLanguage.te)}$suffix");
          bnTokens.add("$prefix${wordEntry.getFor(AppLanguage.bn)}$suffix");
          continue;
        }

        // Check for compound word ending (e.g., "गुलाबझाडे", "आंबारोप", "मोगराकलम")
        bool matchedCompound = false;
        final compoundEndings = ['झाडे', 'झाड', 'रोपे', 'रोप', 'कलमे', 'कलम', 'बियाणे', 'खत', 'खते', 'पावडर', 'ब्लॉक', 'ट्रे', 'कुंडी', 'कुंड्या'];
        for (final end in compoundEndings) {
          if (core.length > end.length && core.endsWith(end)) {
            final start = core.substring(0, core.length - end.length);
            final startNorm = start.toLowerCase();
            if ((_tokenDictionary.containsKey(start) || _tokenDictionary.containsKey(startNorm)) &&
                _tokenDictionary.containsKey(end)) {
              final tStart = _tokenDictionary[start] ?? _tokenDictionary[startNorm]!;
              final tEnd = _tokenDictionary[end]!;
              mrTokens.add("$prefix${tStart[AppLanguage.mr] ?? start} ${tEnd[AppLanguage.mr] ?? end}$suffix");
              enTokens.add("$prefix${tStart[AppLanguage.en] ?? start} ${tEnd[AppLanguage.en] ?? end}$suffix");
              hiTokens.add("$prefix${tStart[AppLanguage.hi] ?? start} ${tEnd[AppLanguage.hi] ?? end}$suffix");
              guTokens.add("$prefix${tStart[AppLanguage.gu] ?? start} ${tEnd[AppLanguage.gu] ?? end}$suffix");
              knTokens.add("$prefix${tStart[AppLanguage.kn] ?? start} ${tEnd[AppLanguage.kn] ?? end}$suffix");
              taTokens.add("$prefix${tStart[AppLanguage.ta] ?? start} ${tEnd[AppLanguage.ta] ?? end}$suffix");
              teTokens.add("$prefix${tStart[AppLanguage.te] ?? tStart[AppLanguage.en] ?? start} ${tEnd[AppLanguage.te] ?? tEnd[AppLanguage.en] ?? end}$suffix");
              bnTokens.add("$prefix${tStart[AppLanguage.bn] ?? tStart[AppLanguage.hi] ?? start} ${tEnd[AppLanguage.bn] ?? tEnd[AppLanguage.hi] ?? end}$suffix");
              matchedCompound = true;
              break;
            }
          }
        }
        if (matchedCompound) continue;

        // If not in token dictionary, transliterate phonetically using IndicTransliterator!
        mrTokens.add(word);
        enTokens.add("$prefix${IndicTransliterator.toEnglish(core)}$suffix");
        hiTokens.add("$prefix${IndicTransliterator.toHindi(core)}$suffix");
        guTokens.add("$prefix${IndicTransliterator.toGujarati(core)}$suffix");
        knTokens.add("$prefix${IndicTransliterator.toKannada(core)}$suffix");
        taTokens.add("$prefix${IndicTransliterator.toTamil(core)}$suffix");
        teTokens.add("$prefix${IndicTransliterator.toEnglish(core)}$suffix");
        bnTokens.add("$prefix${IndicTransliterator.toHindi(core)}$suffix");
      } else {
        mrTokens.add(word);
        enTokens.add(IndicTransliterator.toEnglish(word));
        hiTokens.add(IndicTransliterator.toHindi(word));
        guTokens.add(IndicTransliterator.toGujarati(word));
        knTokens.add(IndicTransliterator.toKannada(word));
        taTokens.add(IndicTransliterator.toTamil(word));
        teTokens.add(IndicTransliterator.toEnglish(word));
        bnTokens.add(IndicTransliterator.toHindi(word));
      }
    }

    return {
      AppLanguage.mr: mrTokens.join(" "),
      AppLanguage.en: enTokens.join(" "),
      AppLanguage.hi: hiTokens.join(" "),
      AppLanguage.gu: guTokens.join(" "),
      AppLanguage.kn: knTokens.join(" "),
      AppLanguage.ta: taTokens.join(" "),
      AppLanguage.te: teTokens.join(" "),
      AppLanguage.bn: bnTokens.join(" "),
    };
  }
}

/// 🔤 Comprehensive Indic Transliteration Engine
class IndicTransliterator {
  static final Map<String, String> _devaToEnConsonants = {
    'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ng',
    'च': 'ch', 'छ': 'chh', 'ज': 'j', 'झ': 'jh', 'ञ': 'ny',
    'ट': 't', 'ठ': 'th', 'ड': 'd', 'ढ': 'dh', 'ण': 'n',
    'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
    'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm',
    'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v',
    'श': 'sh', 'ष': 'sh', 'स': 's', 'ह': 'h', 'ळ': 'l',
    'क्ष': 'ksh', 'ज्ञ': 'gy', 'श्र': 'shr',
  };

  static final Map<String, String> _devaToEnVowels = {
    'अ': 'a', 'आ': 'aa', 'इ': 'i', 'ई': 'ee', 'उ': 'u', 'ऊ': 'oo',
    'ऋ': 'ri', 'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au',
  };

  static final Map<String, String> _devaToEnMatras = {
    'ा': 'a', 'ि': 'i', 'ी': 'i', 'ु': 'u', 'ू': 'u',
    'ृ': 'ri', 'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au',
  };

  static final Map<String, String> _devaDigits = {
    '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
    '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
  };

  static String toEnglish(String input) {
    if (input.trim().isEmpty) return input;
    // If already in English/ASCII, return as capitalized words
    if (!RegExp(r'[\u0900-\u097F]').hasMatch(input)) {
      return input.split(' ').map((w) => w.isNotEmpty ? "${w[0].toUpperCase()}${w.substring(1)}" : w).join(' ');
    }

    final sb = StringBuffer();
    final runes = input.runes.toList();
    for (int i = 0; i < runes.length; i++) {
      final ch = String.fromCharCode(runes[i]);
      if (_devaDigits.containsKey(ch)) {
        sb.write(_devaDigits[ch]);
      } else if (_devaToEnVowels.containsKey(ch)) {
        sb.write(_devaToEnVowels[ch]);
      } else if (_devaToEnConsonants.containsKey(ch)) {
        sb.write(_devaToEnConsonants[ch]);
        final nextChar = (i + 1 < runes.length) ? String.fromCharCode(runes[i + 1]) : '';
        if (nextChar == '्') {
          i++; // Halant: suppress inherent vowel
        } else if (_devaToEnMatras.containsKey(nextChar)) {
          // Has matra, inherent vowel suppressed
        } else if (nextChar == 'ं' || nextChar == 'ँ') {
          sb.write('a');
        } else if (nextChar.isNotEmpty && _devaToEnConsonants.containsKey(nextChar)) {
          sb.write('a');
        }
      } else if (_devaToEnMatras.containsKey(ch)) {
        sb.write(_devaToEnMatras[ch]);
      } else if (ch == 'ं' || ch == 'ँ') {
        sb.write('n');
      } else if (ch == 'ः') {
        sb.write('h');
      } else if (ch == '्') {
        // standalone halant ignored
      } else {
        sb.write(ch);
      }
    }
    return sb.toString().split(' ').map((w) {
      if (w.isEmpty) return w;
      return "${w[0].toUpperCase()}${w.substring(1)}";
    }).join(' ');
  }

  static String toGujarati(String input) {
    final sb = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0901 && rune <= 0x097F) {
        final gujRune = rune + 0x0180;
        if ((gujRune >= 0x0A81 && gujRune <= 0x0A83) ||
            (gujRune >= 0x0A85 && gujRune <= 0x0A8D) ||
            (gujRune >= 0x0A8F && gujRune <= 0x0A91) ||
            (gujRune >= 0x0A93 && gujRune <= 0x0AA8) ||
            (gujRune >= 0x0AAA && gujRune <= 0x0AB0) ||
            (gujRune >= 0x0AB2 && gujRune <= 0x0AB3) ||
            (gujRune >= 0x0AB5 && gujRune <= 0x0AB9) ||
            (gujRune >= 0x0ABC && gujRune <= 0x0AC5) ||
            (gujRune >= 0x0AC7 && gujRune <= 0x0AC9) ||
            (gujRune >= 0x0ACB && gujRune <= 0x0ACD) ||
            (gujRune >= 0x0AE0 && gujRune <= 0x0AE3) ||
            (gujRune >= 0x0AE6 && gujRune <= 0x0AEF)) {
          sb.writeCharCode(gujRune);
        } else {
          sb.writeCharCode(rune);
        }
      } else {
        sb.writeCharCode(rune);
      }
    }
    return sb.toString();
  }

  static String toKannada(String input) {
    final sb = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0901 && rune <= 0x097F) {
        final knRune = rune + 0x0380;
        if ((knRune >= 0x0C81 && knRune <= 0x0C83) ||
            (knRune >= 0x0C85 && knRune <= 0x0C8C) ||
            (knRune >= 0x0C8E && knRune <= 0x0C90) ||
            (knRune >= 0x0C92 && knRune <= 0x0CA8) ||
            (knRune >= 0x0CAA && knRune <= 0x0CB3) ||
            (knRune >= 0x0CB5 && knRune <= 0x0CB9) ||
            (knRune >= 0x0CBC && knRune <= 0x0CC4) ||
            (knRune >= 0x0CC6 && knRune <= 0x0CC8) ||
            (knRune >= 0x0CCA && knRune <= 0x0CCD) ||
            (knRune >= 0x0CE6 && knRune <= 0x0CEF)) {
          sb.writeCharCode(knRune);
        } else {
          sb.writeCharCode(rune);
        }
      } else {
        sb.writeCharCode(rune);
      }
    }
    return sb.toString();
  }

  static String toTamil(String input) {
    final map = <String, String>{
      'क': 'க', 'ख': 'க', 'ग': 'க', 'घ': 'க', 'ङ': 'ங',
      'च': 'ச', 'छ': 'ச', 'ज': 'ஜ', 'झ': 'ச', 'ञ': 'ஞ',
      'ट': 'ட', 'ठ': 'ட', 'ड': 'ட', 'ढ': 'ட', 'ण': 'ண',
      'त': 'த', 'थ': 'த', 'द': 'த', 'ध': 'த', 'न': 'ந',
      'प': 'ப', 'फ': 'ப', 'ब': 'ப', 'भ': 'ப', 'म': 'ம',
      'य': 'ய', 'र': 'ர', 'ल': 'ல', 'व': 'வ',
      'श': 'ஶ', 'ष': 'ஷ', 'स': 'ஸ', 'ह': 'ஹ', 'ळ': 'ள',
      'अ': 'அ', 'आ': 'ஆ', 'इ': 'இ', 'ई': 'ஈ', 'उ': 'உ', 'ऊ': 'ஊ',
      'ऋ': 'ரி', 'ए': 'ஏ', 'ऐ': 'ஐ', 'ओ': 'ஒ', 'औ': 'ஔ',
      'ा': 'ா', 'ि': 'ி', 'ी': 'ீ', 'ु': 'ு', 'ू': 'ூ',
      'े': 'ே', 'ै': 'ை', 'ो': 'ொ', 'ौ': 'ௌ', '्': '்',
      'ं': 'ம்', 'ः': 'ஃ',
      '०': '0', '१': '1', '२': '2', '३': '3', '४': '4',
      '५': '5', '६': '6', '७': '7', '८': '8', '९': '9',
    };
    final sb = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      sb.write(map[ch] ?? ch);
    }
    return sb.toString();
  }

  static String toHindi(String input) {
    String res = input;
    final replacements = <String, String>{
      'केळी': 'केला',
      'केळ': 'केला',
      'रोपे': 'पौधे',
      'रोप': 'पौधा',
      'झाडे': 'पेड़',
      'झाड': 'पेड़',
      'बियाणे': 'बीज',
      'चाचणी': 'परीक्षण',
      'तपासणी': 'जांच',
      'पांढरा': 'सफेद',
      'पांढरी': 'सफेद',
      'पिवळा': 'पीला',
      'पिवळी': 'पीली',
      'हिरवा': 'हरा',
      'हिरवी': 'हरी',
      'सागवान': 'सागवान',
      'साग': 'सागवान',
      'बांबू': 'बांस',
      'आंबा': 'आम',
      'पेरू': 'अमरूद',
      'डाळिंब': 'अनार',
      'नारळ': 'नारियल',
      'शेवगा': 'सहजन',
      'वांगी': 'बैंगन',
      'कांदा': 'प्याज',
      'मिरची': 'मिर्च',
      'बटाटा': 'आलू',
      'ऊस': 'गन्ना',
      'टिश्युकल्चर': 'टिशू कल्चर',
      'कुंडी': 'गमला',
      'खत': 'खाद',
      'मशिन': 'मशीन',
      'बॅग': 'बैग',
      'ळ': 'ल',
    };
    for (final entry in replacements.entries) {
      res = res.replaceAll(entry.key, entry.value);
    }
    return res;
  }
}
