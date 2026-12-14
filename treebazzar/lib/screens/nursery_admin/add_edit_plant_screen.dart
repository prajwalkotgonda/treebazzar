import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../l10n/plant_translation_helper.dart';
import '../../models/plant_model.dart';
import '../../providers/tree_bazzar_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/language_switch_button.dart';

/// 🌿 Tree Bazaar – Multi-Product Batch Entry Form (Dynamic Responsive Card Flow)
/// 
/// Supports adding 1 or multiple products at once:
/// - Default starts with 2 forms (उत्पादन 1 & उत्पादन 2)
/// - Tap "+ आणखी उत्पादन जोडा" to dynamically add as many as needed
/// - Trash icon (🗑️) to delete any unwanted form
/// - Responsive side-by-side (Price & Stock) fitting all mobile screens
class AddEditPlantScreen extends StatefulWidget {
  final String nurseryId;
  final Plant? existingPlant;
  final String? initialCategory;
  final String? initialSubcategory;

  const AddEditPlantScreen({
    super.key,
    required this.nurseryId,
    this.existingPlant,
    this.initialCategory,
    this.initialSubcategory,
  });

  @override
  State<AddEditPlantScreen> createState() => _AddEditPlantScreenState();
}

class _CategoryMeta {
  final String key;
  final String nameMr;
  final String nameEn;
  final String emoji;
  final IconData icon;
  final Color accentColor;
  final List<String> commonUnits;
  final List<String> popularItems;
  final String nameHintMr;
  final String nameHintEn;
  final String packHintMr;
  final String packHintEn;
  final String descHintMr;
  final String descHintEn;
  final bool isServiceCategory;

  const _CategoryMeta({
    required this.key,
    required this.nameMr,
    required this.nameEn,
    required this.emoji,
    required this.icon,
    required this.accentColor,
    required this.commonUnits,
    required this.popularItems,
    this.nameHintMr = "",
    this.nameHintEn = "",
    this.packHintMr = "",
    this.packHintEn = "",
    this.descHintMr = "",
    this.descHintEn = "",
    this.isServiceCategory = false,
  });
}

/// Represents the form state of a single product card
class _ProductFormItem {
  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController stockController;
  final TextEditingController descriptionController;
  final TextEditingController wholesalePriceController;
  final TextEditingController minWholesaleQtyController;
  final TextEditingController unitController;
  final FocusNode unitFocusNode;
  String presetUnit;
  String selectedUnit;
  bool isAvailable;
  bool showWholesale;
  XFile? pickedImageFile;
  String currentImageUrl;
  String? existingPlantId;

  _ProductFormItem({
    String name = "",
    String price = "",
    String stock = "",
    String description = "",
    String wholesalePrice = "",
    String minWholesaleQty = "",
    String packDetail = "",
    this.presetUnit = "",
    String? effectiveUnit,
    this.isAvailable = true,
    this.showWholesale = false,
    this.currentImageUrl = "",
    this.existingPlantId,
  })  : nameController = TextEditingController(text: name),
        priceController = TextEditingController(text: price),
        stockController = TextEditingController(text: stock),
        descriptionController = TextEditingController(text: description),
        wholesalePriceController = TextEditingController(text: wholesalePrice),
        minWholesaleQtyController = TextEditingController(text: minWholesaleQty),
        unitController = TextEditingController(text: packDetail),
        unitFocusNode = FocusNode(),
        selectedUnit = effectiveUnit ?? (packDetail.trim().isNotEmpty ? packDetail.trim() : presetUnit);

  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    wholesalePriceController.dispose();
    minWholesaleQtyController.dispose();
    unitController.dispose();
    unitFocusNode.dispose();
  }
}

class _AddEditPlantScreenState extends State<AddEditPlantScreen> {
  final _formKey = GlobalKey<FormState>();

