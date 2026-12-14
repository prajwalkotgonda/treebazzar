import '../models/plant_model.dart';
import '../models/nursery_model.dart';
import '../l10n/app_strings.dart';

/// Multilingual botanical synonym entry that connects names across:
/// Marathi (Devanagari), English (Latin), Romanized/Hinglish/Marathish (Latin phonetics),
/// Hindi (Devanagari & Latin), Gujarati, Kannada, Tamil, Telugu, Bengali, and Scientific taxonomy.
class _BotanicalEntry {
  final String canonicalEn;
  final List<String> aliases;

  const _BotanicalEntry({
    required this.canonicalEn,
    required this.aliases,
  });
}

class MultilingualSearchHelper {
  // Common noise / filler words in Indian search queries (Marathi, Hindi, English)
  static const Set<String> _stopWords = {
    "che", "cha", "chi", "chya", "cheya", "var", "madhe", "sathi", "la", "na",
    "ka", "ki", "ke", "ko", "se", "mein", "par", "hai", "hain", "chahiye", "karo",
    "plant", "plants", "tree", "trees", "rope", "roap", "zhad", "zhade", "jhada",
    "paudha", "paudhe", "gida", "maram", "near", "me", "nursery", "bazzar",
    "the", "a", "an", "and", "or", "in", "of", "for", "with", "buy", "price",
  };