  // 7 Official Tree Bazaar Categories
  static const List<_CategoryMeta> _categories = [
    _CategoryMeta(
      key: "nursery_plants",
      nameMr: "रोपवाटिका, नर्सरी व रोपे उत्पादक",
      nameEn: "Nursery & Plants Producer",
      emoji: "🌿",
      icon: Icons.local_florist_rounded,
      accentColor: Color(0xFF1E5631),
      commonUnits: ["रोप", "कलम", "कुंडी", "पिशवी"],
      nameHintMr: "उदा. केशर आंबा कलम, देशी गुलाब, सागवान...",
      nameHintEn: "e.g. Kesar Mango Graft, Rose, Teak...",
      packHintMr: "उंची / पिशवी साईज लिहा (उदा. २ फूट, ८x१० पिशवी)",
      packHintEn: "Height / Bag size (optional, e.g. 2 ft, 8x10 bag)",
      descHintMr: "उदा. १ वर्ष वयाचे निरोगी कलम, २ फूट उंची, उत्तम वाढ...",
      descHintEn: "e.g. 1 year healthy graft, 2 ft height...",
      popularItems: [
        "केशर आंबा कलम",
        "दशहरी आंबा कलम",
        "सरदार (L-49) पेरू",
        "तैवान पिंक पेरू",
        "कागदी लिंबू",
        "चिकू (क्रिकेट बॉल)",
        "भगवा डाळिंब",
        "सागवान रोपे",
        "शेवगा (ओडीसी)",
        "सोनचाफा",
        "देशी गुलाब",
        "मोगरा",
      ],
    ),
    _CategoryMeta(
      key: "tissue_culture",
      nameMr: "टिश्युकल्चर लॅब / वनस्पती",
      nameEn: "Tissue Culture Lab & Plants",
      emoji: "🔬",
      icon: Icons.biotech_rounded,
      accentColor: Color(0xFF00838F),
      commonUnits: ["रोप", "ट्रे", "बॉटल"],
      nameHintMr: "उदा. जी-९ केळी, बांबू, डाळिंब टिश्युकल्चर...",
      nameHintEn: "e.g. G-9 Banana, Bamboo, Pomegranate TC...",
      packHintMr: "ट्रे / बॉटल प्रमाण लिहा (उदा. १०४ कॅव्हिटी, ५०० मिली)",
      packHintEn: "Tray / Bottle spec (optional, e.g. 104 cavity, 500ml)",
      descHintMr: "उदा. सेकंडरी हार्डनिंग झालेली रोगमुक्त व एकसारखी रोपे...",
      descHintEn: "e.g. Secondary hardened disease-free uniform plants...",
      popularItems: [
        "जी-९ केळी टिश्युकल्चर",
        "साग टिश्युकल्चर",
        "बांबू (मानवेल)",
        "डाळिंब टिश्युकल्चर",
        "ऊस टिश्युकल्चर बेणे",
        "स्ट्रॉबेरी टिश्युकल्चर",
      ],
    ),
    _CategoryMeta(
      key: "cocopeat",
      nameMr: "कोकोपीट उत्पादक",
      nameEn: "Cocopeat Producer",
      emoji: "🥥",
      icon: Icons.grass_rounded,
      accentColor: Color(0xFF5D4037),
      commonUnits: ["ग्रॅम", "किलो", "नग"],
      nameHintMr: "उदा. लो EC कोकोपीट ब्लॉक, कॉईर फायबर, पॉटींग मिक्स...",
      nameHintEn: "e.g. Low EC Cocopeat Block, Coir Fiber, Potting Mix...",
      packHintMr: "वजन / साईज लिहा (उदा. ५ किलो, २५ किलो, ६५० ग्रॅम)",
      packHintEn: "Weight / Size (optional, e.g. 5 kg, 25 kg, 650g)",
      descHintMr: "उदा. Low EC < 0.5, वॉश केलेले, ७० लिटर विस्तार क्षमता...",
      descHintEn: "e.g. Low EC < 0.5, washed, 70L expansion...",
      popularItems: [
        "५ किलो ब्लॉक (Low EC < 0.5)",
        "५ किलो ब्लॉक (High EC)",
        "६५० ग्रॅम कोकोपीट ब्रिकेट",
        "कोकोपीट कॉईन / डिस्क",
        "वाश केलेले कोकोपीट",
        "बफर्ड कोकोपीट (Buffered)",
      ],
    ),
    _CategoryMeta(
      key: "seeds_producer",
      nameMr: "बियाणे, खते आणि औषधे",
      nameEn: "Seeds, Fertilizers & Pesticides",
      emoji: "🌱",
      icon: Icons.grain_rounded,
      accentColor: Color(0xFF2E7D32),
      commonUnits: ["पाकीट", "बॉटल", "किलो", "ग्रॅम", "लिटर"],
      nameHintMr: "उदा. टोमॅटो बियाणे, १९:१९:१९ खत, कीटकनाशक...",
      nameHintEn: "e.g. Tomato Seeds, 19:19:19 Fertilizer, Pesticide...",
      packHintMr: "पॅक वजन लिहा (उदा. १० ग्रॅम, ५०० मिली, १ किलो)",
      packHintEn: "Pack weight / volume (optional, e.g. 10g, 500ml, 1kg)",
      descHintMr: "उदा. ८५%+ उगवण क्षमता, वापरण्याचे प्रमाण २ मिली/लिटर...",
      descHintEn: "e.g. 85%+ germination, dosage 2ml/L...",
      popularItems: [
        "टोमॅटो हायब्रिड बियाणे",
        "मिरची हायब्रिड बियाणे",
        "वांगी बियाणे (मांजरी गोटा)",
        "कांदा बियाणे (फुले समर्थ)",
        "झेंडू बियाणे (कलकत्ता ऑरेंज)",
        "शेवगा बियाणे (PKM-1)",
        "पपई बियाणे (तैवान ७८६)",
        "१९:१९:१९ विद्राव्य खत",
        "१२:६१:०० खत",
        "सेंद्रिय खत / शेणखत",
        "बुरशीनाशक / कीटकनाशक औषध",
      ],
    ),
    _CategoryMeta(
      key: "nursery_trays",
      nameMr: "नर्सरी ट्रे उत्पादक",
      nameEn: "Nursery Tray Producer",
      emoji: "📦",
      icon: Icons.grid_view_rounded,
      accentColor: Color(0xFF0277BD),
      commonUnits: ["ट्रे", "बंडल", "नग"],
      nameHintMr: "उदा. १०४ कॅव्हिटी प्रोट्रे, ९८ कॅव्हिटी ट्रे...",
      nameHintEn: "e.g. 104 Cavity Protray, 98 Cavity Tray...",
      packHintMr: "कॅव्हिटी / जाडी लिहा (उदा. १०४ कॅव्हिटी, १० ट्रे बंडल)",
      packHintEn: "Cavities / Thickness (optional, e.g. 104 cavity, 0.8mm)",
      descHintMr: "उदा. 0.8mm व्हर्जिन मटेरियल, टिकाऊ व मजबूत ट्रे...",
      descHintEn: "e.g. 0.8mm virgin plastic, durable & reusable...",
      popularItems: [
        "१०४ कॅव्हिटी प्रोट्रे (0.8mm)",
        "९८ कॅव्हिटी प्रोट्रे",
        "७२ कॅव्हिटी प्रोट्रे",
        "५० कॅव्हिटी प्रोट्रे",
        "१२६ कॅव्हिटी ट्रे",
        "हाय-डेन्सिटी व्हर्जिन प्लॅस्टिक ट्रे",
      ],
    ),
    _CategoryMeta(
      key: "machinery_equipment",
      nameMr: "नर्सरी मशिनरी व उपकरणे उत्पादक",
      nameEn: "Machinery & Equipment Producer",
      emoji: "⚙️",
      icon: Icons.precision_manufacturing_rounded,
      accentColor: Color(0xFFE65100),
      commonUnits: ["नग", "सेट", "किट"],
      nameHintMr: "उदा. बॅटरी स्प्रेअर पंप, बॅग फिलिंग मशिन, कटर...",
      nameHintEn: "e.g. Battery Sprayer, Bag Filling Machine, Cutter...",
      packHintMr: "क्षमता / मॉडेल लिहा (उदा. १६ लिटर पंप, १ HP मोटर)",
      packHintEn: "Capacity / Model (optional, e.g. 16L Pump, 1 HP)",
      descHintMr: "उदा. १ वर्ष वॉरंटी, स्टेनलेस स्टील, रिचार्जेबल बॅटरी...",
      descHintEn: "e.g. 1 year warranty, stainless steel, rechargeable...",
      popularItems: [
        "नर्सरी बॅग फिलिंग मशिन",
        "ऑटोमॅटिक सीडिंग मशिन",
        "हायड्रॉलिक स्प्रेअर पंप",
        "ग्राफ्टिंग कटर व प्रुनर",
        "शेडनेट क्लिप्स (१०० नग)",
        "फॉगर व मिस्टिंग सिस्टीम किट",
      ],
    ),
    _CategoryMeta(
      key: "soil_water_testing",
      nameMr: "माती व पाणी परीक्षण लॅब",
      nameEn: "Soil & Water Testing Labs",
      emoji: "🧪",
      icon: Icons.science_rounded,
      accentColor: Color(0xFF6A1B9A),
      commonUnits: ["नमुना", "चाचणी", "पॅकेज"],
      nameHintMr: "उदा. संपूर्ण माती आरोग्य तपासणी, पाणी क्षारता चाचणी...",
      nameHintEn: "e.g. Complete Soil Health Test, Water Salinity Test...",
      packHintMr: "तपशील लिहा (उदा. १२ घटक तपासणी, २ दिवसांत रिपोर्ट)",
      packHintEn: "Details (optional, e.g. 12 parameters, 2-day report)",
      descHintMr: "उदा. pH, EC, NPK व सूक्ष्म अन्नद्रव्ये तपासणी आणि खत सल्ला...",
      descHintEn: "e.g. pH, EC, NPK & micronutrient report with fertilizer plan...",
      isServiceCategory: true,
      popularItems: [
        "संपूर्ण माती आरोग्य तपासणी",
        "शेती पाणी क्षारता व pH चाचणी",
        "माती सूक्ष्म अन्नद्रव्य पॅकेज",
        "सॉईल EC व सेंद्रिय कर्ब चाचणी",
      ],
    ),
  ];