  /// Comprehensive Indian botanical dictionary connecting all regional names,
  /// colloquial spellings, phonetics, and languages.
  static final List<_BotanicalEntry> _botanicalDatabase = [
    // 1. Mango
    const _BotanicalEntry(
      canonicalEn: "mango",
      aliases: [
        "mango", "mangoes", "mangifera", "mangifera indica",
        "आंबा", "आंब्याचे", "आंबे", "केशर आंबा", "हापूस", "हापूस आंबा", "दशेरी", "तोतापुरी", "लंगडा",
        "amba", "aamba", "aambe", "amaba", "kesar", "keshar", "hapus", "haapus", "alphonso",
        "totapuri", "dasheri", "langra", "badami", "payari", "rajapuri",
        "आम", "केसर आम", "हापुस", "दशहरी", "लंगड़ा", "चौसा", "aam",
        "કેરી", "કેસર કેરી", "હાફૂસ કેરી", "આંબો", "keri",
        "ಮಾವಿನ", "ಮಾವಿನ ಹಣ್ಣು", "ಮಾವಿನ ಗಿಡ", "mavina",
        "மாம்பழம்", "மா மரம்", "மா", "mambazham", "maangai",
        "మామిడి", "మామిడి చెట్టు", "mamidi",
        "আম", "আম গাছ", "aam gach",
      ],
    ),

    // 2. Rose
    const _BotanicalEntry(
      canonicalEn: "rose",
      aliases: [
        "rose", "roses", "rosa", "rosa indica", "dutch rose", "kashmiri rose",
        "गुलाब", "गुलाबाचे फूल", "गुलाबाचे रोप", "डच गुलाब", "काश्मिरी गुलाब", "गावरान गुलाब",
        "gulab", "gulaab", "roze", "gavran gulab", "dutch gulab",
        "गुलाब", "गुलाब का फूल", "देसी गुलाब",
        "ગુલાબ", "ગુલાબનું ફૂલ",
        "ಗುಲಾಬಿ", "ಗುಲಾಬಿ ಹೂ", "gulabi",
        "ரோஜா", "ரோஜா பூ", "roja",
        "గులాబీ", "గులాబీ పువ్వు", "gulabi",
        "গোলাপ", "গোলাপ ফুল", "golap",
      ],
    ),

    // 3. Marigold
    const _BotanicalEntry(
      canonicalEn: "marigold",
      aliases: [
        "marigold", "tagetes", "tagetes erecta", "african marigold", "french marigold",
        "झेंडू", "झेंडूचे रोप", "झेंडूचे फूल", "कलकत्ता झेंडू", "अष्टगंध झेंडू", "पिवळा झेंडू", "केशरी झेंडू",
        "zendu", "jhendu", "zhendu", "jhendoo", "zhendoo", "genda", "gainda", "ashtagandha", "calcutta zendu",
        "गेंदा", "गेंदे का फूल", "हजारी गेंदा",
        "ગલગોટો", "ગલગોટા", "galgoto",
        "ಚೆಂಡು ಹೂ", "ಚೆಂಡು", "chendu hoo",
        "சாமந்தி", "சாமந்தி பூ", "samandhi",
        "బంతి పువ్వు", "బంతి", "banthi",
        "গাঁদা", "গাঁদা ফুল", "ganda",
      ],
    ),

    // 4. Guava
    const _BotanicalEntry(
      canonicalEn: "guava",
      aliases: [
        "guava", "guavas", "psidium", "psidium guajava", "sardar guava", "lucknow guava", "taiwan guava",
        "पेरू", "पेरूचे रोप", "पेरूचे झाड", "सरदार पेरू", "लखनौ पेरू", "तैवान पेरू", "एल ४९",
        "peru", "pairu", "payru", "amrud", "amrood", "guawa", "l49", "lucknow 49", "taiwan pink",
        "अमरूद", "अमरुद",
        "જામફળ", "જામફળિયું", "jamfal", "jamrukh",
        "ಸೀಬೆ", "ಸೀಬೆ ಹಣ್ಣು", "seebe", "pyaral",
        "கொய்யா", "கொய்யாப்பழம்", "koyya", "koyyapazham",
        "జామ", "జామకాయ", "jama",
        "পেয়ারা", "peyara",
      ],
    ),

    // 5. Pomegranate
    const _BotanicalEntry(
      canonicalEn: "pomegranate",
      aliases: [
        "pomegranate", "punica", "punica granatum", "bhagwa pomegranate", "ganesh pomegranate",
        "डाळिंब", "डाळिंबाचे रोप", "डाळिंबाचे झाड", "भगवा डाळिंब", "गणेश डाळिंब", "अरक्ता",
        "dalimb", "daalimb", "dalim", "anar", "anaar", "bhagwa", "arakta",
        "अनार", "अनार का पौधा", "भगवा अनार",
        "દાડમ", "દાળમ", "dadam",
        "ದಾಳಿಂಬೆ", "ದಾಳಿಂಬೆ ಹಣ್ಣು", "dalimbe",
        "மாதுளை", "மாதுளம்பழம்", "madhulai", "mathulai",
        "దానిమ్మ", "దానిమ్మ చెట్టు", "danimma",
        "বেদানা", "ডালিম", "bedana", "dalim",
      ],
    ),

    // 6. Lemon / Lime
    const _BotanicalEntry(
      canonicalEn: "lemon",
      aliases: [
        "lemon", "lime", "citrus", "citrus limon", "kagzi lime", "sai sarbati",
        "लिंबू", "लिंबाचे झाड", "कागदी लिंबू", "साई सरबती लिंबू",
        "limbu", "lembu", "nimbu", "neembu", "kagzi", "sarbat",
        "नींबू", "कागजी नींबू",
        "લીંબુ", "કાગદી લીંબુ", "limbu",
        "ನಿಂಬೆ", "ನಿಂಬೆ ಹಣ್ಣು", "nimbe",
        "எலுமிச்சை", "எலுமிச்சம்பழம்", "elumichai",
        "నిమ్మ", "నిమ్మకాయ", "nimma",
        "লেবু", "কাগজি লেবু", "lebu",
      ],
    ),

    // 7. Custard Apple
    const _BotanicalEntry(
      canonicalEn: "custard apple",
      aliases: [
        "custard apple", "sugar apple", "annona", "annona squamosa", "balanagar",
        "सीताफळ", "सीताफळाचे झाड", "बालानगर सीताफळ", "गोल्डन सीताफळ",
        "sitafal", "sitaphal", "seetafal", "seetaphal", "sharifa", "balanagar",
        "शरीफा", "सीताफल",
        "સીતાફળ", "sitafal",
        "ಸೀತಾಫಲ", "ಸೀತಾಫಲ ಹಣ್ಣು", "seethaphala",
        "சீதாப்பழம்", "சீதா", "seethapazham",
        "సీతాఫలం", "seethaphalam",
        "আতা", "আতা ফল", "aata",
      ],
    ),

    // 8. Chikoo / Sapota
    const _BotanicalEntry(
      canonicalEn: "chikoo",
      aliases: [
        "chikoo", "chiku", "sapota", "sapodilla", "manilkara", "manilkara zapota", "kalipatti",
        "चिकू", "चिकूचे रोप", "कालीपट्टी चिकू", "क्रिकेट बॉल चिकू",
        "chikoo", "chiku", "chikku", "sapota", "kalipatti",
        "चीकू", "सपोटा",
        "ચીકુ", "કાળીપટ્ટી ચીકુ", "chiku",
        "ಚಿಕ್ಕು", "ಸಪೋಟ", "chikku",
        "சப்போட்டா", "சப்போட்டா பழம்", "sappotta",
        "సపోటా", "sapota",
        "সফেদা", "চিকু", "sofeda",
      ],
    ),

    // 9. Coconut
    const _BotanicalEntry(
      canonicalEn: "coconut",
      aliases: [
        "coconut", "cocos", "cocos nucifera", "txd", "banavali coconut", "dwarf coconut",
        "नारळ", "नारळाचे झाड", "नारळाचे रोप", "बाणवली नारळ", "टी एक्स डी", "प्रताप नारळ",
        "naral", "naaral", "nariyal", "txd", "banavali", "coconut plant",
        "नारियल", "नारियल का पेड़",
        "નારિયેળ", "નાળિયેર", "nariyel", "naliyer",
        "ತೆಂಗು", "ತೆಂಗಿನ ಮರ", "ತೆಂಗಿನಕಾಯಿ", "tengu", "tenginamara",
        "தென்னை", "தென்னை மரம்", "தேங்காய்", "thennai", "thegai",
        "కొబ్బరి", "కొబ్బరి చెట్టు", "kobbari",
        "নারকেল", "নারকেল গাছ", "narkel",
      ],
    ),

    // 10. Drumstick / Moringa
    const _BotanicalEntry(
      canonicalEn: "drumstick",
      aliases: [
        "drumstick", "moringa", "moringa oleifera", "odc drumstick", "pkm drumstick",
        "शेवगा", "शेवग्याचे झाड", "शेवग्याची रोपे", "ओडीसी शेवगा", "पीकेएम शेवगा",
        "shevga", "shevaga", "shewga", "moringa", "sahjan", "munga", "odc", "pkm1",
        "सहजन", "मुंगा", "सहजन की फली",
        "સરગવો", "સરગવાની શીંગ", "saragvo",
        "ನುಗ್ಗೆಕಾಯಿ", "ನುಗ್ಗೆ ಮರ", "nuggekayi", "nugge",
        "முருங்கை", "முருங்கை மரம்", "முருங்கைக்காய்", "murungai",
        "మునగ", "మునగ చెట్టు", "మునగకాయ", "munaga",
        "সজনে", "সজনে ডাঁটা", "sojne",
      ],
    ),

    // 11. Fig
    const _BotanicalEntry(
      canonicalEn: "fig",
      aliases: [
        "fig", "ficus", "ficus carica", "pune fig", "anjeer",
        "अंजीर", "अंजीराचे झाड", "पुणे अंजीर",
        "anjir", "anjeer", "fig plant",
        "अंजीर",
        "અંજીર", "anjir",
        "ಅಂಜೂರ", "ಅಂಜೂರದ ಗಿಡ", "anjoora",
        "அத்தி", "அத்தி மரம்", "அத்திப்பழம்", "athi",
        "అత్తి", "అత్తి పండు", "athi",
        "ডুমুর", "dumur",
      ],
    ),

    // 12. Sweet Lime / Mosambi
    const _BotanicalEntry(
      canonicalEn: "sweet lime",
      aliases: [
        "sweet lime", "mosambi", "mousambi", "citrus limetta",
        "मोसंबी", "मोसंबीचे झाड", "मोसंबीचे रोप",
        "mosambi", "mosumbi", "mousambi", "sweet lemon",
        "मौसमी", "मोसम्मी",
        "મોસંબી", "mosambi",
        "ಮೂಸಂಬಿ", "ಕಿತ್ತಳೆ ಜಾತಿ", "moosambi",
        "சாத்துக்குடி", "சாத்துக்குடி பழம்", "sathukudi",
        "బత్తాయి", "batthayi",
        "মৌসাম্বি", "mousambi",
      ],
    ),

    // 13. Orange / Santra
    const _BotanicalEntry(
      canonicalEn: "orange",
      aliases: [
        "orange", "citrus sinensis", "mandarin", "nagpur orange",
        "संत्रा", "संत्र्याचे झाड", "संत्री", "नागपूर संत्रा",
        "santra", "santre", "santri", "orange plant", "nagpur santra",
        "संतरा", "नारंगी", "नागपुरी संतरा",
        "સંતરા", "નારંગી", "santra",
        "ಕಿತ್ತಳೆ", "ಕಿತ್ತಳೆ ಹಣ್ಣು", "kittale",
        "ஆரஞ்சு", "ஆரஞ்சு பழம்", "orange",
        "నారింజ", "నారింజ పండు", "narinja",
        "কমলালেবু", "কমলা", "komlalebu",
      ],
    ),

    // 14. Amla / Gooseberry
    const _BotanicalEntry(
      canonicalEn: "amla",
      aliases: [
        "amla", "indian gooseberry", "phyllanthus emblica", "krishna amla", "kanchan amla",
        "आवळा", "आवळ्याचे झाड", "कृष्णा आवळा", "कांचन आवळा", "एन ए ७",
        "avla", "aonla", "amla", "aawla", "awla", "gooseberry",
        "आंवला", "आंवले का पेड़",
        "આમળા", "આમળાનું ઝાડ", "aamla",
        "ನೆಲ್ಲಿಕಾಯಿ", "ನೆಲ್ಲಿ ಗಿಡ", "nellikayi",
        "நெல்லிக்காய்", "நெல்லி மரம்", "nellikkai",
        "ఉసిరి", "ఉసిరికాయ", "usiri",
        "আমলকী", "amloki",
      ],
    ),

    // 15. Jamun / Black Plum
    const _BotanicalEntry(
      canonicalEn: "jamun",
      aliases: [
        "jamun", "black plum", "syzygium cumini", "jambolan",
        "जांभूळ", "जांभळाचे झाड", "बहाडोली जांभूळ",
        "jambhul", "jamun", "jaamun", "jambul", "black plum",
        "जामुन", "जामुन का पेड़",
        "જાંબુ", "જાંબુડા", "jambu",
        "ನೇರಳೆ", "ನೇರಳೆ ಹಣ್ಣು", "nerale",
        "நாவல்", "நாவல்பழம்", "naval", "naaval",
        "నేరేడు", "నేరేడు పండు", "neredu",
        "কালো জাম", "জাম", "jam",
      ],
    ),

    // 16. Jackfruit
    const _BotanicalEntry(
      canonicalEn: "jackfruit",
      aliases: [
        "jackfruit", "artocarpus heterophyllus", "kathal",
        "फणस", "फणसाचे झाड", "कापा फणस", "बरका फणस",
        "fanas", "phanas", "kathal", "jackfruit tree",
        "कटहल", "कटहल का पेड़",
        "ફણસ", "fanas",
        "ಹಲಸು", "ಹಲಸಿನ ಹಣ್ಣು", "halasu",
        "பலாப்பழம்", "பலா மரம்", "pala", "palappazham",
        "పనస", "పనసకాయ", "panasa",
        "কাঁঠাল", "kanthal",
      ],
    ),

    // 17. Apple Ber / Jujube
    const _BotanicalEntry(
      canonicalEn: "ber",
      aliases: [
        "ber", "apple ber", "indian jujube", "ziziphus mauritiana",
        "बोर", "बोरीचे झाड", "ॲपल बोर", "थाई ॲपल बोर",
        "bor", "ber", "apple ber", "jujube", "bori",
        "बेर", "एप्पल बेर",
        "બોર", "bor",
        "ಬೋರೆ", "ಬೋರೆ ಹಣ್ಣು", "bore",
        "இலந்தை", "இலந்தைப் பழம்", "ilandhai",
        "రేగు", "రేగు పండు", "regu",
        "কুল", "বরই", "kul",
      ],
    ),

    // 18. Papaya
    const _BotanicalEntry(
      canonicalEn: "papaya",
      aliases: [
        "papaya", "carica papaya", "red lady papaya", "taiwan 786",
        "पपई", "पपईचे झाड", "तैवान रेड लेडी पपई", "रेड लेडी",
        "papai", "papaya", "papita", "red lady", "taiwan 786",
        "पपीता", "पपीते का पौधा",
        "પપૈયા", "papaiya",
        "ಪರಂಗಿ", "ಪಪ್ಪಾಯಿ", "parangi", "pappayi",
        "பப்பாளி", "பப்பாளி மரம்", "pappali",
        "బొప్పాయి", "boppayi",
        "পেঁপে", "pepe",
      ],
    ),

    // 19. Dragon Fruit
    const _BotanicalEntry(
      canonicalEn: "dragon fruit",
      aliases: [
        "dragon fruit", "pitaya", "hylocereus", "kamalam",
        "ड्रॅगन फ्रूट", "ड्रॅगन फ्रुटचे रोप", "कमलम",
        "dragon fruit", "dragon", "kamalam", "pitaya",
        "ड्रैगन फ्रूट", "कमलम",
        "ડ્રેગન ફ્રૂટ", "કમલમ", "dragon fruit",
        "ಡ್ರ್ಯಾಗನ್ ಹಣ್ಣು", "dragon fruit",
        "டிராகன் பழம்", "dragon fruit",
        "డ్రాగన్ ఫ్రూట్", "dragon fruit",
        "ড্রাগন ফল", "dragon fruit",
      ],
    ),

    // 20. Jasmine / Mogra
    const _BotanicalEntry(
      canonicalEn: "jasmine",
      aliases: [
        "jasmine", "mogra", "jasminum", "jasminum sambac", "arabian jasmine", "bela",
        "मोगरा", "मोगऱ्याचे रोप", "बेला मोगरा", "काकडा", "सायली",
        "mogra", "mogara", "jasmine", "chameli", "bela", "sayali",
        "मोगरा", "चमेली", "बेला",
        "મોગરો", "ચમેલી", "mogro",
        "ಮಲ್ಲಿಗೆ", "ಮಲ್ಲಿಗೆ ಹೂ", "mallige",
        "மல்லிகை", "மல்லிகை பூ", "malligai",
        "మల్లె", "మల్లెపువ్వు", "malle",
        "বেলি", "বেলি ফুল", "beli",
      ],
    ),

    // 21. Hibiscus / Jaswand
    const _BotanicalEntry(
      canonicalEn: "hibiscus",
      aliases: [
        "hibiscus", "hibiscus rosa-sinensis", "china rose", "shoe flower",
        "जास्वंद", "जास्वंदीचे रोप", "पुणे जास्वंद", "ऑस्ट्रेलियन जास्वंद",
        "jaswand", "jaswant", "jasvand", "hibiscus", "gudhal", "gudahal",
        "गुड़हल", "गुड़हल का फूल",
        "જાસવંદ", "જાસુદ", "jasund",
        "ದಾಸವಾಳ", "ದಾಸವಾಳ ಹೂ", "dasavala",
        "செம்பருத்தி", "செம்பருத்தி பூ", "sembaruthi",
        "మందార", "మందార పువ్వు", "mandara",
        "জবা", "জবা ফুল", "joba",
      ],
    ),

    // 22. Champa / Plumeria
    const _BotanicalEntry(
      canonicalEn: "champa",
      aliases: [
        "champa", "plumeria", "frangipani", "sonchampa", "nagchampa",
        "चाफा", "सोनचाफा", "नागचाफा", "हिरवा चाफा", "देवचाफा",
        "chafa", "champa", "sonchafa", "sonchampa", "plumeria",
        "चंपा", "सोनचंपा", "नागचंपा",
        "ચંપો", "સોનચંપો", "champo",
        "ಸಂಪಿಗೆ", "ಸೊನ್ನೆ ಸಂಪಿಗೆ", "sampige",
        "சம்பங்கி", "செண்பகம்", "sambangi", "shenbagam",
        "సంపెంగ", "sampenga",
        "চাঁপা", "চাঁপা ফুল", "champa",
      ],
    ),

    // 23. Chrysanthemum / Shevanti
    const _BotanicalEntry(
      canonicalEn: "chrysanthemum",
      aliases: [
        "chrysanthemum", "chrysanthemums", "mums", "guldaudi",
        "शेवंती", "शेवंतीचे रोप", "शेवंतीचे फूल",
        "shevanti", "shewanti", "sewanti", "chrysanthemum", "guldaudi",
        "गुलदाउदी", "गुलदाऊदी",
        "શેવંતી", "શેવંતીનું ફૂલ", "shevanti",
        "ಸೇವಂತಿಗೆ", "ಸೇವಂತಿಗೆ ಹೂ", "sevantige",
        "செவ்வந்தி", "செவ்வந்தி பூ", "sevvanthi",
        "చామంతి", "చామంతి పువ్వు", "chamanthi",
        "চন্দ্রমল্লিকা", "chandromallika",
      ],
    ),

    // 24. Periwinkle / Sadafuli
    const _BotanicalEntry(
      canonicalEn: "periwinkle",
      aliases: [
        "periwinkle", "vinca", "catharanthus roseus", "sadabahar",
        "सदाफुली", "सदाफुलीचे रोप", "सदाबहार",
        "sadafuli", "sadaphuli", "vinca", "sadabahar",
        "सदाबहार",
        "બારમાસી", "barmasi",
        "ಸದಾಪುಷ್ಪ", "sadapushpa",
        "நித்திய கல்யாணி", "nithya kalyani",
        "బిళ్ళ గన్నేరు", "billa ganneru",
        "নয়নতারা", "noyontara",
      ],
    ),

    // 25. Bougainvillea
    const _BotanicalEntry(
      canonicalEn: "bougainvillea",
      aliases: [
        "bougainvillea", "paper flower", "glabra",
        "बोगनवेल", "कागदी फुल", "बोगनविलिया",
        "boganvel", "bougainbel", "bougainvillea",
        "बोगनवेलिया", "कागज का फूल",
        "બોગનવેલ", "boganvel",
        "ಕಾಗದದ ಹೂ", "kagadada hoo",
        "காகிதப்பூ", "kagithapoo",
        "కాగితం పూలు", "kagitham poolu",
        "বাগানবিলাস", "baganbilash",
      ],
    ),

    // 26. Tuberose / Nishigandha
    const _BotanicalEntry(
      canonicalEn: "tuberose",
      aliases: [
        "tuberose", "polianthes tuberosa", "rajnigandha",
        "निशिगंध", "निशिगंधाचे रोप", "रजनीगंधा",
        "nishigandh", "nishigandha", "rajnigandha", "tuberose",
        "रजनीगंधा",
        "રજનીગંધા", "rajnigandha",
        "ರಜನಿಗಂಧ", "ಸುಗಂಧರಾಜ", "sugandharaja",
        "சம்பங்கி", "sambangi",
        "నిషిగంధ", "nishigandha",
        "রজনীগন্ধা", "rojonigondha",
      ],
    ),

    // 27. Night Jasmine / Parijat
    const _BotanicalEntry(
      canonicalEn: "parijat",
      aliases: [
        "parijat", "night jasmine", "nyctanthes arbor-tristis", "harsingar",
        "पारिजात", "पारिजातक", "हरसिंगार",
        "parijat", "parijatak", "harsingar", "night jasmine",
        "पारिजात", "हरसिंगार",
        "પારિજાત", "હરસિંગાર", "parijat",
        "ಪಾರಿಜಾತ", "parijatha",
        "பவழமல்லி", "pavalamalli",
        "పారిజాతం", "parijatham",
        "শিউলি", "শিউলি ফুল", "shiuli",
      ],
    ),

    // 28. Madhumalti
    const _BotanicalEntry(
      canonicalEn: "madhumalti",
      aliases: [
        "madhumalti", "rangoon creeper", "combretum indicum",
        "मधुमालती", "रंगून क्रीपर",
        "madhumalti", "madhumalati", "rangoon creeper",
        "मधुमालती",
        "મધુમાલતી", "madhumalti",
        "ರಂಗೂನ್ ಲತೆ", "madhumalti",
        "ரங்கூன் மல்லி", "rangoon malli",
        "రంగూన్ క్రీపర్", "rangoon creeper",
        "মধুমালতী", "madhumaloti",
      ],
    ),

    // 29. Gulmohar
    const _BotanicalEntry(
      canonicalEn: "gulmohar",
      aliases: [
        "gulmohar", "royal poinciana", "flamboyant", "delonix regia",
        "गुलमोहर", "गुलमोहराचे झाड",
        "gulmohar", "gulmohar tree",
        "गुलमोहर",
        "ગુલમહોર", "gulmohar",
        "ಗುಲ್ಮೋಹರ್", "gulmohar",
        "குல்மோஹர்", "மே தின பூ மரம்", "gulmohar",
        "గుల్మోహర్", "తురాయి", "gulmohar",
        "কৃষ্ণচূড়া", "krishnachura",
      ],
    ),

    // 30. Lotus
    const _BotanicalEntry(
      canonicalEn: "lotus",
      aliases: [
        "lotus", "nelumbo nucifera", "water lily",
        "कमळ", "कमळाचे फूल", "नीलकमळ",
        "kamal", "kamala", "lotus", "water lily",
        "कमल", "कमल का फूल",
        "કમળ", "kamal",
        "ಕಮಲ", "ಕಮಲದ ಹೂ", "kamala",
        "தாமரை", "தாமரை பூ", "thamarai",
        "తామర", "తామర పువ్వు", "thamara",
        "পদ্ম", "পদ্ম ফুল", "podmo",
      ],
    ),

    // 31. Areca Palm
    const _BotanicalEntry(
      canonicalEn: "areca palm",
      aliases: [
        "areca palm", "palm", "dypsis lutescens", "golden cane palm",
        "अरेका पाम", "पाम", "पामचे झाड",
        "areca palm", "areca", "palm", "indoor palm",
        "अरेका पाम", "पाम",
        "અરેકા પામ", "પામ", "areca palm",
        "ಅರೆಕಾ ಪಾಮ್", "areca palm",
        "அரேகா பாம்", "areca palm",
        "అరేకా పామ్", "areca palm",
        "আরেকা পাম", "areca palm",
      ],
    ),

    // 32. Snake Plant
    const _BotanicalEntry(
      canonicalEn: "snake plant",
      aliases: [
        "snake plant", "sansevieria", "mother in law tongue", "dracaena trifasciata",
        "स्नेक प्लांट", "सॅन्सेव्हेरिया",
        "snake plant", "sansevieria", "snake",
        "स्नेक प्लांट",
        "સ્નેક પ્લાન્ટ", "snake plant",
        "ಸ್ನೇಕ್ ಪ್ಲಾಂಟ್", "snake plant",
        "ஸ்னேக் பிளாண்ட்", "snake plant",
        "స్నేక్ ప్లాంట్", "snake plant",
        "স্নেক প্ল্যান্ট", "snake plant",
      ],
    ),

    // 33. Money Plant
    const _BotanicalEntry(
      canonicalEn: "money plant",
      aliases: [
        "money plant", "pothos", "golden pothos", "devil ivy", "epipremnum aureum",
        "मनी प्लांट", "पोथोस", "मनीप्लांट",
        "money plant", "pothos", "money",
        "मनी प्लांट",
        "મની પ્લાન્ટ", "money plant",
        "ಮನಿ ಪ್ಲಾಂಟ್", "money plant",
        "மணி பிளாண்ட்", "money plant",
        "మనీ ప్లాంట్", "money plant",
        "মানি প্ল্যান্ট", "money plant",
      ],
    ),

    // 34. Rubber Plant
    const _BotanicalEntry(
      canonicalEn: "rubber plant",
      aliases: [
        "rubber plant", "ficus elastica", "rubber tree",
        "रबर प्लांट", "रबरचे रोप",
        "rubber plant", "rubber", "ficus elastica",
        "रबर प्लांट",
        "રબર પ્લાન્ટ", "rubber plant",
        "ರಬ್ಬರ್ ಪ್ಲಾಂಟ್", "rubber plant",
        "ரப்பர் பிளாண்ட்", "rubber plant",
        "రబ్బర్ ప్లాంట్", "rubber plant",
        "রবার প্ল্যান্ট", "rubber plant",
      ],
    ),

    // 35. ZZ Plant
    const _BotanicalEntry(
      canonicalEn: "zz plant",
      aliases: [
        "zz plant", "zamioculcas", "zamioculcas zamiifolia", "zanzibar gem",
        "झेड प्लांट", "झीझी प्लांट", "झेडझेड प्लांट",
        "zz plant", "zz", "zhizhi", "zamioculcas",
        "ज़ीज़ी प्लांट", "जेड जेड प्लांट",
        "ઝેડ ઝેડ પ્લાન્ટ", "zz plant",
        "ಝಡ್ ಪ್ಲಾಂಟ್", "zz plant",
        "இசட் இசட் பிளாண்ட்", "zz plant",
        "జెడ్ ప్లాంట్", "zz plant",
        "জিজি প্ল্যান্ট", "zz plant",
      ],
    ),

    // 36. Tomato
    const _BotanicalEntry(
      canonicalEn: "tomato",
      aliases: [
        "tomato", "tomatoes", "solanum lycopersicum", "tamatar",
        "टोमॅटो", "टोमॅटोची रोपे", "अभिनव टोमॅटो",
        "tomato", "tamatar", "tomata", "abhinav tomato",
        "टमाटर", "टमाटर का पौधा",
        "ટામેટા", "ટામેટાં", "tameta",
        "ಟೊಮೆಟೊ", "ಟೊಮ್ಯಾಟೊ", "tomato",
        "தக்காளி", "தக்காளி செடி", "thakkali",
        "టమోటా", "టమాట", "tamota",
        "টমেটো", "টমেটো গাছ", "tometo",
      ],
    ),

    // 37. Chilli
    const _BotanicalEntry(
      canonicalEn: "chilli",
      aliases: [
        "chilli", "chili", "chillies", "capsicum", "capsicum annuum", "green chilli", "jwala",
        "मिरची", "मिरचीची रोपे", "ज्वाला मिरची", "हिरवी मिरची", "लवंगी मिरची",
        "mirchi", "mirch", "chilli", "chili", "jwala", "lavangi", "hari mirch",
        "मिर्च", "हरी मिर्च", "ज्वाला मिर्च",
        "મરચા", "તીખા મરચા", "marcha",
        "ಮೆಣಸಿನಕಾಯಿ", "ಹಸಿರು ಮೆಣಸಿನಕಾಯಿ", "menasinakayi",
        "மிளகாய்", "பச்சை மிளகாய்", "milagai",
        "మిరపకాయ", "పచ్చి మిర్చి", "mirapakaya",
        "লঙ্কা", "কাঁচা লঙ্কা", "lonka",
      ],
    ),

    // 38. Brinjal / Eggplant
    const _BotanicalEntry(
      canonicalEn: "brinjal",
      aliases: [
        "brinjal", "eggplant", "aubergine", "solanum melongena",
        "वांगी", "वांग्याची रोपे", "मांजरी गोटा वांगी", "काटेरी वांगी",
        "vangi", "vaangi", "baingan", "bengan", "brinjal", "eggplant", "manjari gota",
        "बैंगन", "बैंगन का पौधा",
        "રીંગણ", "રીંગણા", "ringan",
        "ಬದನೆಕಾಯಿ", "ಬದನೆ ಗಿಡ", "badanekayi",
        "கத்தரிக்காய்", "கத்தரி செடி", "katharikai",
        "వంకాయ", "వంకాయ చెట్టు", "vankaya",
        "বেগুন", "বেগুন গাছ", "begun",
      ],
    ),

    // 39. Coriander
    const _BotanicalEntry(
      canonicalEn: "coriander",
      aliases: [
        "coriander", "cilantro", "coriandrum sativum", "dhaniya",
        "कोथिंबीर", "कोथिंबिरीचे बी", "धणे",
        "kothimbir", "kothmir", "dhaniya", "coriander", "dhana",
        "धनिया", "हरा धनिया",
        "ધાણા", "કોથમરી", "dhana", "kothmiri",
        "ಕೊತ್ತಂಬರಿ", "ಕೊತ್ತಂಬರಿ ಬೀಜ", "kothambari",
        "கொத்தமல்லி", "மல்லி தழை", "kothamalli",
        "కొత్తిమీర", "కొత్తిమీర విత్తనాలు", "kotthimeera",
        "ধনেপাতা", "ধনে", "dhone",
      ],
    ),

    // 40. Spinach
    const _BotanicalEntry(
      canonicalEn: "spinach",
      aliases: [
        "spinach", "spinacia oleracea", "palak",
        "पालक", "पालकाची रोपे", "पालकाचे बी",
        "palak", "paalak", "spinach",
        "पालक", "पालक का साग",
        "પાલક", "palak",
        "ಪಾಲಕ್", "ಪಾಲಕ್ ಸೊಪ್ಪು", "palak",
        "பசலைக்கீரை", "பசலை", "pasalaikeerai",
        "పాలకూర", "palakoora",
        "পালং শাক", "পালং", "palong",
      ],
    ),

    // 41. Fenugreek
    const _BotanicalEntry(
      canonicalEn: "fenugreek",
      aliases: [
        "fenugreek", "trigonella foenum-graecum", "methi",
        "मेथी", "मेथीचे बी", "कसुरी मेथी",
        "methi", "fenugreek", "kasuri methi",
        "मेथी", "कसूरी मेथी",
        "મેથી", "methi",
        "ಮೆಂತೆ", "ಮೆಂತೆ ಸೊಪ್ಪು", "mente",
        "வெந்தயம்", "வெந்தயக்கீரை", "vendhayam",
        "మెంతులు", "మెంతికూర", "menthulu",
        "মেথি", "মেথি শাক", "methi",
      ],
    ),

    // 42. Onion
    const _BotanicalEntry(
      canonicalEn: "onion",
      aliases: [
        "onion", "onions", "allium cepa", "pyaz",
        "कांदा", "कांद्याची रोपे", "कांदा रोप", "फुर्सुंगी कांदा",
        "kanda", "kaanda", "pyaz", "pyaaz", "onion seedlings", "fursungi",
        "प्याज", "प्याज की पौध",
        "ડુંગળી", "કાંદા", "dungli",
        "ಈರುಳ್ಳಿ", "ಈರುಳ್ಳಿ ಗಿಡ", "eerulli",
        "வெங்காயம்", "வெங்காய நாற்று", "vengayam",
        "ఉల్లిపాయ", "ఉల్లి నారు", "ullipaya",
        "পেঁয়াজ", "পেঁয়াজ চারা", "peyaj",
      ],
    ),

    // 43. Ginger
    const _BotanicalEntry(
      canonicalEn: "ginger",
      aliases: [
        "ginger", "zingiber officinale", "adrak",
        "आले", "आल्याचे बेणे", "अद्रक",
        "ale", "adrak", "ginger", "sunth",
        "अदरक", "अदरक की गांठ",
        "આદુ", "aadu",
        "ಶುಂಠಿ", "shunti",
        "இஞ்சி", "injie",
        "అల్లం", "allam",
        "আদা", "ada",
      ],
    ),

    // 44. Turmeric
    const _BotanicalEntry(
      canonicalEn: "turmeric",
      aliases: [
        "turmeric", "curcuma longa", "haldi", "salem",
        "हळद", "हळदीचे बेणे", "सेलम हळद",
        "halad", "haldi", "turmeric", "salem halad",
        "हल्दी", "हल्दी की गांठ",
        "હળદર", "haldar",
        "ಅರಿಶಿನ", "arishina",
        "மஞ்சள்", "manjal",
        "పసుపు", "pasupu",
        "হলুদ", "holud",
      ],
    ),

    // 45. Holy Basil / Tulsi
    const _BotanicalEntry(
      canonicalEn: "tulsi",
      aliases: [
        "tulsi", "holy basil", "ocimum", "ocimum tenuiflorum", "krishna tulsi", "rama tulsi",
        "तुळस", "तुळशीचे रोप", "कृष्ण तुळस", "राम तुळस",
        "tulas", "tulasi", "tulsi", "holy basil", "krishna tulsi", "rama tulsi",
        "तुलसी", "श्याम तुलसी", "राम तुलसी",
        "તુલસી", "તુલસીનો છોડ", "tulsi",
        "ತುಳಸಿ", "ತುಳಸಿ ಗಿಡ", "krishna thulasi", "thulasi",
        "துளசி", "துளசி செடி", "thulasi",
        "తులసి", "తులసి మొక్క", "thulasi",
        "তুলসী", "তুলসী গাছ", "tulshi",
      ],
    ),

    // 46. Aloe Vera
    const _BotanicalEntry(
      canonicalEn: "aloe vera",
      aliases: [
        "aloe vera", "aloe", "aloe barbadensis miller", "gheekumari",
        "कोरफड", "कोरफडीचे रोप", "एलोव्हेरा",
        "korfad", "korphad", "aloe vera", "aloevera", "ghritkumari", "gheekumari",
        "घृतकुमारी", "ग्वारपाठा", "एलोवेरा",
        "એલોવેરા", "કુંવારપાઠું", "kuvarpathu",
        "ಲೋಳೆಸರ", "ಲೋಳೆಸರದ ಗಿಡ", "lolesara",
        "சோற்றுக்கற்றாழை", "கற்றாழை", "katrazhai",
        "కలబంద", "kalabanda",
        "ঘৃতকুমারী", "অ্যালোভেরা", "ghritokumari",
      ],
    ),

    // 47. Neem
    const _BotanicalEntry(
      canonicalEn: "neem",
      aliases: [
        "neem", "azadirachta indica", "indian lilac",
        "कडुलिंब", "कडुलिंबाचे झाड", "कडुनिंब",
        "kadulimb", "kadu limb", "neem", "nim", "neem tree",
        "नीम", "नीम का पेड़",
        "લીમડો", "કડવો લીમડો", "limdo",
        "ಬೇವು", "ಬೇವಿನ ಮರ", "bevu",
        "வேம்பு", "வேப்ப மரம்", "veppamaram", "vembhu",
        "వేప", "వేప చెట్టు", "vepa",
        "নিম", "নিম গাছ", "neem",
      ],
    ),

    // 48. Teak
    const _BotanicalEntry(
      canonicalEn: "teak",
      aliases: [
        "teak", "teak wood", "tectona grandis", "sagwan", "saag",
        "सागवान", "सागवानाचे झाड", "साग",
        "sagwan", "saag", "sag", "teak", "teakwood",
        "सागौन", "सागौन का पेड़",
        "સાગ", "સાગનું ઝાડ", "sag",
        "ತೇಗ", "ತೇಗದ ಮರ", "thega",
        "தேக்கு", "தேக்கு மரம்", "thekku",
        "టేకు", "టేకు చెట్టు", "teku",
        "সেগুন", "সেগুন গাছ", "segun",
      ],
    ),

    // 49. Bamboo
    const _BotanicalEntry(
      canonicalEn: "bamboo",
      aliases: [
        "bamboo", "bambusa", "bambusa vulgaris", "giant bamboo",
        "बांबू", "बांबूची रोपे", "मानवेल बांबू", "काटेरी बांबू",
        "bambu", "baambu", "bamboo", "baans", "manvel",
        "बांस", "बांस का पौधा",
        "વાંસ", "વાંસનું ઝાડ", "vans",
        "ಬಿದಿರು", "ಬಿದಿರಿನ ಮರ", "bidiru",
        "மூங்கில்", "மூங்கில் மரம்", "moongil",
        "వెదురు", "వెదురు చెట్టు", "veduru",
        "বাঁশ", "বাঁশ গাছ", "bansh",
      ],
    ),

    // 50. Sandalwood
    const _BotanicalEntry(
      canonicalEn: "sandalwood",
      aliases: [
        "sandalwood", "santalum album", "chandan", "white sandalwood",
        "चंदन", "चंदनाचे झाड", "पांढरा चंदन", "रक्तचंदन",
        "chandan", "sandalwood", "sandlewood", "shwet chandan", "rakta chandan",
        "चंदन", "सफेद चंदन",
        "ચંદન", "chandan",
        "ಶ್ರೀಗಂಧ", "ಶ್ರೀಗಂಧದ ಮರ", "shrigandha",
        "சந்தனம்", "சந்தன மரம்", "chandanam",
        "గంధపు చెట్టు", "చందనం", "chandanam",
        "চন্দন", "শ্বেত চন্দন", "chondon",
      ],
    ),

    // 51. Cashew
    const _BotanicalEntry(
      canonicalEn: "cashew",
      aliases: [
        "cashew", "anacardium occidentale", "kaju",
        "काजू", "काजूचे झाड", "वेंगुर्ला काजू",
        "kaju", "kaaju", "cashew", "vengurla kaju",
        "काजू", "काजू का पेड़",
        "કાજુ", "kaju",
        "ಗೇರು", "ಗೋಡಂಬಿ ಮರ", "geru", "godambi",
        "முந்திரி", "முந்திரி மரம்", "munthiri",
        "జీడిమామిడి", "jeedimamidi",
        "কাজু বাদাম", "কাজু", "kaju",
      ],
    ),

    // 52. Banana
    const _BotanicalEntry(
      canonicalEn: "banana",
      aliases: [
        "banana", "musa", "cavendish", "grand naine", "g9",
        "केळी", "केळीची रोपे", "जी ९ केळी", "ग्रँड नैन",
        "keli", "kela", "banana", "g9", "grand naine",
        "केला", "केले का पौधा", "जी 9",
        "કેળા", "કેળ", "kela",
        "ಬಾಳೆ", "ಬಾಳೆ ಗಿಡ", "bale",
        "வாழை", "வாழை மரம்", "vazhai",
        "అరటి", "అరటి చెట్టు", "arati",
        "কলা", "কলা গাছ", "kola",
      ],
    ),

    // 53. Grapes
    const _BotanicalEntry(
      canonicalEn: "grapes",
      aliases: [
        "grapes", "grape", "vitis vinifera", "thompson seedless", "sharad seedless",
        "द्राक्षे", "द्राक्षाचे बेणे", "द्राक्ष", "तासगाव द्राक्षे",
        "draksha", "draksh", "angoor", "angur", "grapes", "thompson", "tasgaon",
        "अंगूर", "अंगूर की बेल",
        "દ્રાક્ષ", "draksh",
        "ದ್ರಾಕ್ಷಿ", "ದ್ರಾಕ್ಷಿ ಗಿಡ", "drakshi",
        "திராட்சை", "திராட்சை கொடி", "thiratchai",
        "ద్రాక్ష", "ద్రాక్ష తీగ", "draksha",
        "আঙ্গুর", "আঙ্গুর গাছ", "angur",
      ],
    ),

    // 54. Curry Leaves
    const _BotanicalEntry(
      canonicalEn: "curry leaves",
      aliases: [
        "curry leaves", "curry leaf", "murraya koenigii", "sweet neem",
        "कढीपत्ता", "कढीपत्त्याचे रोप", "कढीपत्ता",
        "kadipatta", "kadi patta", "curry leaves", "curry patta", "meetha neem",
        "कढ़ी पत्ता", "मीठा नीम",
        "મીઠો લીમડો", "કડિપત્તો", "mitho limdo",
        "ಕರಿಬೇವು", "ಕರಿಬೇವಿನ ಗಿಡ", "karibevu",
        "கருவேப்பிலை", "கறிவேப்பிலை", "karuveppilai",
        "కరివేపాకు", "karivepaku",
        "কারিপাতা", "karipata",
      ],
    ),

    // 55. Okra / Bhindi
    const _BotanicalEntry(
      canonicalEn: "okra",
      aliases: [
        "okra", "ladies finger", "ladyfinger", "abelmoschus esculentus", "bhindi",
        "भेंडी", "भेंडीची रोपे", "भेंडीचे बी",
        "bhendi", "bhindi", "okra", "ladies finger",
        "भिंडी", "भिंडी का पौधा",
        "ભીંડા", "bhinda",
        "ಬೆಂಡೆಕಾಯಿ", "ಬೆಂಡೆ ಗಿಡ", "bendekayi",
        "வெண்டைக்காய்", "வெண்டை செடி", "vendaikkai",
        "బెండకాయ", "bendakaya",
        "ঢ্যাঁড়শ", "ভেন্ডি", "dherosh",
      ],
    ),

    // 56. Gerbera
    const _BotanicalEntry(
      canonicalEn: "gerbera",
      aliases: [
        "gerbera", "gerbera daisy", "transvaal daisy",
        "जरबेरा", "जरबेरा रोप",
        "gerbera", "jarbera",
        "जरबेरा",
        "જરબેરા", "gerbera",
        "ಜರ್ಬೆರಾ", "gerbera",
        "ஜெர்பரா", "gerbera",
        "జెర్బెరా", "gerbera",
        "জারবেরা", "gerbera",
      ],
    ),
  ];

  /// Category synonyms across Indian and international terminology
  static final Map<String, List<String>> _categorySynonyms = {
    "फुलझाडे": [
      "फूल", "फुल", "फुलझाडे", "फुले", "flower", "flowers", "flowering", "flwer",
      "phool", "fuljhade", "ful", "ફૂલ", "હೂವು", "மலர்", "பூ", "పూలు", "ফুল",
    ],
    "फळझाडे": [
      "फळ", "फळे", "फळझाडे", "फल", "फलों", "fruit", "fruits", "fruit tree", "fruit trees",
      "fal", "phal", "faljhade", "ફળ", "ಹಣ್ಣು", "பழம்", "పండ్లు", "ফল",
    ],
    "शोभेची झाडे": [
      "शोभेची", "शोभेची झाडे", "सजावटी", "सजावट", "indoor", "ornamental", "houseplant",
      "houseplants", "show", "shobhechi", "indoor plants", "outdoor plants",
      "શણગાર", "અલંકાર", "ಅಲಂಕಾರ", "அலங்கார", "అలంకార", "শোভাবর্ধক",
    ],
    "भाजीपाला रोपे": [
      "भाजीपाला", "भाजीपाला रोपे", "भाजी", "सब्जी", "सब्जियां", "vegetable", "vegetables",
      "veg", "sabji", "sabzi", "bhaji", "शाकभाજી", "ತರಕಾರಿ", "காய்கறி", "కూరగాయలు", "সবজি",
    ],
    "शेतीची झाडे": [
      "शेतीची", "शेतीची झाडे", "शेती", "कृषी", "लाकूड", "लकड़ी", "timber", "agro", "farm",
      "wood", "forestry", "shetichya", "કૃષિ", "ಕೃಷಿ", "விவசாய", "వ్యవసాయ", "কৃষি",
    ],
    "खते व कुंडी": [
      "खते", "कुंडी", "खते व कुंडी", "खाद", "गमले", "fertilizer", "fertilizers", "pot",
      "pots", "manure", "kundi", "khad", "gamla", "खाતર", "કૂંડા", "ಗೊಬ್ಬರ", "ಕುಂಡ",
      "உரம்", "தொட்டி", "ఎరువు", "కుండీ", "সার", "টব",
    ],
    "बियाणे": [
      "बियाणे", "बीज", "seed", "seeds", "beej", "biyane", "બીજ", "ಬೀಜ", "விதை", "విత్తనాలు", "বীজ",
    ],
    "औषधी वनस्पती": [
      "औषधी", "औषधी वनस्पती", "जड़ी बूटी", "medicinal", "ayurvedic", "herbal",
      "aushadhi", "ayurveda", "herb", "herbs", "ઔષધીય", "ಔಷಧೀಯ", "மூலிகை", "మూలిక", "ভেষজ",
    ],
  };