  static const List<String> _containerUnitWords = [
    "ब्लॉक", "बॅग", "वीट", "पाकीट", "पॅकेट", "बॉटल",
    "ट्रे", "बंडल", "नग", "रोप", "कलम", "कुंडी", "पिशवी",
    "सेट", "किट", "नमुना", "चाचणी", "पॅकेज",
    "ग्रॅम", "किलो", "लिटर", "मिली",
    "bag", "block", "brick", "pack", "packet", "bottle",
    "tray", "bundle", "piece", "pcs", "plant", "pot", "set", "kit", "test", "sample",
    "kg", "gm", "g", "ml", "ltr", "l",
  ];

  String _resolveEffectiveUnit(String preset, String typed) {
    final cleanTyped = typed.trim();
    if (cleanTyped.isEmpty) return preset;
    if (preset.isEmpty) return cleanTyped;
    final lowerTyped = cleanTyped.toLowerCase();
    if (lowerTyped.contains(preset.toLowerCase())) return cleanTyped;
    for (final w in _containerUnitWords) {
      final escaped = RegExp.escape(w);
      if (RegExp('(^|\\s|\\d)$escaped(\$|\\s)').hasMatch(lowerTyped)) {
        return cleanTyped;
      }
    }
    return "$cleanTyped $preset";
  }

  // Dynamic Multi-Product List
  late List<_ProductFormItem> _products;
  late _CategoryMeta _selectedCategory;
  final bool _deliveryAvailable = true;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPlant;
    _selectedCategory = _resolveInitialCategory(p?.category ?? widget.initialCategory);
    final defaultUnit = _selectedCategory.commonUnits.isNotEmpty
        ? _selectedCategory.commonUnits.first
        : "";