  /// Common Maharashtra / Indian city, district, and nursery business terms across English and Marathi scripts
  static final Map<String, List<String>> _locationAndNurserySynonyms = {
    "सांगली": ["sangli", "sangali", "सांगली"],
    "कोल्हापूर": ["kolhapur", "कोल्हापूर"],
    "पुणे": ["pune", "poona", "पुणे"],
    "सातारा": ["satara", "सातारा"],
    "सोलापूर": ["solapur", "sholapur", "सोलापूर"],
    "मिरज": ["miraj", "meeraj", "मिरज"],
    "तासगाव": ["tasgaon", "tasgao", "तासगाव"],
    "इस्लामपूर": ["islampur", "urunkar", "इस्लामपूर"],
    "कराड": ["karad", "कराड"],
    "इचलकरंजी": ["ichalkaranji", "इचलकरंजी"],
    "जयसिंगपूर": ["jaysingpur", "jaysinghpur", "जयसिंगपूर"],
    "शिरोळ": ["shirol", "शिरोळ"],
    "हातकणंगले": ["hatkanangale", "हातकणंगले"],
    "पलूस": ["palus", "पलूस"],
    "कडेगाव": ["kadegaon", "कडेगाव"],
    "कवठे महांकाळ": ["kavathe mahankal", "कवठे महांकाळ"],
    "जत": ["jath", "जत"],
    "आटपाडी": ["atpadi", "आटपाडी"],
    "खानापूर": ["khanapur", "विटा", "vita", "खानापूर"],
    "रत्नागिरी": ["ratnagiri", "रत्नागिरी"],
    "सिंधुदुर्ग": ["sindhudurg", "सिंधुदुर्ग"],
    "नाशिक": ["nashik", "nasik", "नाशिक"],
    "नागपूर": ["nagpur", "नागपूर"],
    "मुंबई": ["mumbai", "bombay", "मुंबई"],
    "ठाणे": ["thane", "ठाणे"],
    "छत्रपती संभाजीनगर": ["aurangabad", "sambhajinagar", "औरंगाबाद", "संभाजीनगर"],
    "अहिल्यानगर": ["ahmednagar", "ahilyanagar", "अहमदनगर", "अहिल्यानगर"],
    "नर्सरी": ["nursery", "ropevatika", "नर्सरी", "रोपवाटिका"],
    "पाटील": ["patil", "पाटील"],
    "हायटेक": ["hitech", "hi-tech", "हायटेक"],
    "शेत": ["farm", "शेत", "फार्म"],
    "कृषी": ["krishi", "कृषी", "agro", "ॲग्रो"],
  };

  /// Clean & normalize a string by trimming, lowercasing, and removing diacritics/punctuation
  static String normalize(String input) {
    if (input.isEmpty) return "";
    var s = input.trim().toLowerCase();
    // Normalize Devanagari nuktas & variations
    s = s.replaceAll("ज़", "ज").replaceAll("फ़", "फ").replaceAll("ड़", "ड").replaceAll("ढ़", "ढ");
    // Normalize repetitive phonetic vowels (e.g. "aamba" -> "amba", "gulaab" -> "gulab")
    return s;
  }

  /// Extracts meaningful query tokens, removing common conversational filler words
  static List<String> extractQueryTokens(String query) {
    final clean = normalize(query);
    if (clean.isEmpty) return [];

    final tokens = clean
        .split(RegExp(r'[\s,\.\-_/\\+]+'))
        .map((t) => t.trim())
        .where((t) => t.length > 1)
        .toList();

    if (tokens.isEmpty) return [clean];

    // Filter out stopwords unless that's all the user typed
    final filtered = tokens.where((t) => !_stopWords.contains(t)).toList();
    return filtered.isNotEmpty ? filtered : tokens;
  }

  /// Builds a complete multilingual expansion set for a given search query.
  /// If the user searched "amba", this includes ["amba", "आंबा", "mango", "mangifera", "aam", "केरी", ...].
  /// If the user searched "rose", this includes ["rose", "गुलाब", "gulab", "roja", "rosa", ...].
  static Set<String> getSearchExpansions(String query) {
    final Set<String> expansions = {};
    final normQuery = normalize(query);
    if (normQuery.isEmpty) return expansions;

    expansions.add(normQuery);

    final tokens = extractQueryTokens(query);
    for (final t in tokens) {
      expansions.add(t);
    }

    // Check Botanical Database
    for (final entry in _botanicalDatabase) {
      bool matched = false;
      for (final alias in entry.aliases) {
        final normAlias = normalize(alias);
        if (normQuery == normAlias || normQuery.contains(normAlias) || normAlias.contains(normQuery)) {
          matched = true;
          break;
        }
        for (final t in tokens) {
          if (normAlias == t || (t.length >= 3 && normAlias.contains(t))) {
            matched = true;
            break;
          }
        }
        if (matched) break;
      }

      if (matched) {
        expansions.add(entry.canonicalEn);
        for (final alias in entry.aliases) {
          expansions.add(normalize(alias));
        }
      }
    }

    // Check Category Synonyms
    for (final entry in _categorySynonyms.entries) {
      bool catMatched = false;
      for (final syn in entry.value) {
        final normSyn = normalize(syn);
        if (normQuery == normSyn || normQuery.contains(normSyn) || normSyn.contains(normQuery)) {
          catMatched = true;
          break;
        }
        for (final t in tokens) {
          if (normSyn == t || (t.length >= 3 && normSyn.contains(t))) {
            catMatched = true;
            break;
          }
        }
        if (catMatched) break;
      }

      if (catMatched) {
        expansions.add(entry.key); // Canonical Marathi category
        for (final syn in entry.value) {
          expansions.add(normalize(syn));
        }
      }
    }

    // Check Location & Nursery Synonyms
    for (final entry in _locationAndNurserySynonyms.entries) {
      bool locMatched = false;
      for (final syn in entry.value) {
        final normSyn = normalize(syn);
        if (normQuery == normSyn || normQuery.contains(normSyn) || normSyn.contains(normQuery)) {
          locMatched = true;
          break;
        }
        for (final t in tokens) {
          if (normSyn == t || (t.length >= 3 && normSyn.contains(t))) {
            locMatched = true;
            break;
          }
        }
        if (locMatched) break;
      }

      if (locMatched) {
        expansions.add(entry.key);
        for (final syn in entry.value) {
          expansions.add(normalize(syn));
        }
      }
    }

    return expansions;
  }