    if (p != null) {
      // Editing single existing product
      final firstVar = p.varieties.isNotEmpty ? p.varieties.first : null;
      final priceVal = firstVar != null && firstVar.price > 0 ? firstVar.price.toInt().toString() : "";
      final stockVal = firstVar != null ? firstVar.stockCount.toString() : "";
      final initialUnit = (firstVar?.note?.trim().isNotEmpty == true)
          ? firstVar!.note!.trim()
          : (firstVar?.varietyName.trim().isNotEmpty == true ? firstVar!.varietyName.trim() : defaultUnit);

      String matchedPreset = "";
      String packDetail = "";
      if (initialUnit.isEmpty) {
        matchedPreset = defaultUnit;
      } else if (_selectedCategory.commonUnits.contains(initialUnit)) {
        matchedPreset = initialUnit;
      } else {
        for (final u in _selectedCategory.commonUnits) {
          if (initialUnit.endsWith(" $u")) {
            matchedPreset = u;
            packDetail = initialUnit.substring(0, initialUnit.length - u.length).trim();
            break;
          }
        }
        if (matchedPreset.isEmpty) {
          packDetail = initialUnit;
        }
      }

      _products = [
        _ProductFormItem(
          name: p.nameMr.isNotEmpty ? p.nameMr : p.nameEn,
          price: priceVal,
          stock: stockVal,
          description: p.description,
          wholesalePrice: p.wholesalePrice != null && p.wholesalePrice! > 0 ? p.wholesalePrice!.toInt().toString() : "",
          minWholesaleQty: p.minWholesaleQty != null && p.minWholesaleQty! > 0 ? p.minWholesaleQty!.toString() : "",
          packDetail: packDetail,
          presetUnit: matchedPreset,
          effectiveUnit: initialUnit.isNotEmpty ? initialUnit : defaultUnit,
          isAvailable: p.isActive,
          showWholesale: p.wholesalePrice != null && p.wholesalePrice! > 0,
          currentImageUrl: p.imageUrl,
          existingPlantId: p.id,
        ),
      ];
    } else {
      // Adding new: By default show 2 forms as requested (उत्पादन 1 & उत्पादन 2)
      _products = [
        _ProductFormItem(presetUnit: defaultUnit),
        _ProductFormItem(presetUnit: defaultUnit),
      ];
    }
  }

  void _addProductForm() {
    final defaultUnit = _selectedCategory.commonUnits.isNotEmpty
        ? _selectedCategory.commonUnits.first
        : "";
    setState(() {
      _products.add(_ProductFormItem(presetUnit: defaultUnit));
    });
  }

  void _removeProductForm(int index) {
    if (_products.length <= 1) return;
    setState(() {
      final removed = _products.removeAt(index);
      removed.dispose();
    });
  }

  _CategoryMeta _resolveInitialCategory(String? rawCategory) {
    if (rawCategory == null || rawCategory.trim().isEmpty) {
      return _categories.first;
    }
    final clean = rawCategory.trim().toLowerCase();
    for (final c in _categories) {
      if (c.key == clean ||
          c.nameMr.toLowerCase() == clean ||
          c.nameEn.toLowerCase() == clean ||
          clean.contains(c.key) ||
          c.nameMr.toLowerCase().contains(clean) ||
          c.nameEn.toLowerCase().contains(clean)) {
        return c;
      }
    }
    if (clean.contains("कोकोपीट") || clean.contains("cocopeat")) return _categories[2];
    if (clean.contains("बियाणे") || clean.contains("seed") || clean.contains("खत") || clean.contains("fertilizer") || clean.contains("औषध") || clean.contains("pesticide")) return _categories[3];
    if (clean.contains("ट्रे") || clean.contains("tray")) return _categories[4];
    if (clean.contains("मशिन") || clean.contains("equipment") || clean.contains("machinery")) return _categories[5];
    if (clean.contains("टिश्यू") || clean.contains("tissue")) return _categories[1];
    if (clean.contains("माती") || clean.contains("testing") || clean.contains("पाणी")) return _categories[6];

    return _categories.first;
  }

  @override
  void dispose() {
    for (final item in _products) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, int productIndex) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _products[productIndex].pickedImageFile = picked;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _showImageSourceDialog(S s, int productIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.t("फोटो कसा जोडायचा आहे?", "Choose Photo Source"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B432A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.t("कॅमेरा किंवा गॅलरी निवडा", "Select Camera or Gallery"),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                tileColor: const Color(0xFFF9FBF9),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.photo_camera_rounded, color: Color(0xFF1E5631), size: 22),
                ),
                title: Text(
                  s.t("कॅमेरा फोटो काढा (Use Camera)", "Use Camera (Take Photo)"),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
                ),
                subtitle: Text(
                  s.t("थेट मोबाईल कॅमेऱ्याने फोटो काढा", "Take photo directly with camera"),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera, productIndex);
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                tileColor: const Color(0xFFF9FBF9),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F2FD),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: Color(0xFF1565C0), size: 22),
                ),
                title: Text(
                  s.t("गॅलरीमधून निवडा (Choose Gallery)", "Choose from Gallery"),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
                ),
                subtitle: Text(
                  s.t("मोबाईल गॅलरीमधील फोटो अपलोड करा", "Upload photo from device gallery"),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery, productIndex);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    final provider = Provider.of<TreeBazzarProvider>(context, listen: false);
    final s = provider.s;

    // Filter valid items: skip completely untouched items if at least one item has content
    final validItems = <_ProductFormItem>[];
    for (int i = 0; i < _products.length; i++) {
      final item = _products[i];
      final name = item.nameController.text.trim();
      final price = item.priceController.text.trim();
      final stock = item.stockController.text.trim();
      final desc = item.descriptionController.text.trim();
      final isUntouched = name.isEmpty && price.isEmpty && stock.isEmpty && desc.isEmpty && item.pickedImageFile == null;

      if (isUntouched && _products.length > 1) {
        continue; // Skip untouched empty card
      }

      if (name.isEmpty) {
        _showErrorSnackBar(s.t("उत्पादन ${i + 1} चे नाव आवश्यक आहे (*)", "Product ${i + 1} name is required (*)"));
        return;
      }
      if (price.isEmpty) {
        _showErrorSnackBar(s.t("उत्पादन ${i + 1} चा दर भरा (*)", "Product ${i + 1} price is required (*)"));
        return;
      }
      validItems.add(item);
    }

    if (validItems.isEmpty) {
      _showErrorSnackBar(s.t("कृपया किमान एका उत्पादनाची माहिती भरा (*)", "Please fill details for at least one product (*)"));
      return;
    }

    setState(() {
      _isUploadingImage = true;
    });

    // Show attractive high-tech saving loader dialog
    _showSavingDialog(context, s);

    try {
      final effectiveNurseryId = widget.nurseryId.isNotEmpty
          ? widget.nurseryId
          : (provider.loggedInOwnerNursery?.id ?? "nursery_default");

      // Parallel high-speed upload for all selected images
      await Future.wait(validItems.asMap().entries.map((entry) async {
        final index = entry.key;
        final item = entry.value;
        if (item.pickedImageFile != null) {
          final isEditing = widget.existingPlant != null && item.existingPlantId != null;
          final plantId = isEditing
              ? item.existingPlantId!
              : "plant_${DateTime.now().millisecondsSinceEpoch}_${index + 1}";
          final uploaded = await StorageService.uploadPlantImage(
            file: item.pickedImageFile!,
            nurseryId: effectiveNurseryId,
            plantId: plantId,
          );
          if (uploaded.isNotEmpty) {
            item.currentImageUrl = uploaded;
          }
        }
      }));

      int savedCount = 0;
      for (int i = 0; i < validItems.length; i++) {
        final item = validItems[i];
        final finalImageUrl = item.currentImageUrl;
        final isEditing = widget.existingPlant != null && item.existingPlantId != null;
        final plantId = isEditing
            ? item.existingPlantId!
            : "plant_${DateTime.now().millisecondsSinceEpoch}_${savedCount + 1}";

        final price = double.tryParse(item.priceController.text.trim()) ?? 0.0;
        final rawStock = item.stockController.text.trim();
        final stock = rawStock.isEmpty && _selectedCategory.isServiceCategory
            ? 50
            : (int.tryParse(rawStock) ?? 0);
        final fallbackUnit = _selectedCategory.commonUnits.isNotEmpty
            ? _selectedCategory.commonUnits.first
            : "";
        final resolvedUnit = _resolveEffectiveUnit(item.presetUnit, item.unitController.text);
        final unit = resolvedUnit.isNotEmpty
            ? resolvedUnit
            : (item.selectedUnit.isNotEmpty ? item.selectedUnit : fallbackUnit);

        final primaryName = item.nameController.text.trim();
        final transMap = PlantTranslationHelper.resolveAll(primaryName);
        final nameMr = transMap[AppLanguage.mr]?.isNotEmpty == true ? transMap[AppLanguage.mr]! : primaryName;
        final nameEn = transMap[AppLanguage.en]?.isNotEmpty == true ? transMap[AppLanguage.en]! : primaryName;

        final wsPrice = item.showWholesale && item.wholesalePriceController.text.trim().isNotEmpty
            ? double.tryParse(item.wholesalePriceController.text.trim())
            : null;
        final minWsQty = item.showWholesale && item.minWholesaleQtyController.text.trim().isNotEmpty
            ? int.tryParse(item.minWholesaleQtyController.text.trim())
            : null;

        final varieties = [
          PlantVariety(
            varietyName: unit.isNotEmpty ? unit : "Standard",
            price: price,
            inStock: item.isAvailable && stock > 0,
            stockCount: stock,
            note: unit,
          ),
        ];

        final plantData = Plant(
          id: plantId,
          nurseryId: effectiveNurseryId,
          nameMr: nameMr.isNotEmpty ? nameMr : primaryName,
          nameEn: nameEn.isNotEmpty ? nameEn : primaryName,
          category: _selectedCategory.nameMr,
          categoryId: _selectedCategory.key,
          subcategory: _selectedCategory.nameEn,
          description: item.descriptionController.text.trim(),
          descriptionEn: item.descriptionController.text.trim(),
          imageUrl: finalImageUrl,
          varieties: varieties,
          isActive: item.isAvailable,
          wholesalePrice: wsPrice,
          minWholesaleQty: minWsQty,
          deliveryAvailable: _deliveryAvailable,
          updatedAt: DateTime.now(),
        );

        if (isEditing) {
          provider.updatePlant(plantData);
        } else {
          provider.addPlant(plantData);
        }
        savedCount++;
      }

      provider.addSpecialtyToNursery(
        nurseryId: effectiveNurseryId,
        specialty: _selectedCategory.nameMr,
        categoryId: _selectedCategory.key,
      );

      if (mounted) {
        // Dismiss loading dialog
        Navigator.of(context, rootNavigator: true).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    savedCount > 1
                        ? s.t("$savedCount उत्पादने यशस्वीरीत्या जोडली गेली!", "$savedCount products added successfully!")
                        : s.t("उत्पादन यशस्वीरीत्या जोडले गेले!", "Product added successfully!"),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF1E5631),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        _showErrorSnackBar(s.t("उत्पादन सेव्ह करताना एरर आली: $e", "Error saving product: $e"));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  void _showSavingDialog(BuildContext context, S s) {
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1E5631).withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E5631)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  s.t("माहिती जलद सेव्ह होत आहे...", "Saving Super Fast..."),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E5631),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  s.t(
                    "फोटो उच्च गुणवत्तेत कॉम्प्रेस करून क्लाऊडला सुरक्षित साठवला जात आहे...",
                    "Compressing photo with crystal clear quality & saving to cloud...",
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade600,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    minHeight: 5,
                    backgroundColor: Color(0xFFE8F5E9),
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TreeBazzarProvider>(context);
    final s = provider.s;
    final isEditing = widget.existingPlant != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1B432A), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? s.t("उत्पादन संपादन करा", "Edit Product") : s.t("नवीन उत्पादन नोंदणी", "Add Product"),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchButton(isSegmented: false),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
            children: [
              // 🌿 Category Badge Header (Clean & Clear)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD6E3D8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _selectedCategory.accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_selectedCategory.icon, size: 18, color: _selectedCategory.accentColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.t("श्रेणी / कॅटेगरी", "Category"),
                            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            _selectedCategory.nameMr,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Dynamic Cards: उत्पादन 1, उत्पादन 2, etc.
              for (int i = 0; i < _products.length; i++) ...[
                _buildProductCard(s, _products[i], i),
                const SizedBox(height: 12),
              ],

              // ➕ Add Another Product Button (Clean & prominent)
              if (!isEditing) ...[
                InkWell(
                  onTap: _addProductForm,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2E7D32), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_rounded, color: Color(0xFF1E5631), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          s.t("+ आणखी उत्पादन जोडा (सर्व उत्पादने जोडा)", "+ Add More Products"),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E5631),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomSubmitBar(s, isEditing),
    );
  }

  /// 📦 Individual Product Card matching Reference Image 2
  Widget _buildProductCard(S s, _ProductFormItem item, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD6E3D8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷️ Top Header: [ ❶ उत्पादन 1 ] ---------------- [ 🗑️ ]
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E5631),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  "${index + 1}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                s.t("उत्पादन ${index + 1}", "Product ${index + 1}"),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B432A),
                ),
              ),
              const Spacer(),
              if (_products.length > 1)
                IconButton(
                  onPressed: () => _removeProductForm(index),
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFD32F2F), size: 22),
                  tooltip: s.t("उत्पादन काढा", "Delete product"),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. उत्पादनाचे / सेवेचे नाव *
          Text(
            _selectedCategory.isServiceCategory
                ? s.t("चाचणी / सेवेचे नाव *", "Test / Service Name *")
                : s.t("उत्पादनाचे नाव *", "Product Name *"),
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: item.nameController,
            style: const TextStyle(fontSize: 13.5),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.menu_rounded, size: 18, color: Color(0xFF2E6A38)),
              hintText: s.t(
                _selectedCategory.nameHintMr.isNotEmpty
                    ? _selectedCategory.nameHintMr
                    : "उदा. केशर आंबा, 5 किलो कोकोपीट...",
                _selectedCategory.nameHintEn.isNotEmpty
                    ? _selectedCategory.nameHintEn
                    : "e.g. Kesar Mango, 5kg Cocopeat...",
              ),
              hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
              filled: true,
              fillColor: const Color(0xFFF9FBF9),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Color(0xFF1E5631), width: 1.4),
              ),
            ),
          ),

          // Quick-Tap Popular Item Suggestions for this category
          if (widget.existingPlant == null && _selectedCategory.popularItems.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 28,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedCategory.popularItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (ctx, chipIdx) {
                  final suggestion = _selectedCategory.popularItems[chipIdx];
                  final isUsed = item.nameController.text.trim() == suggestion;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        item.nameController.text = suggestion;
                        item.nameController.selection = TextSelection.collapsed(offset: suggestion.length);
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isUsed ? const Color(0xFF1E5631) : const Color(0xFFF0F5F1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isUsed ? const Color(0xFF1E5631) : const Color(0xFFD6E3D8),
                        ),
                      ),
                      child: Text(
                        suggestion,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isUsed ? FontWeight.bold : FontWeight.w500,
                          color: isUsed ? Colors.white : const Color(0xFF2E6A38),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Multi-Language translation preview if query matches helper
          _buildMultilingualPreview(s, item),

          // ── Unit & Packing Selector (विक्रीचे एकक व पॅकिंग) ─────────────────
          if (_selectedCategory.commonUnits.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  s.t("विक्रीचे एकक व पॅकिंग *", "Unit & Packing *"),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
                ),
                if (item.selectedUnit.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      "(${item.selectedUnit})",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1E5631)),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _selectedCategory.commonUnits.map((u) {
                final isSelected = item.presetUnit == u ||
                    (item.presetUnit.isEmpty &&
                        item.unitController.text.trim().isEmpty &&
                        u == _selectedCategory.commonUnits.first);
                return _buildUnitChip(
                  label: u,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      item.presetUnit = u;
                      item.selectedUnit = _resolveEffectiveUnit(u, item.unitController.text);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('custom_unit_field_$index'),
              controller: item.unitController,
              focusNode: item.unitFocusNode,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF1B432A)),
              onChanged: (val) {
                setState(() {
                  item.selectedUnit = _resolveEffectiveUnit(item.presetUnit, val);
                });
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.straighten_rounded, size: 19, color: Color(0xFF2E6A38)),
                hintText: s.t(
                  _selectedCategory.packHintMr.isNotEmpty
                      ? _selectedCategory.packHintMr
                      : "साईज / वजन लिहा (ऐच्छिक, उदा. ५ किलो)",
                  _selectedCategory.packHintEn.isNotEmpty
                      ? _selectedCategory.packHintEn
                      : "Size / Weight (optional, e.g. 5 kg)",
                ),
                hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400, fontWeight: FontWeight.normal),
                filled: true,
                fillColor: const Color(0xFFF9FBF9),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(color: Color(0xFF1E5631), width: 1.4),
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),

          // 2. Responsive Side-by-Side Row: दर (₹) * and उपलब्ध साठा / प्रमाण * (Matching exact design)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: दर (₹) *
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.selectedUnit.isNotEmpty
                          ? "${s.t("दर (₹) *", "Price (₹) *")} / ${item.selectedUnit}"
                          : s.t("दर (₹) *", "Price (₹) *"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: item.priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
                      decoration: InputDecoration(
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 10, right: 6),
                          child: Icon(Icons.currency_rupee_rounded, size: 20, color: Color(0xFF1E5631)),
                        ),
                        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 0),
                        hintText: s.t("उदा. 150", "e.g. 150"),
                        hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF9E9E9E), fontWeight: FontWeight.normal),
                        filled: true,
                        fillColor: const Color(0xFFF9FBF9),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          borderSide: BorderSide(color: Color(0xFF1E5631), width: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Right: उपलब्ध साठा / दैनिक क्षमता *
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedCategory.isServiceCategory
                          ? (item.selectedUnit.isNotEmpty
                              ? "${s.t("दैनिक क्षमता", "Daily Slots")} (${item.selectedUnit})"
                              : s.t("दैनिक क्षमता", "Daily Slots"))
                          : (item.selectedUnit.isNotEmpty
                              ? "${s.t("उपलब्ध साठा / प्रमाण *", "Stock / Quantity *")} (${item.selectedUnit})"
                              : s.t("उपलब्ध साठा / प्रमाण *", "Stock / Quantity *")),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: item.stockController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B432A)),
                      decoration: InputDecoration(
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 10, right: 6),
                          child: Icon(Icons.inventory_2_outlined, size: 20, color: Color(0xFF1E5631)),
                        ),
                        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 0),
                        hintText: _selectedCategory.isServiceCategory
                            ? s.t("उदा. 20", "e.g. 20")
                            : s.t("उदा. 100", "e.g. 100"),
                        hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF9E9E9E), fontWeight: FontWeight.normal),
                        filled: true,
                        fillColor: const Color(0xFFF9FBF9),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          borderSide: BorderSide(color: Color(0xFF1E5631), width: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 3. Wholesale Checkbox
          InkWell(
            onTap: () {
              setState(() {
                item.showWholesale = !item.showWholesale;
              });
            },
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                Icon(
                  item.showWholesale ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  size: 18,
                  color: const Color(0xFF1E5631),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.t("मोठ्या ऑर्डर्ससाठी होलसेल दर द्यायचा आहे?", "Add bulk / wholesale price?"),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E5631)),
                  ),
                ),
              ],
            ),
          ),
          if (item.showWholesale) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: item.wholesalePriceController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: s.t("होलसेल दर (₹)", "Wholesale Price"),
                      prefixText: "₹ ",
                      filled: true,
                      fillColor: const Color(0xFFF9FBF9),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: item.minWholesaleQtyController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: s.t("किमान प्रमाण", "Min Qty"),
                      hintText: s.t("उदा. ५०", "e.g. 50"),
                      filled: true,
                      fillColor: const Color(0xFFF9FBF9),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),

          // 4. उत्पादनाचा / साहित्याचा फोटो *
          Text(
            s.t("उत्पादनाचा / साहित्याचा फोटो *", "Product Photo *"),
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
          ),
          const SizedBox(height: 5),
          _buildItemPhotoBox(s, item, index),
          const SizedBox(height: 10),

          // उत्पादनाची माहिती / वैशिष्ट्ये (ऐच्छिक)
          Text(
            _selectedCategory.isServiceCategory
                ? s.t("चाचणीची माहिती / वैशिष्ट्ये (ऐच्छिक)", "Test Details / Features (Optional)")
                : s.t("उत्पादनाची माहिती (उत्पादनाचे वर्णन / तपशील - ऐच्छिक)", "Product Description / Features (Optional)"),
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF2E6A38)),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: item.descriptionController,
            maxLines: 2,
            minLines: 1,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              hintText: s.t(
                _selectedCategory.descHintMr.isNotEmpty
                    ? _selectedCategory.descHintMr
                    : "उदा. 100% शुद्ध जात, उत्तम दर्जा, ताजे उत्पादन...",
                _selectedCategory.descHintEn.isNotEmpty
                    ? _selectedCategory.descHintEn
                    : "e.g. 100% pure variety, fresh stock...",
              ),
              hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              filled: true,
              fillColor: const Color(0xFFF9FBF9),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFD6E3D8)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
                borderSide: BorderSide(color: Color(0xFF1E5631), width: 1.4),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  /// 🏷️ Reusable unit chip for preset and custom unit options
  Widget _buildUnitChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? unselectedIcon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E5631) : const Color(0xFFF0F5F1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF1E5631) : const Color(0xFFC8E6C9),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF1E5631).withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_circle_rounded, size: 14, color: Colors.white),
              const SizedBox(width: 4),
            ] else if (unselectedIcon != null) ...[
              Icon(unselectedIcon, size: 14, color: const Color(0xFF2E6A38)),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF2E6A38),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 📸 Compact Photo Picker Box inside individual product card
  Widget _buildItemPhotoBox(S s, _ProductFormItem item, int index) {
    final hasPickedImage = item.pickedImageFile != null;
    final hasExistingImage = item.currentImageUrl.isNotEmpty;
    final hasImage = hasPickedImage || hasExistingImage;

    if (hasImage) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FBF9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC8E6C9)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 48,
                height: 48,
                child: hasPickedImage
                    ? (kIsWeb
                        ? Image.network(
                            item.pickedImageFile!.path,
                            fit: BoxFit.cover,
                            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                          )
                        : Image.file(File(item.pickedImageFile!.path), fit: BoxFit.cover))
                    : Image.network(
                        item.currentImageUrl,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPickedImage ? item.pickedImageFile!.name : s.t("फोटो सेव्ह केलेला आहे", "Image uploaded"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E5631)),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showImageSourceDialog(s, index),
                        child: Text(
                          s.t("बदला (Change)", "Change"),
                          style: const TextStyle(fontSize: 11, color: Color(0xFF1E5631), fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            item.pickedImageFile = null;
                            item.currentImageUrl = "";
                          });
                        },
                        child: Text(
                          s.t("काढा (Remove)", "Remove"),
                          style: const TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => _showImageSourceDialog(s, index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FBF9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF1E5631), size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.t("फोटो जोडा (कॅमेरा किंवा गॅलरी निवडा)", "Add Photo (Camera or Gallery)"),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E5631)),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF1E5631)),
          ],
        ),
      ),
    );
  }

  /// 🌐 Multi-language preview for typed plant name
  Widget _buildMultilingualPreview(S s, _ProductFormItem item) {
    final query = item.nameController.text.trim();
    if (query.isEmpty) return const SizedBox.shrink();

    final translationMap = PlantTranslationHelper.resolveAll(query);
    final mrVal = translationMap[AppLanguage.mr] ?? "";
    final enVal = translationMap[AppLanguage.en] ?? "";
    final hiVal = translationMap[AppLanguage.hi] ?? "";
    final guVal = translationMap[AppLanguage.gu] ?? "";
    final knVal = translationMap[AppLanguage.kn] ?? "";
    final taVal = translationMap[AppLanguage.ta] ?? "";
    final teVal = translationMap[AppLanguage.te] ?? "";
    final bnVal = translationMap[AppLanguage.bn] ?? "";

    final isDifferentMarathi = mrVal.isNotEmpty && mrVal.toLowerCase() != query.toLowerCase();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.translate_rounded, size: 14, color: Color(0xFF2E7D32)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  s.t("सर्व भाषांमध्ये आपोआप नाव तयार झाले:", "Auto translated to all languages:"),
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (mrVal.isNotEmpty) _buildLangChip("मराठी: ", mrVal),
              if (enVal.isNotEmpty) _buildLangChip("English: ", enVal),
              if (hiVal.isNotEmpty) _buildLangChip("हिंदी: ", hiVal),
              if (guVal.isNotEmpty) _buildLangChip("ગુજરાતી: ", guVal),
              if (knVal.isNotEmpty) _buildLangChip("ಕನ್ನಡ: ", knVal),
              if (taVal.isNotEmpty) _buildLangChip("தமிழ்: ", taVal),
              if (teVal.isNotEmpty) _buildLangChip("తెలుగు: ", teVal),
              if (bnVal.isNotEmpty) _buildLangChip("বাংলা: ", bnVal),
            ],
          ),
          if (isDifferentMarathi) ...[
            const SizedBox(height: 6),
            InkWell(
              onTap: () {
                setState(() {
                  item.nameController.text = mrVal;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      "मराठीत नाव: $mrVal वापरा (टॅप करा)",
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLangChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFD6E3D8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1E5631))),
        ],
      ),
    );
  }

  /// 🚀 Bottom Sticky Footer Action Bar (Reliably pinned on all mobile screens & safe areas)
  Widget _buildBottomSubmitBar(S s, bool isEditing) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        border: const Border(
          top: BorderSide(color: Color(0xFFE2E7DE), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.t("रद्द / मागे जा", "Cancel / Back"),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isUploadingImage ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E5631),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: _isUploadingImage
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                            SizedBox(width: 10),
                            Text("सेव्ह होत आहे...", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(isEditing ? Icons.save_rounded : Icons.check_circle_rounded, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  isEditing
                                      ? s.t("बदल सेव्ह करा (Save)", "Save")
                                      : (_products.length > 1
                                          ? s.t("उत्पादन जोडा", "Submit Products")
                                          : s.t("उत्पादन जोडा", "Submit Product")),
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