  /// Compiles all searchable keywords, translations, and nursery details of a plant into an indexed text blob
  static String buildPlantSearchCorpus(Plant plant, Nursery? nursery) {
    final buffer = StringBuffer();

    void add(String? val) {
      if (val != null && val.trim().isNotEmpty) {
        buffer.write(" ");
        buffer.write(val.trim().toLowerCase());
      }
    }

    // Plant names & synonyms
    add(plant.nameMr);
    add(plant.nameEn);
    add(plant.getName(AppLanguage.mr));
    add(plant.getName(AppLanguage.en));
    add(plant.getName(AppLanguage.hi));
    add(plant.getName(AppLanguage.gu));
    add(plant.getName(AppLanguage.kn));
    add(plant.getName(AppLanguage.ta));
    add(plant.scientificName);

    // Categories
    add(plant.category);
    add(plant.subcategory);

    // Expand known botanical aliases for the plant's own names
    for (final entry in _botanicalDatabase) {
      final pMr = plant.nameMr.toLowerCase();
      final pEn = plant.nameEn.toLowerCase();
      bool isMatch = false;

      for (final alias in entry.aliases) {
        final normAlias = normalize(alias);
        if (pMr.contains(normAlias) || pEn.contains(normAlias)) {
          isMatch = true;
          break;
        }
      }

      if (isMatch) {
        add(entry.canonicalEn);
        for (final alias in entry.aliases) {
          add(alias);
        }
      }
    }

    // Expand category synonyms for this plant
    for (final entry in _categorySynonyms.entries) {
      if (plant.category.toLowerCase().contains(entry.key.toLowerCase())) {
        for (final syn in entry.value) {
          add(syn);
        }
      }
    }

    // Varieties
    for (final v in plant.varieties) {
      add(v.varietyName);
      add(v.varietyNameEn);
      add(v.getName(AppLanguage.mr));
      add(v.getName(AppLanguage.en));
      add(v.note);
      add(v.noteEn);
    }

    // Specifications
    add(plant.plantAge);
    add(plant.plantHeight);
    add(plant.potSize);
    add(plant.potType);
    add(plant.description);
    add(plant.descriptionEn);

    // Nursery Info (Allows searching by nursery name or city e.g. "Patil Nursery", "Sangli", "Kolhapur")
    if (nursery != null) {
      add(nursery.nurseryName);
      add(nursery.nurseryNameEn);
      add(nursery.ownerName);
      add(nursery.ownerNameEn);
      add(nursery.city);
      add(nursery.cityEn);
      add(nursery.district);
      add(nursery.address);
      add(nursery.addressEn);
      for (final spec in nursery.specialties) {
        add(spec);
      }

      // Expand location and business synonyms (e.g. "सांगली" -> "sangli", "पाटील" -> "patil")
      final nText = "${nursery.nurseryName} ${nursery.city} ${nursery.district} ${nursery.address}".toLowerCase();
      for (final entry in _locationAndNurserySynonyms.entries) {
        if (nText.contains(entry.key.toLowerCase())) {
          for (final syn in entry.value) {
            add(syn);
          }
        }
      }
    }

    return buffer.toString();
  }

  /// Determines if a plant and its nursery match a multilingual search query.
  /// Handles:
  /// - Cross-lingual matches (searched in English, matched Marathi plant; or vice versa)
  /// - Hinglish / Marathish transliteration (e.g. "amba" -> matches "आंबा" & "Mango")
  /// - Other scripts (Hindi, Gujarati, Kannada, Tamil, etc.)
  /// - Substring & multi-token matching (e.g. "kesar amba", "sangli rose", "patil mango")
  static bool matches({
    required Plant plant,
    required Nursery? nursery,
    required String query,
  }) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return true;

    final corpus = buildPlantSearchCorpus(plant, nursery);
    final normCorpus = normalize(corpus);

    // 1. Direct contains check
    final normQuery = normalize(cleanQuery);
    if (normCorpus.contains(normQuery)) {
      return true;
    }

    // 2. Query Expansions check (synonyms, transliterations across all languages)
    final expansions = getSearchExpansions(cleanQuery);
    for (final exp in expansions) {
      if (exp.length >= 2 && normCorpus.contains(exp)) {
        return true;
      }
    }

    // 3. Multi-token check: Every non-stopword query token must find a match
    final tokens = extractQueryTokens(cleanQuery);
    if (tokens.length > 1) {
      bool allTokensMatched = true;
      for (final token in tokens) {
        final tokenExpansions = getSearchExpansions(token);
        bool tokenFound = normCorpus.contains(token);
        if (!tokenFound) {
          for (final exp in tokenExpansions) {
            if (exp.length >= 2 && normCorpus.contains(exp)) {
              tokenFound = true;
              break;
            }
          }
        }
        if (!tokenFound) {
          allTokensMatched = false;
          break;
        }
      }
      if (allTokensMatched) return true;
    }

    return false;
  }
}
