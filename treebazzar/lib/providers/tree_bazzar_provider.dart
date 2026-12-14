import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/advertisement_model.dart';
import '../models/analytics_model.dart';
import '../models/enquiry_model.dart';
import '../models/location_catalog.dart';
import '../models/nursery_model.dart';
import '../models/plant_model.dart';
import '../models/report_model.dart';
import '../models/seller_material_catalog.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/location_helper.dart';
import '../services/multilingual_search_helper.dart';

class PlantSearchResult {
  final Plant plant;
  final Nursery nursery;
  final double distanceKm;

  PlantSearchResult({
    required this.plant,
    required this.nursery,
    required this.distanceKm,
  });
}

class TreeBazzarProvider extends ChangeNotifier {
  // Current language (defaults to Marathi)
  AppLanguage _currentLanguage = AppLanguage.mr;
  bool _hasSelectedInitialLanguage = false;

  // Current user & active role (null initially until login/registration)
  UserRole _currentRole = UserRole.customer;
  AppUser? _currentUser;

  // Persistent seller cache to ensure registration form is filled only once
  bool _hasRegisteredSeller = false;
  String? _savedSellerPhone;
  String? _savedSellerPassword;
  Nursery? _savedSellerNursery;

  // Registered users list for authentication
  final List<AppUser> _registeredUsers = [
    AppUser(
      uid: "user_customer_demo",
      name: "अक्षय कुंभार",
      nameEn: "Akshay Kumbhar",
      phone: "9876543210",
      password: "1234",
      role: UserRole.customer,
      city: "सांगली",
      cityEn: "Sangli",
    ),
    AppUser(
      uid: "owner_01",
      name: "भूषण पाटील",
      nameEn: "Bhushan Patil",
      phone: "9822012345",
      password: "1234",
      role: UserRole.nurseryAdmin,
      assignedNurseryId: "nursery_01",
      city: "सांगली",
      cityEn: "Sangli",
    ),
    AppUser(
      uid: "super_admin_01",
      name: "मुख्य ॲडमिन",
      nameEn: "Super Administrator",
      phone: "9999999999",
      password: "admin",
      role: UserRole.superAdmin,
      city: "सांगली",
      cityEn: "Sangli",
      isAdmin: true,
    ),
  ];

  // Selected customer location (starts unresolved until live GPS or city selection)
  UserLocation _currentLocation = LocationHelper.unresolvedLocation;
  bool _isFetchingLocation = false;
  String? _lastLocationError;

  // Search & Filter state
  String _searchQuery = "";
  String _selectedCategory = "सर्व";
  bool _filterOnlyInStock = false;
  double? _maxPriceFilter;
  double? _maxDistanceFilterKm; // null: any distance

  // Favorites
  final Set<String> _favoritePlantIds = {};
  final Set<String> _favoriteNurseryIds = {};

  // Analytics cached in-memory per nursery
  final Map<String, NurseryAnalytics> _nurseryAnalyticsCache = {};

  // Customer Reports
  List<CustomerReport> _reports = [];

  // Categories helper
  List<String> get categories => [
        s.translateCategory("सर्व"),
        s.translateCategory("फुलझाडे"),
        s.translateCategory("फळझाडे"),
        s.translateCategory("शोभेची झाडे"),
        s.translateCategory("भाजीपाला रोपे"),
        s.translateCategory("खते व कुंडी"),
      ];

  // Nurseries in memory
  late List<Nursery> _nurseries;

  // Plants in memory
  late List<Plant> _plants;

  // User's Virtual Garden (Planta Care feature)
  List<UserGardenPlant> _myGarden = [];

  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription<List<Plant>>? _plantsSubscription;
  StreamSubscription<List<Nursery>>? _nurseriesSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _usersSubscription;

  TreeBazzarProvider() {
    _initData();
  }

  // Getters
  AppLanguage get currentLanguage => _currentLanguage;
  bool get hasSelectedInitialLanguage => _hasSelectedInitialLanguage;
  S get s => S(_currentLanguage);
  bool get isMarathi => _currentLanguage == AppLanguage.mr;
  String t(String mr, String en, {String? hi, String? gu, String? kn, String? ta}) =>
      s.t(mr, en, hi: hi, gu: gu, kn: kn, ta: ta);

  UserRole get currentRole => _currentRole;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  bool get hasRegisteredSeller => _hasRegisteredSeller;
  String? get savedSellerPhone => _savedSellerPhone;
  String? get savedSellerPassword => _savedSellerPassword;
  Nursery? get savedSellerNursery => _savedSellerNursery;

  UserLocation get currentLocation => _currentLocation;
  bool get hasResolvedLocation =>
      _currentLocation.latitude != 0.0 || _currentLocation.longitude != 0.0;
  bool get isFetchingLocation => _isFetchingLocation;
  String? get lastLocationError => _lastLocationError;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get filterOnlyInStock => _filterOnlyInStock;
  double? get maxPriceFilter => _maxPriceFilter;
  double? get maxDistanceFilterKm => _maxDistanceFilterKm;
  List<Nursery> get nurseries => _nurseries;
  List<Plant> get plants => _plants;
  List<UserGardenPlant> get myGarden => _myGarden;
  int get gardenWaterNeedsCount => _myGarden.where((p) => p.needsWaterToday).length;

  Set<String> get favoritePlantIds => _favoritePlantIds;
  Set<String> get favoriteNurseryIds => _favoriteNurseryIds;
  List<CustomerReport> get reports => _reports;
  bool get isSuperAdmin => _currentUser?.isSuperAdmin ?? false;

  // Real-time farmer enquiries and bulk leads
  List<FarmerEnquiry> _enquiries = [];
  StreamSubscription<List<FarmerEnquiry>>? _enquiriesSubscription;

  List<FarmerEnquiry> get allEnquiries => _enquiries;

  // Real-time sponsored advertisements & banners
  List<Advertisement> _advertisements = [];
  StreamSubscription<List<Advertisement>>? _adsSubscription;

  List<Advertisement> get advertisements => _advertisements;
  List<Advertisement> get activeAdvertisements =>
      _advertisements.where((a) => a.isCurrentlyActive).toList();
  List<Advertisement> get activeHomeAdvertisements =>
      activeAdvertisements.where((a) => a.placement == 'all' || a.placement == 'home').toList();
  List<Advertisement> get activeCategoryAdvertisements =>
      activeAdvertisements.where((a) => a.placement == 'all' || a.placement == 'category').toList();

  List<FarmerEnquiry> getEnquiriesForNursery(String nurseryId) {
    final cleanId = nurseryId.trim();
    if (cleanId.isEmpty) return [];
    return _enquiries
        .where((e) =>
            e.nurseryId == cleanId ||
            e.nurseryId.isEmpty ||
            e.nurseryId == "ALL")
        .toList();
  }

  // Default demo data for testing & offline presentation
  static final Nursery defaultDemoNursery = Nursery(
    id: "nursery_01",
    ownerUid: "owner_01",
    nurseryName: "ग्रीन व्हॅली हायटेक नर्सरी",
    nurseryNameEn: "Green Valley Hi-Tech Nursery",
    ownerName: "भूषण पाटील",
    ownerNameEn: "Bhushan Patil",
    phone: "9822012345",
    whatsapp: "9822012345",
    address: "कवलापूर रोड, सांगली-मिरज बायपास",
    addressEn: "Kavalapur Road, Sangli-Miraj Bypass",
    city: "सांगली",
    cityEn: "Sangli",
    district: "सांगली",
    latitude: 16.8524,
    longitude: 74.5815,
    nurseryImages: [
      "https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=800",
      "https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?w=800",
    ],
    status: NurseryStatus.approved,
    isVerified: true,
    rating: 4.8,
    reviewCount: 42,
    establishedYear: "2018",
    bio: "आमच्याकडे सर्व प्रकारची दर्जेदार, खात्रीशीर कलमे व भाजीपाला रोपे मिळतील.",
    bioEn: "We provide all kinds of certified high quality grafts and seedlings.",
    specialties: const ["कलमी आंबा", "झेंडू रोपे", "डाळिंब कलमे", "गुलाब"],
  );

  static final List<Plant> defaultDemoPlants = [
    Plant(
      id: "demo_plant_01",
      nurseryId: "nursery_01",
      nameMr: "झेंडू रोपे (कलकत्ता ऑरेंज)",
      nameEn: "Marigold Seedlings (Calcutta Orange)",
      category: "फुलझाडे",
      description: "भरघोस फुले देणारी दर्जेदार झेंडू रोपे. सण व बाजारासाठी अतिशय उत्तम जात.",
      descriptionEn: "High yield orange marigold seedlings for commercial and festival sales.",
      imageUrl: "https://images.unsplash.com/photo-1597848212624-a19eb35e2651?w=800",
      varieties: [
        PlantVariety(
          varietyName: "कलकत्ता ऑरेंज (ट्रे)",
          varietyNameEn: "Calcutta Orange (Tray)",
          price: 3.5,
          inStock: true,
          stockCount: 500,
          note: "१०४ रोपांची ट्रे",
        ),
        PlantVariety(
          varietyName: "पिवळा झेंडू",
          varietyNameEn: "Yellow Marigold",
          price: 4.0,
          inStock: true,
          stockCount: 150,
          note: "सुटी रोपे",
        ),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_plant_02",
      nurseryId: "nursery_01",
      nameMr: "केसर आंबा कलम (ग्राफ्टेड)",
      nameEn: "Kesar Mango Grafted",
      category: "फळझाडे",
      description: "ओरिजिनल गीर केसर आंबा कलम. २ ते ३ वर्षांत फळधारणा सुरू होते. उत्तम गोडवा.",
      descriptionEn: "Original Gir Kesar Grafted mango plant with high yield.",
      imageUrl: "https://images.unsplash.com/photo-1553279768-865429fa0078?w=800",
      varieties: [
        PlantVariety(
          varietyName: "२ फूट कलम",
          varietyNameEn: "2 Feet Graft",
          price: 180.0,
          inStock: true,
          stockCount: 45,
          note: "पिशवीतील रोप",
        ),
        PlantVariety(
          varietyName: "३.५ फूट मोठा कलम",
          varietyNameEn: "3.5 Feet Large Graft",
          price: 250.0,
          inStock: true,
          stockCount: 8,
          note: "मोठ्या कुंडीत",
        ),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_01",
      nurseryId: "nursery_01",
      nameMr: "UV व्हर्जिन प्लॅस्टिक कुंड्या (८ ते १२ इंच)",
      nameEn: "UV Virgin Plastic Nursery Pots",
      category: "कुंड्या आणि ग्रो बॅग्ज",
      subcategory: "प्लॅस्टिक कुंड्या",
      description: "५ वर्षे टिकणारे UV स्टेबिलाइज्ड व्हर्जिन प्लॅस्टिक, मजबूत ड्रेनेज होल्स. नर्सरी व बागेसाठी उत्तम.",
      descriptionEn: "Durable UV stabilized virgin plastic nursery pots with drainage holes.",
      imageUrl: "https://images.unsplash.com/photo-1485955900006-10f4d324d411?w=800",
      wholesalePrice: 20.0,
      minWholesaleQty: 50,
      varieties: [
        PlantVariety(varietyName: "८ इंच (8 Inch)", varietyNameEn: "8 Inch", price: 25.0, inStock: true, stockCount: 200),
        PlantVariety(varietyName: "१० इंच (10 Inch)", varietyNameEn: "10 Inch", price: 45.0, inStock: true, stockCount: 150),
        PlantVariety(varietyName: "१२ इंच (12 Inch)", varietyNameEn: "12 Inch", price: 75.0, inStock: true, stockCount: 80),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_02",
      nurseryId: "nursery_01",
      nameMr: "नर्सरी ग्रो बॅग्ज (पॉलिथिन पिशव्या)",
      nameEn: "Nursery Grow Bags (Heavy Polybags)",
      category: "कुंड्या आणि ग्रो बॅग्ज",
      subcategory: "नर्सरी ग्रो बॅग्ज / पॉलिथिन पिशव्या",
      description: "१०० मायक्रॉन काळ्या नर्सरी ग्रो बॅग्ज. रोपे तयार करण्यासाठी, कलमे लावण्यासाठी व वाहतुकीसाठी.",
      descriptionEn: "100 micron heavy black nursery grow bags for saplings and nursery plants.",
      imageUrl: "https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800",
      wholesalePrice: 65.0,
      minWholesaleQty: 500,
      varieties: [
        PlantVariety(varietyName: "7x9 इंच (१०० नग)", varietyNameEn: "7x9 Inch (100 pcs)", price: 80.0, inStock: true, stockCount: 500),
        PlantVariety(varietyName: "10x12 इंच (१०० नग)", varietyNameEn: "10x12 Inch (100 pcs)", price: 150.0, inStock: true, stockCount: 300),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_03",
      nurseryId: "nursery_01",
      nameMr: "ॲग्रो शेडनेट ५०% व ७५% (ग्रीन/ब्लॅक)",
      nameEn: "Agro Shade Net 50% & 75%",
      category: "ताडपत्री आणि शेडनेट",
      subcategory: "ॲग्रो शेडनेट",
      description: "कडक उन्हापासून रोपांचे संरक्षण करणारे युव्ही कोटेड ॲग्रो शेडनेट. हरितगृह व नर्सरीसाठी सर्वोत्तम.",
      descriptionEn: "UV coated high density agro shade net for plants and nursery protection.",
      imageUrl: "https://images.unsplash.com/photo-1530836369250-ef72a3f5cda8?w=800",
      wholesalePrice: 1650.0,
      minWholesaleQty: 5,
      varieties: [
        PlantVariety(varietyName: "५०% शेडनेट (३x५० मी रोल)", varietyNameEn: "50% Shade Net (3x50m Roll)", price: 1850.0, inStock: true, stockCount: 20),
        PlantVariety(varietyName: "७५% शेडनेट (३x५० मी रोल)", varietyNameEn: "75% Shade Net (3x50m Roll)", price: 2400.0, inStock: true, stockCount: 15),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_04",
      nurseryId: "nursery_01",
      nameMr: "HDPE वॉटरप्रूफ ताडपत्री (२५० GSM)",
      nameEn: "Heavy Duty HDPE Tarpaulin",
      category: "ताडपत्री आणि शेडनेट",
      subcategory: "ताडपत्री (HDPE ताडपत्री)",
      description: "१००% वॉटरप्रूफ, UV रेझिस्टंट, आईलेट रिंग्ससह मजबूत ताडपत्री. शेती व रोपांच्या संरक्षणासाठी.",
      descriptionEn: "100% waterproof heavy duty HDPE tarpaulin with eyelets.",
      imageUrl: "https://images.unsplash.com/photo-1590682680695-43b964a3ae17?w=800",
      wholesalePrice: 750.0,
      minWholesaleQty: 5,
      varieties: [
        PlantVariety(varietyName: "१२x१८ फूट (12x18 ft)", varietyNameEn: "12x18 ft", price: 850.0, inStock: true, stockCount: 30),
        PlantVariety(varietyName: "२४x३६ फूट (24x36 ft)", varietyNameEn: "24x36 ft", price: 2900.0, inStock: true, stockCount: 12),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_05",
      nurseryId: "nursery_01",
      nameMr: "५ किलो कोकोपीट ब्लॉक (Low EC Washed)",
      nameEn: "5kg Cocopeat Block (Low EC Washed)",
      category: "माती, कोकोपीट आणि मीडिया",
      subcategory: "कोकोपीट ब्लॉक्स व पावडर",
      description: "पाण्यात भिजवल्यावर ७५ लिटर सुटी कोकोपीट बनते. रोपांच्या मुळांची वाढ वेगाने होते व पाणी टिकून राहते.",
      descriptionEn: "Premium washed low EC 5kg cocopeat block expands to 75 liters.",
      imageUrl: "https://images.unsplash.com/photo-1589923188900-85dae523342b?w=800",
      wholesalePrice: 110.0,
      minWholesaleQty: 20,
      varieties: [
        PlantVariety(varietyName: "५ किलो १ ब्लॉक (1 Block)", varietyNameEn: "5kg Single Block", price: 140.0, inStock: true, stockCount: 120),
        PlantVariety(varietyName: "५ ब्लॉक्स बंडल (25kg Bundle)", varietyNameEn: "5 Blocks Bundle", price: 650.0, inStock: true, stockCount: 25),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_06",
      nurseryId: "nursery_01",
      nameMr: "शुद्ध गांडूळ खत (व्हर्मीकंपोस्ट ५० किलो)",
      nameEn: "Pure Organic Vermicompost 50kg",
      category: "माती, कोकोपीट आणि मीडिया",
      subcategory: "गांडूळ खत (व्हर्मीकंपोस्ट)",
      description: "१००% सेंद्रिय गांडूळ खत. नत्र, स्फुरद, पालाशयुक्त सकस खत. रोपे व झाडांच्या जोमदार वाढीसाठी.",
      descriptionEn: "100% pure organic vermicompost rich in micronutrients and NPK.",
      imageUrl: "https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=800",
      wholesalePrice: 380.0,
      minWholesaleQty: 10,
      varieties: [
        PlantVariety(varietyName: "१० किलो बॅग (10kg)", varietyNameEn: "10kg Bag", price: 120.0, inStock: true, stockCount: 60),
        PlantVariety(varietyName: "५० किलो गोणी (50kg Bag)", varietyNameEn: "50kg Sack", price: 450.0, inStock: true, stockCount: 40),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_07",
      nurseryId: "nursery_01",
      nameMr: "१६ मिमी ISI ठिबक नळी बंडल (Drip Lateral 500m)",
      nameEn: "16mm ISI Drip Lateral Pipe 500m",
      category: "सिंचन आणि पाणी साहित्य",
      subcategory: "ठिबक सिंचन पाईप व लॅटरल",
      description: "ISI प्रमाणित व्हर्जिन प्लास्टिक ठिबक नळी. ५ वर्षे वॉरंटी, हेवी प्रेशर, एकसमान पाणी देणारी.",
      descriptionEn: "ISI certified 16mm virgin drip lateral irrigation pipe bundle.",
      imageUrl: "https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=800",
      wholesalePrice: 1600.0,
      minWholesaleQty: 5,
      varieties: [
        PlantVariety(varietyName: "५०० मीटर बंडल (500m Roll)", varietyNameEn: "500m Roll", price: 1850.0, inStock: true, stockCount: 25),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_08",
      nurseryId: "nursery_01",
      nameMr: "१६ लिटर बॅटरी स्प्रेअर पंप (2-in-1 Dual Motor)",
      nameEn: "16L Battery Sprayer Pump",
      category: "सिंचन आणि पाणी साहित्य",
      subcategory: "स्प्रेअर पंप व नोझल्स",
      description: "१२V १२AH हेवी ड्युटी बॅटरी, ४ प्रकारची ब्रास नोझल्स, चार्जिंगवर ५ तास सलग चालतो.",
      descriptionEn: "16L heavy duty dual motor battery sprayer pump with 4 brass nozzles.",
      imageUrl: "https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=800",
      wholesalePrice: 1950.0,
      minWholesaleQty: 3,
      varieties: [
        PlantVariety(varietyName: "१६ लिटर संपूर्ण सेट (Full Kit)", varietyNameEn: "16L Full Set", price: 2250.0, inStock: true, stockCount: 18),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_09",
      nurseryId: "nursery_01",
      nameMr: "हेवी ड्युटी प्रूनर व सिकेटर (Pruning Secateur)",
      nameEn: "Heavy Duty Pruning Secateurs",
      category: "नर्सरी अवजारे आणि कटर्स",
      subcategory: "प्रूनर आणि सिकेटर (फांदी कटर)",
      description: "जपानी SK5 हाय कार्बन स्टील ब्लेड. फांद्यांची व कलमांची अचूक छाटणी करण्यासाठी टिकाऊ कटर.",
      descriptionEn: "Japanese SK5 high carbon steel pruning secateurs with ergonomic grip.",
      imageUrl: "https://images.unsplash.com/photo-1617576683096-00fc8eecb3af?w=800",
      wholesalePrice: 290.0,
      minWholesaleQty: 10,
      varieties: [
        PlantVariety(varietyName: "८ इंच रोलकट प्रूनर (8 Inch)", varietyNameEn: "8 Inch Secateur", price: 380.0, inStock: true, stockCount: 45),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_10",
      nurseryId: "nursery_01",
      nameMr: "नैसर्गिक बांबू काठ्या (४ ते ६ फूट - १०० नग)",
      nameEn: "Natural Bamboo Plant Stakes (100 pcs)",
      category: "झाडांचा आधार व बांधणी",
      subcategory: "बांबू काठ्या (आधार काठ्या)",
      description: "मजबूत वाळवलेल्या बांबू काठ्या. लहान रोपांना व वेलींना सरळ उभे राहण्यासाठी आधार देतात.",
      descriptionEn: "Natural dried bamboo stakes bundle for plant and vine support.",
      imageUrl: "https://images.unsplash.com/photo-1508873696983-2df5293cb32f?w=800",
      wholesalePrice: 300.0,
      minWholesaleQty: 10,
      varieties: [
        PlantVariety(varietyName: "४ फूट (१०० नग बंडल)", varietyNameEn: "4 Feet (100 pcs)", price: 350.0, inStock: true, stockCount: 35),
        PlantVariety(varietyName: "६ फूट (१०० नग बंडल)", varietyNameEn: "6 Feet (100 pcs)", price: 550.0, inStock: true, stockCount: 25),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_11",
      nurseryId: "nursery_01",
      nameMr: "रूटिंग हॉर्मोन पावडर (Rootex IBA 100g)",
      nameEn: "Rooting Hormone Powder (IBA)",
      category: "खते, औषधे व हार्मोन्स",
      subcategory: "रुटिंग पावडर / हार्मोन्स (IBA)",
      description: "कलमांना व छाट कलमांना जलद व मजबूत मुळे फुटण्यासाठी प्रमाणित रूटिंग हॉर्मोन.",
      descriptionEn: "Fast rooting hormone IBA powder for grafting and plant cuttings.",
      imageUrl: "https://images.unsplash.com/photo-1585314062340-f1a5a7c9328d?w=800",
      wholesalePrice: 120.0,
      minWholesaleQty: 20,
      varieties: [
        PlantVariety(varietyName: "१०० ग्रॅम डबी (100g)", varietyNameEn: "100g Pack", price: 160.0, inStock: true, stockCount: 50),
        PlantVariety(varietyName: "५०० ग्रॅम पॅक (500g)", varietyNameEn: "500g Pack", price: 600.0, inStock: true, stockCount: 15),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_12",
      nurseryId: "nursery_01",
      nameMr: "हेवी ड्युटी रोपे वाहतूक क्रेट्स (Plant Crates)",
      nameEn: "Heavy Duty Plant Transport Crates",
      category: "पॅकिंग आणि लेबलिंग",
      subcategory: "रोपे वाहतूक क्रेट्स व बॉक्सेस",
      description: "वाहनातून रोपांची विनानुकसान वाहतूक करण्यासाठी टिकाऊ व स्टॅकेबल प्लॅस्टिक क्रेट्स.",
      descriptionEn: "Heavy duty stackable plastic crates for sapling and plant transportation.",
      imageUrl: "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=800",
      wholesalePrice: 270.0,
      minWholesaleQty: 25,
      varieties: [
        PlantVariety(varietyName: "स्टँडर्ड नर्सरी क्रेट (542x360x290 mm)", varietyNameEn: "Standard Nursery Crate", price: 320.0, inStock: true, stockCount: 70),
      ],
      updatedAt: DateTime.now(),
    ),
    Plant(
      id: "demo_mat_13",
      nurseryId: "nursery_01",
      nameMr: "वॉटरप्रूफ प्लॅस्टिक प्लांट आयडी टॅग्ज (१०० नग)",
      nameEn: "Waterproof Plastic Plant ID Tags (100 Pcs)",
      category: "पॅकिंग आणि लेबलिंग",
      subcategory: "प्लॅस्टिक प्लांट टॅग्स व लेबल्स",
      description: "रोपांची जात व कलम ओळखण्यासाठी वॉटरप्रूफ, उन्हात न फाटणारे प्लास्टिक टॅग्ज.",
      descriptionEn: "Waterproof reusable plant variety identification tags.",
      imageUrl: "https://images.unsplash.com/photo-1589923188900-85dae523342b?w=800",
      wholesalePrice: 85.0,
      minWholesaleQty: 20,
      varieties: [
        PlantVariety(varietyName: "१०० टॅग्ज पॅक (100 Pcs)", varietyNameEn: "100 Pcs Pack", price: 120.0, inStock: true, stockCount: 90),
      ],
      updatedAt: DateTime.now(),
    ),
  ];

  void _initData() {
    _nurseries = [];
    _plants = [];
    _myGarden = [];

    _loadLanguagePreference();
    _loadSavedLocation();
    _loadUserSession();
    _loadLocalCustomPlants();
    _loadFavoritesFromStorage();
    _initFirestoreSync();
  }

  Future<void> _cacheLocalPlants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customPlants =
          _plants.where((p) => p.id.startsWith("plant_")).toList();
      final list = customPlants.map((p) => p.toMap()).toList();
      await prefs.setString('auth_saved_custom_plants_json', jsonEncode(list));
    } catch (e) {
      debugPrint("Error caching local plants: $e");
    }
  }

  Future<void> _loadLocalCustomPlants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('auth_saved_custom_plants_json');
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final list = jsonDecode(jsonStr) as List<dynamic>;
        for (final item in list) {
          final pMap = item as Map<String, dynamic>;
          final plant = Plant.fromMap(pMap, pMap['id']?.toString());
          if (!_plants.any((p) => p.id == plant.id)) {
            _plants.insert(0, plant);
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading cached local plants: $e");
    }
  }

  @visibleForTesting
  void setInitialDataForTesting({
    List<Nursery>? nurseries,
    List<Plant>? plants,
  }) {
    if (nurseries != null) _nurseries = nurseries;
    if (plants != null) _plants = plants;
    notifyListeners();
  }

  Future<void> _loadLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasSelectedInitialLanguage = prefs.getBool('has_selected_initial_language') ?? (prefs.getString('app_language') != null);
      final savedLang = prefs.getString('app_language');
      if (savedLang != null) {
        _hasSelectedInitialLanguage = true;
        final match = AppLanguage.values.firstWhere(
          (l) => l.name == savedLang,
          orElse: () => AppLanguage.mr,
        );
        _currentLanguage = match;
        _selectedCategory = s.translateCategory("सर्व");
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading language preference: $e");
    }
  }

  Future<void> _saveUserSession(AppUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auth_logged_in', true);
      await prefs.setString('auth_uid', user.uid);
      await prefs.setString('auth_name', user.name);
      if (user.nameEn != null && user.nameEn!.isNotEmpty) {
        await prefs.setString('auth_name_en', user.nameEn!);
      }
      await prefs.setString('auth_phone', user.phone);
      await prefs.setString('auth_password', user.password);
      await prefs.setString('auth_role', user.role.name);
      if (user.assignedNurseryId != null && user.assignedNurseryId!.isNotEmpty) {
        await prefs.setString('auth_assigned_nursery_id', user.assignedNurseryId!);
      } else {
        await prefs.remove('auth_assigned_nursery_id');
      }
      if (user.city != null && user.city!.isNotEmpty) {
        await prefs.setString('auth_city', user.city!);
      }
      if (user.cityEn != null && user.cityEn!.isNotEmpty) {
        await prefs.setString('auth_city_en', user.cityEn!);
      }
      if (user.district != null && user.district!.isNotEmpty) {
        await prefs.setString('auth_district', user.district!);
      }
      if (user.taluka != null && user.taluka!.isNotEmpty) {
        await prefs.setString('auth_taluka', user.taluka!);
      }
      await prefs.setBool('auth_is_admin', user.isAdmin);
    } catch (e) {
      debugPrint("Error saving user session: $e");
    }
  }

  Future<void> _persistRegisteredCustomers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customers = _registeredUsers
          .where((u) => u.role == UserRole.customer)
          .map((u) => {
                'uid': u.uid,
                'name': u.name,
                'nameEn': u.nameEn,
                'phone': u.phone,
                'password': u.password,
                'city': u.city,
                'cityEn': u.cityEn,
                'district': u.district,
                'taluka': u.taluka,
              })
          .toList();
      await prefs.setString('saved_registered_customers_json', jsonEncode(customers));
    } catch (e) {
      debugPrint("Error persisting registered customers: $e");
    }
  }

  Future<void> _clearUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_logged_in');
      await prefs.remove('auth_uid');
      await prefs.remove('auth_name');
      await prefs.remove('auth_name_en');
      await prefs.remove('auth_phone');
      await prefs.remove('auth_password');
      await prefs.remove('auth_role');
      await prefs.remove('auth_assigned_nursery_id');
      await prefs.remove('auth_city');
      await prefs.remove('auth_city_en');
      await prefs.remove('auth_district');
      await prefs.remove('auth_taluka');
      await prefs.remove('auth_is_admin');
      // Completely remove saved seller credentials on logout
      await prefs.remove('has_registered_seller');
      await prefs.remove('auth_seller_registered_phone');
      await prefs.remove('auth_seller_registered_password');
      await prefs.remove('auth_saved_nursery_json');
    } catch (e) {
      debugPrint("Error clearing user session: $e");
    }
  }

  Future<void> _cacheSellerNursery(Nursery nursery, {String? password}) async {
    try {
      _savedSellerNursery = nursery;
      _hasRegisteredSeller = true;
      _savedSellerPhone = nursery.phone;
      if (password != null && password.isNotEmpty) {
        _savedSellerPassword = password;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_registered_seller', true);
      await prefs.setString('auth_seller_registered_phone', nursery.phone);
      if (password != null && password.isNotEmpty) {
        await prefs.setString('auth_seller_registered_password', password);
      }
      await prefs.setString('auth_saved_nursery_json', jsonEncode(nursery.toMap()));
    } catch (e) {
      debugPrint("Error caching seller nursery: $e");
    }
  }

  String _normalizePhone10(String raw) => FirestoreService.normalizePhone10(raw);

  Nursery? getNurseryByPhone(String phone) {
    final cleanPhone = _normalizePhone10(phone);
    if (cleanPhone.isEmpty) return null;

    if (_savedSellerNursery != null) {
      final sPhone = _normalizePhone10(_savedSellerNursery!.phone);
      final sWa = _normalizePhone10(_savedSellerNursery!.whatsapp);
      if (sPhone == cleanPhone || sWa == cleanPhone) {
        return _savedSellerNursery;
      }
    }

    try {
      return _nurseries.firstWhere((n) {
        final nPhone = _normalizePhone10(n.phone);
        final nWa = _normalizePhone10(n.whatsapp);
        return (nPhone.isNotEmpty && nPhone == cleanPhone) ||
            (nWa.isNotEmpty && nWa == cleanPhone) ||
            n.additionalPhones.any((p) => _normalizePhone10(p) == cleanPhone);
      });
    } catch (_) {
      return null;
    }
  }

  bool isPhoneRegisteredAsSeller(String phone) {
    final cleanPhone = _normalizePhone10(phone);
    if (cleanPhone.isEmpty) return false;
    if (getNurseryByPhone(cleanPhone) != null) return true;
    return _registeredUsers.any(
      (u) =>
          u.role == UserRole.nurseryAdmin &&
          _normalizePhone10(u.phone) == cleanPhone,
    );
  }

  Future<void> _loadUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Restore persistent seller registration status and cached nursery data
      _hasRegisteredSeller = prefs.getBool('has_registered_seller') ?? false;
      _savedSellerPhone = prefs.getString('auth_seller_registered_phone');
      _savedSellerPassword = prefs.getString('auth_seller_registered_password');

      final savedNurseryJson = prefs.getString('auth_saved_nursery_json');
      if (savedNurseryJson != null && savedNurseryJson.isNotEmpty) {
        try {
          final map = jsonDecode(savedNurseryJson) as Map<String, dynamic>;
          final cachedNursery = Nursery.fromMap(map, map['id']?.toString());
          _savedSellerNursery = cachedNursery;
          _hasRegisteredSeller = true;

          final exists = _nurseries.any((n) => n.id == cachedNursery.id);
          if (!exists) {
            _nurseries.insert(0, cachedNursery);
          } else {
            final idx = _nurseries.indexWhere((n) => n.id == cachedNursery.id);
            _nurseries[idx] = cachedNursery;
          }
        } catch (e) {
          debugPrint("Error parsing cached seller nursery: $e");
        }
      }

      // Restore saved registered customers list
      final savedCustomersJson = prefs.getString('saved_registered_customers_json');
      if (savedCustomersJson != null && savedCustomersJson.isNotEmpty) {
        try {
          final List list = jsonDecode(savedCustomersJson);
          for (final item in list) {
            final map = item as Map<String, dynamic>;
            final p = map['phone']?.toString() ?? '';
            if (p.isNotEmpty && !_registeredUsers.any((u) => u.phone.endsWith(p))) {
              _registeredUsers.add(AppUser(
                uid: map['uid']?.toString() ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
                name: map['name']?.toString() ?? 'ग्राहक',
                nameEn: map['nameEn']?.toString(),
                phone: p,
                password: map['password']?.toString() ?? '1234',
                role: UserRole.customer,
                city: map['city']?.toString(),
                cityEn: map['cityEn']?.toString(),
                district: map['district']?.toString(),
                taluka: map['taluka']?.toString(),
              ));
            }
          }
        } catch (e) {
          debugPrint("Error restoring registered customers: $e");
        }
      }

      final isLoggedIn = prefs.getBool('auth_logged_in') ?? false;
      if (!isLoggedIn) {
        notifyListeners();
        return;
      }

      final uid = prefs.getString('auth_uid');
      final name = prefs.getString('auth_name');
      final phone = prefs.getString('auth_phone');
      final roleStr = prefs.getString('auth_role');
      if (uid == null || name == null || phone == null || roleStr == null) {
        notifyListeners();
        return;
      }

      final role = UserRole.values.firstWhere(
        (r) => r.name == roleStr,
        orElse: () => UserRole.customer,
      );

      final user = AppUser(
        uid: uid,
        name: name,
        nameEn: prefs.getString('auth_name_en'),
        phone: phone,
        password: prefs.getString('auth_password') ?? '1234',
        role: role,
        assignedNurseryId: prefs.getString('auth_assigned_nursery_id'),
        city: prefs.getString('auth_city'),
        cityEn: prefs.getString('auth_city_en'),
        district: prefs.getString('auth_district'),
        taluka: prefs.getString('auth_taluka'),
        isAdmin: prefs.getBool('auth_is_admin') ?? false,
      );

      _currentUser = user;
      _currentRole = role;

      // If registered seller, ensure nursery exists in list
      if (role == UserRole.nurseryAdmin && _savedSellerNursery != null) {
        if (!_nurseries.any((n) => n.id == _savedSellerNursery!.id)) {
          _nurseries.insert(0, _savedSellerNursery!);
        }
      }

      _firestoreService.recordUserLogin(
        user: user,
        nurseryName: loggedInOwnerNursery?.nurseryName,
        nurseryId: user.assignedNurseryId,
      ).catchError((e) {
        debugPrint("Error syncing user session login to Firestore: $e");
      });

      notifyListeners();
    } catch (e) {
      debugPrint("Error loading user session: $e");
    }
  }

  void _initFirestoreSync() {
    // Stream realtime plants from Firestore (pure live data, preserving local producer additions)
    _plantsSubscription = _firestoreService.streamPlants().listen((livePlants) {
      if (livePlants.isNotEmpty) {
        final customLocal = _plants
            .where((p) =>
                p.id.startsWith("plant_") &&
                !livePlants.any((lp) => lp.id == p.id))
            .toList();
        _plants = [...customLocal, ...livePlants];
      } else {
        _plants = [];
      }
      notifyListeners();
    }, onError: (e) {
      debugPrint("Plants firestore stream error: $e");
    });

    // Stream realtime nurseries from Firestore (pure live data, no dummy data)
    _nurseriesSubscription = _firestoreService.streamNurseries().listen((liveNurseries) {
      if (liveNurseries.isNotEmpty) {
        final list = liveNurseries;
        // Preserve saved seller nursery even if server has not indexed it yet
        if (_savedSellerNursery != null && !list.any((n) => n.id == _savedSellerNursery!.id)) {
          _nurseries = [_savedSellerNursery!, ...list];
        } else {
          _nurseries = list;
          if (_savedSellerNursery != null) {
            try {
              final liveMatch = list.firstWhere((n) => n.id == _savedSellerNursery!.id);
              _savedSellerNursery = liveMatch;
              _cacheSellerNursery(liveMatch);
            } catch (_) {}
          }
        }
      } else {
        _nurseries = _savedSellerNursery != null ? [_savedSellerNursery!] : [];
      }
      notifyListeners();
    }, onError: (e) {
      debugPrint("Nurseries firestore stream error: $e");
    });

    // Stream realtime buyer leads / farmer enquiries from Firestore
    _enquiriesSubscription = _firestoreService.streamEnquiries().listen((liveEnquiries) {
      _enquiries = liveEnquiries;
      notifyListeners();
    }, onError: (e) {
      debugPrint("Enquiries firestore stream error: $e");
    });

    // Stream realtime users from Firestore (preserves registered accounts across devices & updates)
    _usersSubscription = _firestoreService.streamUsers().listen((liveUsers) {
      for (final map in liveUsers) {
        _mergeLiveUserMap(map);
      }
      notifyListeners();
    }, onError: (e) {
      debugPrint("Users firestore stream error: $e");
    });

    // Stream realtime sponsored advertisements from Firestore
    _adsSubscription = _firestoreService.streamAdvertisements().listen((liveAds) {
      _advertisements = liveAds;
      notifyListeners();
    }, onError: (e) {
      debugPrint("Advertisements firestore stream error: $e");
    });
  }

  @override
  void dispose() {
    _plantsSubscription?.cancel();
    _nurseriesSubscription?.cancel();
    _enquiriesSubscription?.cancel();
    _usersSubscription?.cancel();
    _adsSubscription?.cancel();
    super.dispose();
  }

  // ================= AUTHENTICATION METHODS =================

  /// Customer Registration (No password needed)
  void registerCustomer({
    required String name,
    required String phone,
    String password = "1234",
    String? city,
    String? district,
    String? taluka,
  }) {
    final uid = "cust_${DateTime.now().millisecondsSinceEpoch}";
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final resolvedCity = (city != null && city.trim().isNotEmpty) ? city.trim() : "";
    final autoLoc = resolvedCity.isNotEmpty ? LocationCatalog.findLocationForCity(resolvedCity) : null;
    final resolvedDistrict = (district != null && district.trim().isNotEmpty)
        ? district.trim()
        : (autoLoc?.district ?? resolvedCity);
    final resolvedTaluka = (taluka != null && taluka.trim().isNotEmpty)
        ? taluka.trim()
        : (autoLoc?.taluka ?? "");

    final newUser = AppUser(
      uid: uid,
      name: name,
      phone: cleanPhone.isNotEmpty ? cleanPhone : phone,
      password: password,
      role: UserRole.customer,
      city: resolvedCity.isNotEmpty ? resolvedCity : (resolvedDistrict.isNotEmpty ? resolvedDistrict : "महाराष्ट्र"),
      district: resolvedDistrict,
      taluka: resolvedTaluka,
    );
    // Replace any existing customer record with this phone
    _registeredUsers.removeWhere(
      (u) =>
          u.role == UserRole.customer &&
          u.phone.replaceAll(RegExp(r'\D'), '').endsWith(cleanPhone),
    );
    _registeredUsers.add(newUser);
    _currentUser = newUser;
    _currentRole = UserRole.customer;
    _saveUserSession(newUser);
    _firestoreService.recordUserLogin(user: newUser).catchError((e) {
      debugPrint("Error syncing customer registration to Firestore: $e");
    });
    notifyListeners();
    if (resolvedCity.isNotEmpty || resolvedDistrict.isNotEmpty) {
      _applyCityFallbackIfUnresolved(resolvedCity, resolvedDistrict);
    }
    // Automatically fetch real mobile GPS location for the customer
    fetchLiveLocation();
    _persistRegisteredCustomers();
  }

  /// Customer Login (Only registered customers can log in!)
  bool loginCustomer({required String phone, String password = ""}) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length != 10) return false;

    final match = _registeredUsers.firstWhere(
      (u) =>
          u.role == UserRole.customer &&
          u.phone.replaceAll(RegExp(r'\D'), '').endsWith(cleanPhone),
      orElse: () => AppUser(uid: '', name: '', phone: '', password: '', role: UserRole.customer),
    );

    if (match.uid.isNotEmpty) {
      _currentUser = match;
      _currentRole = UserRole.customer;
      _saveUserSession(match);
      _firestoreService.recordUserLogin(user: match).catchError((e) {
        debugPrint("Error syncing customer login to Firestore: $e");
      });
      notifyListeners();
      if ((match.city?.isNotEmpty == true) || (match.district?.isNotEmpty == true)) {
        _applyCityFallbackIfUnresolved(match.city ?? '', match.district ?? '');
      }

      // Automatically fetch real mobile GPS location for the customer
      fetchLiveLocation();
      return true;
    }

    // Do NOT auto-register unregistered numbers! Return false.
    return false;
  }

  /// Customer Login with async fallback to Firestore (allows existing accounts on new APK installs)
  Future<bool> loginCustomerAsync({required String phone}) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length != 10) return false;

    // 1. In-memory check
    if (loginCustomer(phone: phone)) {
      return true;
    }

    // 2. Direct Firestore fallback query
    try {
      final doc = await _firestoreService.usersRef?.doc("phone_$cleanPhone").get();
      if (doc != null && doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final user = AppUser(
          uid: data['uid']?.toString() ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
          name: data['name']?.toString() ?? 'ग्राहक',
          nameEn: data['nameEn']?.toString(),
          phone: data['phone']?.toString() ?? cleanPhone,
          password: data['password']?.toString() ?? '1234',
          role: UserRole.customer,
          city: data['city']?.toString(),
          cityEn: data['cityEn']?.toString(),
          district: data['district']?.toString(),
          taluka: data['taluka']?.toString(),
        );
        _registeredUsers.add(user);
        _currentUser = user;
        _currentRole = UserRole.customer;
        _saveUserSession(user);
        _persistRegisteredCustomers();
        notifyListeners();
        if ((user.city?.isNotEmpty == true) || (user.district?.isNotEmpty == true)) {
          _applyCityFallbackIfUnresolved(user.city ?? '', user.district ?? '');
        }
        fetchLiveLocation();
        return true;
      }
    } catch (e) {
      debugPrint("Error fetching customer account from Firestore: $e");
    }
    return false;
  }

  /// Check whether a customer phone is already registered
  bool isCustomerRegistered(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length != 10) return false;
    return _registeredUsers.any(
      (u) =>
          u.role == UserRole.customer &&
          u.phone.replaceAll(RegExp(r'\D'), '').endsWith(cleanPhone),
    );
  }

  /// Nursery Owner Registration with complete Biodata!
  void registerNurseryOwner({
    required String ownerName,
    required String phone,
    required String password,
    required String nurseryName,
    required String address,
    required String city,
    required String district,
    String state = "महाराष्ट्र",
    String country = "भारत",
    required String bio,
    String? whatsapp,
    List<String>? additionalPhones,
    String? openingHours,
    String? establishedYear,
    List<String>? specialties,
    List<String>? sellerCategoryIds,
    List<String>? nurseryImages,
    double latitude = 0.0,
    double longitude = 0.0,
  }) {
    final ownerUid = "owner_${DateTime.now().millisecondsSinceEpoch}";
    final nurseryId = "nursery_${DateTime.now().millisecondsSinceEpoch}";

    final resolvedCoords = LocationHelper.getEffectiveCoordinates(
      latitude: latitude,
      longitude: longitude,
      city: city,
      district: district,
      address: address,
    );

    final resolvedSpecialties = specialties != null && specialties.isNotEmpty
        ? specialties
        : const ["कलमी रोपे", "फुलझाडे", "शेती सल्ला"];
    final resolvedCategoryIds = <String>{
      ...?sellerCategoryIds,
    };
    if (resolvedCategoryIds.isEmpty && specialties != null) {
      for (final spec in specialties) {
        final match = SellerMaterialCatalog.findById(spec) ??
            SellerMaterialCatalog.findByName(spec);
        if (match != null) {
          resolvedCategoryIds.add(match.id);
        }
      }
    }

    final newNursery = Nursery(
      id: nurseryId,
      ownerUid: ownerUid,
      nurseryName: nurseryName,
      ownerName: ownerName,
      phone: phone,
      whatsapp: whatsapp != null && whatsapp.isNotEmpty ? whatsapp : phone,
      additionalPhones: additionalPhones ?? const [],
      address: address,
      city: city,
      district: district,
      state: state.isNotEmpty ? state : "महाराष्ट्र",
      country: country.isNotEmpty ? country : "भारत",
      latitude: resolvedCoords.latitude,
      longitude: resolvedCoords.longitude,
      bio: bio.isNotEmpty ? bio : "आमच्याकडे दर्जेदार रोपे व कलमे उपलब्ध आहेत.",
      establishedYear: establishedYear != null && establishedYear.isNotEmpty ? establishedYear : DateTime.now().year.toString(),
      openingHours: openingHours != null && openingHours.isNotEmpty ? openingHours : "सकाळी ८:०० ते संध्याकाळी ७:००",
      specialties: resolvedSpecialties,
      sellerCategoryIds: resolvedCategoryIds.toList(),
      nurseryImages: (nurseryImages != null && nurseryImages.isNotEmpty) ? nurseryImages : const [],
      status: NurseryStatus.approved, // Instant access for registered seller
      rating: 5.0,
      reviewCount: 0,
      isVerified: true,
    );

    final newUser = AppUser(
      uid: ownerUid,
      name: ownerName,
      phone: phone,
      password: password,
      role: UserRole.nurseryAdmin,
      assignedNurseryId: nurseryId,
      city: city,
    );

    _nurseries.insert(0, newNursery);
    _registeredUsers.add(newUser);
    _currentUser = newUser;
    _currentRole = UserRole.nurseryAdmin;
    _saveUserSession(newUser);
    _cacheSellerNursery(newNursery, password: password);

    notifyListeners();
    _firestoreService.addNursery(newNursery).catchError((e) {
      debugPrint("Error writing new nursery to Firestore: $e");
    });
    _firestoreService.recordUserLogin(
      user: newUser,
      nurseryName: nurseryName,
      nurseryId: nurseryId,
    ).catchError((e) {
      debugPrint("Error recording nursery owner registration to Firestore: $e");
    });
  }

  /// Register Nursery from simple form (sets status to pending for admin verification flow)
  void registerNursery({
    required String nurseryName,
    required String ownerName,
    required String phone,
    required String whatsapp,
    List<String>? additionalPhones,
    required String address,
    required String city,
    required String district,
    String state = "महाराष्ट्र",
    String country = "भारत",
    required double latitude,
    required double longitude,
  }) {
    final ownerUid = "owner_${DateTime.now().millisecondsSinceEpoch}";
    final nurseryId = "nursery_${DateTime.now().millisecondsSinceEpoch}";

    final resolvedCoords = LocationHelper.getEffectiveCoordinates(
      latitude: latitude,
      longitude: longitude,
      city: city,
      district: district,
      address: address,
    );

    final newNursery = Nursery(
      id: nurseryId,
      ownerUid: ownerUid,
      nurseryName: nurseryName,
      ownerName: ownerName,
      phone: phone,
      whatsapp: whatsapp.isNotEmpty ? whatsapp : phone,
      additionalPhones: additionalPhones ?? const [],
      address: address,
      city: city,
      district: district,
      state: state.isNotEmpty ? state : "महाराष्ट्र",
      country: country.isNotEmpty ? country : "भारत",
      latitude: resolvedCoords.latitude,
      longitude: resolvedCoords.longitude,
      bio: "आमच्याकडे दर्जेदार रोपे व कलमे उपलब्ध आहेत.",
      establishedYear: DateTime.now().year.toString(),
      openingHours: "सकाळी ८:०० ते संध्याकाळी ७:००",
      nurseryImages: const [],
      status: NurseryStatus.approved,
      rating: 5.0,
      reviewCount: 0,
      isVerified: true,
    );

    final newUser = AppUser(
      uid: ownerUid,
      name: ownerName,
      phone: phone,
      password: "123",
      role: UserRole.nurseryAdmin,
      assignedNurseryId: nurseryId,
      city: city,
    );

    _nurseries.insert(0, newNursery);
    _registeredUsers.add(newUser);
    _currentUser = newUser;
    _currentRole = UserRole.nurseryAdmin;
    _saveUserSession(newUser);
    _cacheSellerNursery(newNursery, password: "123");

    notifyListeners();
    _firestoreService.addNursery(newNursery).catchError((e) {
      debugPrint("Error writing new nursery to Firestore: $e");
    });
    _firestoreService.recordUserLogin(
      user: newUser,
      nurseryName: nurseryName,
      nurseryId: nurseryId,
    ).catchError((e) {
      debugPrint("Error recording nursery registration to Firestore: $e");
    });
  }

  /// Demo Helper: Toggle approval status between pending and approved
  void demoToggleApproval() {
    final n = loggedInOwnerNursery;
    if (n != null) {
      final newStatus = n.status == NurseryStatus.approved
          ? NurseryStatus.pending
          : NurseryStatus.approved;
      final idx = _nurseries.indexWhere((item) => item.id == n.id);
      if (idx != -1) {
        final updatedNursery = n.copyWith(
          status: newStatus,
          isVerified: newStatus == NurseryStatus.approved,
        );
        _nurseries[idx] = updatedNursery;
        notifyListeners();
        _firestoreService.updateNursery(updatedNursery).catchError((e) {
          debugPrint("Error syncing toggle to Firestore: $e");
        });
      }
    }
  }

  /// Merges a Firestore user document into `_registeredUsers` without collapsing distinct roles.
  void _mergeLiveUserMap(Map<String, dynamic> map) {
    final phone = (map['phone'] ??
            map['phoneNumber'] ??
            map['mobile'] ??
            map['contactPhone'] ??
            '')
        .toString();
    final clean10 = _normalizePhone10(phone);
    if (clean10.length < 10) return;

    final role = FirestoreService.parseUserRole(
      map['role'] ?? map['userRole'] ?? map['type'],
      isAdmin: map['isAdmin'] == true,
    );
    final rawPass = (map['password'] ?? map['pass'] ?? '').toString();
    final assignedId = (map['assignedNurseryId'] ?? map['nurseryId'])?.toString();

    final user = AppUser(
      uid: map['uid']?.toString() ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: (map['name'] ?? map['ownerName'] ?? 'वापरकर्ता').toString(),
      nameEn: map['nameEn']?.toString(),
      phone: phone,
      password: rawPass,
      role: role,
      assignedNurseryId: assignedId,
      city: map['city']?.toString(),
      cityEn: map['cityEn']?.toString(),
      district: map['district']?.toString(),
      taluka: map['taluka']?.toString(),
      isAdmin: map['isAdmin'] == true,
    );

    final existingIdx = _registeredUsers.indexWhere(
      (u) => _normalizePhone10(u.phone) == clean10 && u.role == role,
    );
    if (existingIdx >= 0) {
      final prev = _registeredUsers[existingIdx];
      _registeredUsers[existingIdx] = AppUser(
        uid: user.uid.isNotEmpty ? user.uid : prev.uid,
        name: user.name.isNotEmpty ? user.name : prev.name,
        nameEn: user.nameEn ?? prev.nameEn,
        phone: user.phone,
        password: user.password.isNotEmpty ? user.password : prev.password,
        role: user.role,
        assignedNurseryId:
            (user.assignedNurseryId != null && user.assignedNurseryId!.isNotEmpty)
                ? user.assignedNurseryId
                : prev.assignedNurseryId,
        city: user.city ?? prev.city,
        cityEn: user.cityEn ?? prev.cityEn,
        district: user.district ?? prev.district,
        taluka: user.taluka ?? prev.taluka,
        isAdmin: user.isAdmin || prev.isAdmin,
      );
    } else {
      _registeredUsers.add(user);
    }
  }

  @visibleForTesting
  void mergeLiveUsersForTesting(List<Map<String, dynamic>> liveUsers) {
    for (final map in liveUsers) {
      _mergeLiveUserMap(map);
    }
    notifyListeners();
  }

  /// Nursery Owner Login
  bool loginNurseryOwner({required String phone, required String password}) {
    final cleanPhone = _normalizePhone10(phone);
    if (cleanPhone.isEmpty) return false;

    // 0. Check for Super Admin
    final adminUser = _registeredUsers.firstWhere(
      (u) =>
          u.isSuperAdmin &&
          _normalizePhone10(u.phone) == cleanPhone &&
          u.password == password,
      orElse: () => AppUser(uid: '', name: '', phone: '', password: '', role: UserRole.customer),
    );
    if (adminUser.uid.isNotEmpty) {
      _currentUser = adminUser;
      _currentRole = UserRole.superAdmin;
      _saveUserSession(adminUser);
      _firestoreService.recordUserLogin(user: adminUser).catchError((e) {
        debugPrint("Error recording super admin login: $e");
      });
      notifyListeners();
      return true;
    }

    // 1. Check in in-memory registered seller accounts
    final sellerCandidates = _registeredUsers
        .where((u) => u.role == UserRole.nurseryAdmin && _normalizePhone10(u.phone) == cleanPhone)
        .toList();

    if (sellerCandidates.isNotEmpty) {
      final matched = sellerCandidates.firstWhere(
        (u) => u.password == password || (u.password.isEmpty && password.isNotEmpty),
        orElse: () => AppUser(uid: '', name: '', phone: '', password: '', role: UserRole.nurseryAdmin),
      );
      if (matched.uid.isEmpty) {
        return false; // Registered seller exists for this phone, password did not match
      }
      final authenticatedUser = matched.password.isEmpty
          ? AppUser(
              uid: matched.uid,
              name: matched.name,
              nameEn: matched.nameEn,
              phone: matched.phone,
              password: password,
              role: matched.role,
              assignedNurseryId: matched.assignedNurseryId,
              city: matched.city,
              cityEn: matched.cityEn,
              district: matched.district,
              taluka: matched.taluka,
              isAdmin: matched.isAdmin,
            )
          : matched;
      return _completeSellerLogin(authenticatedUser, password: password);
    }

    // 2. Check in _savedSellerNursery (offline local persistent cache)
    if (_savedSellerNursery != null) {
      final sPhone = _normalizePhone10(_savedSellerNursery!.phone);
      final sWa = _normalizePhone10(_savedSellerNursery!.whatsapp);
      if (sPhone == cleanPhone || sWa == cleanPhone) {
        if (_savedSellerPassword != null &&
            _savedSellerPassword!.isNotEmpty &&
            _savedSellerPassword != password) {
          return false;
        }
        final user = AppUser(
          uid: _savedSellerNursery!.ownerUid.isNotEmpty
              ? _savedSellerNursery!.ownerUid
              : "owner_${_savedSellerNursery!.id}",
          name: _savedSellerNursery!.ownerName,
          phone: _savedSellerNursery!.phone,
          password: password,
          role: UserRole.nurseryAdmin,
          assignedNurseryId: _savedSellerNursery!.id,
          city: _savedSellerNursery!.city,
        );
        return _completeSellerLogin(user, nursery: _savedSellerNursery, password: password);
      }
    }

    // 3. Check in _nurseries (synced live from Firestore)
    final matchNursery = _nurseries.firstWhere(
      (n) =>
          _normalizePhone10(n.phone) == cleanPhone ||
          _normalizePhone10(n.whatsapp) == cleanPhone ||
          n.additionalPhones.any((p) => _normalizePhone10(p) == cleanPhone),
      orElse: () => Nursery(
        id: '',
        ownerUid: '',
        nurseryName: '',
        ownerName: '',
        phone: '',
        whatsapp: '',
        address: '',
        city: '',
        district: '',
        latitude: 0,
        longitude: 0,
        nurseryImages: [],
      ),
    );

    if (matchNursery.id.isNotEmpty && password.isNotEmpty) {
      final user = AppUser(
        uid: matchNursery.ownerUid.isNotEmpty ? matchNursery.ownerUid : "owner_${matchNursery.id}",
        name: matchNursery.ownerName,
        phone: matchNursery.phone,
        password: password,
        role: UserRole.nurseryAdmin,
        assignedNurseryId: matchNursery.id,
        city: matchNursery.city,
      );
      return _completeSellerLogin(user, nursery: matchNursery, password: password);
    }

    return false;
  }

  bool _completeSellerLogin(
    AppUser user, {
    Nursery? nursery,
    required String password,
    bool recordToCloud = true,
  }) {
    final resolvedNursery = nursery ??
        (user.assignedNurseryId != null && user.assignedNurseryId!.isNotEmpty
            ? _nurseries.where((n) => n.id == user.assignedNurseryId).firstOrNull
            : null) ??
        getNurseryByPhone(user.phone) ??
        _savedSellerNursery;

    if (resolvedNursery != null && !_nurseries.any((n) => n.id == resolvedNursery.id)) {
      _nurseries.insert(0, resolvedNursery);
    }

    final effectiveUser = (user.assignedNurseryId == null || user.assignedNurseryId!.isEmpty) &&
            resolvedNursery != null
        ? AppUser(
            uid: user.uid,
            name: user.name,
            nameEn: user.nameEn,
            phone: user.phone,
            password: password,
            role: user.role,
            assignedNurseryId: resolvedNursery.id,
            city: user.city ?? resolvedNursery.city,
            cityEn: user.cityEn,
            district: user.district ?? resolvedNursery.district,
            taluka: user.taluka,
            isAdmin: user.isAdmin,
          )
        : user;

    final existingIdx = _registeredUsers.indexWhere(
      (u) => _normalizePhone10(u.phone) == _normalizePhone10(effectiveUser.phone) && u.role == effectiveUser.role,
    );
    if (existingIdx >= 0) {
      _registeredUsers[existingIdx] = effectiveUser;
    } else {
      _registeredUsers.add(effectiveUser);
    }

    _currentUser = effectiveUser;
    _currentRole = effectiveUser.isSuperAdmin ? UserRole.superAdmin : UserRole.nurseryAdmin;
    _saveUserSession(effectiveUser);

    if (resolvedNursery != null) {
      _cacheSellerNursery(resolvedNursery, password: password);
    }

    if (recordToCloud) {
      _firestoreService.recordUserLogin(
        user: effectiveUser,
        nurseryName: resolvedNursery?.nurseryName,
        nurseryId: resolvedNursery?.id ?? effectiveUser.assignedNurseryId,
      ).catchError((e) {
        debugPrint("Error recording seller login: $e");
      });
    }

    notifyListeners();
    return true;
  }

  /// Nursery Owner Login with direct Firestore server verification (supports web-added nurseries & phone formats)
  Future<bool> loginNurseryOwnerAsync({required String phone, required String password}) async {
    final cleanPhone = _normalizePhone10(phone);
    if (cleanPhone.isEmpty) return false;

    // 1. Super Admin check in-memory
    final adminUser = _registeredUsers.firstWhere(
      (u) => u.isSuperAdmin && _normalizePhone10(u.phone) == cleanPhone && u.password == password,
      orElse: () => AppUser(uid: '', name: '', phone: '', password: '', role: UserRole.customer),
    );
    if (adminUser.uid.isNotEmpty) {
      return loginNurseryOwner(phone: phone, password: password);
    }

    // 2. Check in-memory registered seller accounts
    final hasInMemorySeller = _registeredUsers.any(
      (u) => u.role == UserRole.nurseryAdmin && _normalizePhone10(u.phone) == cleanPhone,
    );
    if (hasInMemorySeller) {
      final matched = _registeredUsers.where(
        (u) =>
            u.role == UserRole.nurseryAdmin &&
            _normalizePhone10(u.phone) == cleanPhone &&
            u.password == password,
      ).firstOrNull;
      if (matched != null) {
        if (loggedInOwnerNursery == null &&
            getNurseryByPhone(cleanPhone) == null) {
          final lookup = await _firestoreService.fetchSellerAccountForLogin(cleanPhone);
          return _completeSellerLogin(matched, nursery: lookup.nursery, password: password);
        }
        return _completeSellerLogin(matched, password: password);
      }
      // Password didn't match local cache — check Firestore server in case password was changed/created on web
    }

    // 3. Direct Firestore server query (handles web-created nurseries, +91 formats, & updated passwords)
    try {
      final lookup = await _firestoreService.fetchSellerAccountForLogin(cleanPhone);
      if (lookup.hasAnyMatch) {
        final userMap = lookup.userMap;
        final nursery = lookup.nursery;
        final userPass = (userMap?['password'] ?? userMap?['pass'] ?? '').toString().trim();
        final nurseryPass = (lookup.nurseryRawPassword ?? '').trim();
        final expectedPass = userPass.isNotEmpty ? userPass : nurseryPass;

        if (expectedPass.isNotEmpty && expectedPass != password) {
          return false;
        }
        if (expectedPass.isEmpty && password.isEmpty) {
          return false;
        }

        final parsedRole = userMap != null
            ? FirestoreService.parseUserRole(
                userMap['role'] ?? userMap['userRole'] ?? userMap['type'],
                isAdmin: userMap['isAdmin'] == true,
              )
            : UserRole.nurseryAdmin;
        final effectiveRole =
            (parsedRole == UserRole.customer && nursery != null) ? UserRole.nurseryAdmin : parsedRole;

        final user = AppUser(
          uid: (userMap?['uid']?.toString().isNotEmpty == true)
              ? userMap!['uid'].toString()
              : (nursery?.ownerUid.isNotEmpty == true
                  ? nursery!.ownerUid
                  : 'owner_${nursery?.id ?? cleanPhone}'),
          name: (userMap?['name'] ?? userMap?['ownerName'] ?? nursery?.ownerName ?? 'उत्पादक')
              .toString(),
          nameEn: userMap?['nameEn']?.toString() ?? nursery?.ownerNameEn,
          phone: (userMap?['phone'] ?? nursery?.phone ?? phone).toString(),
          password: password,
          role: effectiveRole,
          assignedNurseryId: nursery?.id ??
              userMap?['assignedNurseryId']?.toString() ??
              userMap?['nurseryId']?.toString(),
          city: userMap?['city']?.toString() ?? nursery?.city,
          cityEn: userMap?['cityEn']?.toString() ?? nursery?.cityEn,
          district: userMap?['district']?.toString() ?? nursery?.district,
          taluka: userMap?['taluka']?.toString(),
          isAdmin: userMap?['isAdmin'] == true || effectiveRole == UserRole.superAdmin,
        );

        return _completeSellerLogin(user, nursery: nursery, password: password);
      }
    } catch (e) {
      debugPrint("Error fetching live nursery from Firestore: $e");
    }

    // 4. Offline / test fallback when Firestore has no matching server record
    if (!hasInMemorySeller) {
      return loginNurseryOwner(phone: phone, password: password);
    }
    return false;
  }

  /// Manually refresh nurseries from Firestore (forces fresh server fetch)
  Future<void> refreshNurseriesFromFirestore() async {
    try {
      final fresh = await _firestoreService.getNurseriesOnce(forceServer: true);
      if (fresh.isNotEmpty) {
        _nurseries = fresh;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error refreshing nurseries from Firestore: $e");
    }
  }

  /// Live verification: checks directly for the logged-in owner's nursery status from server
  Future<bool> checkAndRefreshOwnerApproval() async {
    final user = _currentUser;
    final currentNursery = loggedInOwnerNursery;
    final nurseryId = currentNursery?.id ?? user?.assignedNurseryId;
    final phone = currentNursery?.phone ?? user?.phone;
    final ownerUid = currentNursery?.ownerUid ?? user?.uid;

    final directNursery = await _firestoreService.checkNurseryStatusDirect(
      nurseryId: nurseryId,
      phone: phone,
      ownerUid: ownerUid,
    );

    if (directNursery != null) {
      final cleanTargetPhone = phone != null ? phone.replaceAll(RegExp(r'\D'), '') : '';
      final idx = _nurseries.indexWhere((n) =>
          n.id == directNursery.id ||
          (cleanTargetPhone.isNotEmpty &&
              n.phone.replaceAll(RegExp(r'\D'), '') == cleanTargetPhone));

      if (idx != -1) {
        _nurseries[idx] = directNursery;
      } else {
        _nurseries.insert(0, directNursery);
      }

      if (_currentUser != null && _currentUser!.assignedNurseryId != directNursery.id) {
        _currentUser = _currentUser!.copyWith(assignedNurseryId: directNursery.id);
      }
      notifyListeners();
      return directNursery.isApproved;
    }

    // Also refresh entire list from server
    await refreshNurseriesFromFirestore();
    return loggedInOwnerNursery?.isApproved ?? false;
  }

  /// Update Nursery Biodata / Profile
  void updateNurseryBiodata({
    required String nurseryId,
    required String nurseryName,
    required String ownerName,
    required String phone,
    required String whatsapp,
    List<String>? additionalPhones,
    required String address,
    required String city,
    required String district,
    String? state,
    String? country,
    required String bio,
    required String openingHours,
    required String establishedYear,
  }) {
    final index = _nurseries.indexWhere((n) => n.id == nurseryId);
    if (index != -1) {
      final old = _nurseries[index];
      final updated = old.copyWith(
        nurseryName: nurseryName,
        ownerName: ownerName,
        phone: phone,
        whatsapp: whatsapp,
        additionalPhones: additionalPhones,
        address: address,
        city: city,
        district: district,
        state: (state != null && state.isNotEmpty) ? state : old.state,
        country: (country != null && country.isNotEmpty) ? country : old.country,
        bio: bio,
        openingHours: openingHours,
        establishedYear: establishedYear,
      );
      _nurseries[index] = updated;

      // Update current user name if matching
      if (_currentUser != null && _currentUser!.assignedNurseryId == nurseryId) {
        _currentUser = AppUser(
          uid: _currentUser!.uid,
          name: ownerName,
          phone: phone,
          password: _currentUser!.password,
          role: _currentUser!.role,
          assignedNurseryId: nurseryId,
          city: city,
        );
      }

      notifyListeners();
      _firestoreService.updateNursery(updated).catchError((e) {
        debugPrint("Error updating nursery in Firestore: $e");
      });
    }
  }

  /// Update nursery photos/images (Backed by Firebase Blaze Plan Storage)
  Future<void> updateNurseryImages({
    required String nurseryId,
    required List<String> images,
  }) async {
    final index = _nurseries.indexWhere((n) => n.id == nurseryId);
    Nursery updated;
    if (index != -1) {
      final old = _nurseries[index];
      updated = old.copyWith(nurseryImages: images);
      _nurseries[index] = updated;
    } else if (loggedInOwnerNursery != null && loggedInOwnerNursery!.id == nurseryId) {
      updated = loggedInOwnerNursery!.copyWith(nurseryImages: images);
      _nurseries.insert(0, updated);
    } else {
      return;
    }

    if (_savedSellerNursery != null && _savedSellerNursery!.id == nurseryId) {
      _savedSellerNursery = updated;
      await _cacheSellerNursery(updated);
    }

    notifyListeners();
    try {
      await _firestoreService.updateNursery(updated);
    } catch (e) {
      debugPrint("Error updating nursery images in Firestore: $e");
    }
  }

  /// Update nursery business categories & specialties
  Future<void> updateNurserySpecialties({
    required String nurseryId,
    required List<String> specialties,
    List<String>? sellerCategoryIds,
  }) async {
    final index = _nurseries.indexWhere((n) => n.id == nurseryId);
    Nursery updated;
    if (index != -1) {
      final old = _nurseries[index];
      updated = old.copyWith(
        specialties: specialties,
        sellerCategoryIds: sellerCategoryIds,
      );
      _nurseries[index] = updated;
    } else if (_savedSellerNursery != null && _savedSellerNursery!.id == nurseryId) {
      updated = _savedSellerNursery!.copyWith(
        specialties: specialties,
        sellerCategoryIds: sellerCategoryIds,
      );
      _nurseries.insert(0, updated);
    } else if (loggedInOwnerNursery != null && loggedInOwnerNursery!.id == nurseryId) {
      updated = loggedInOwnerNursery!.copyWith(
        specialties: specialties,
        sellerCategoryIds: sellerCategoryIds,
      );
      _nurseries.insert(0, updated);
    } else {
      return;
    }

    if (_savedSellerNursery != null && _savedSellerNursery!.id == nurseryId) {
      _savedSellerNursery = updated;
      await _cacheSellerNursery(updated);
    } else if (_currentUser != null && _currentUser!.assignedNurseryId == nurseryId) {
      _savedSellerNursery = updated;
      await _cacheSellerNursery(updated);
    }

    notifyListeners();
    try {
      await _firestoreService.updateNursery(updated);
    } catch (e) {
      debugPrint("Error updating nursery specialties in Firestore: $e");
    }
  }

  /// Automatically add a new category to a nursery (both specialty name and canonical category ID)
  Future<void> addSpecialtyToNursery({
    required String nurseryId,
    required String specialty,
    String? categoryId,
  }) async {
    final cleanSpec = specialty.trim();
    if (cleanSpec.isEmpty) return;

    final n = _nurseries.firstWhere(
      (item) => item.id == nurseryId,
      orElse: () => _savedSellerNursery ?? loggedInOwnerNursery ?? defaultDemoNursery,
    );

    final resolvedCatId = (categoryId != null && categoryId.trim().isNotEmpty)
        ? categoryId.trim()
        : (SellerMaterialCatalog.findById(cleanSpec)?.id ??
            SellerMaterialCatalog.findByName(cleanSpec)?.id);

    final specExists = n.specialties.any(
      (s) => s.toLowerCase().trim() == cleanSpec.toLowerCase(),
    );
    final catIdExists = resolvedCatId == null ||
        n.sellerCategoryIds.any(
          (id) => id.toLowerCase().trim() == resolvedCatId.toLowerCase(),
        );

    if (!specExists || !catIdExists) {
      final updatedSpecs = List<String>.from(n.specialties);
      if (!specExists) updatedSpecs.add(cleanSpec);

      final updatedCatIds = List<String>.from(n.sellerCategoryIds);
      if (resolvedCatId != null && !catIdExists) {
        updatedCatIds.add(resolvedCatId);
      }

      await updateNurserySpecialties(
        nurseryId: nurseryId,
        specialties: updatedSpecs,
        sellerCategoryIds: updatedCatIds,
      );
    }
  }

  /// Logout
  void logout() {
    _currentUser = null;
    _currentRole = UserRole.customer;
    _hasRegisteredSeller = false;
    _savedSellerNursery = null;
    _savedSellerPhone = null;
    _savedSellerPassword = null;
    _clearUserSession();
    notifyListeners();
  }

  // ================= GENERAL SETTERS =================

  void setLanguage(AppLanguage language) async {
    _hasSelectedInitialLanguage = true;
    if (_currentLanguage != language) {
      _currentLanguage = language;
      _selectedCategory = s.translateCategory(_selectedCategory);
      notifyListeners();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', language.name);
      await prefs.setBool('has_selected_initial_language', true);
    } catch (e) {
      debugPrint("Error saving language preference: $e");
    }
  }

  Future<void> markInitialLanguageSelected() async {
    _hasSelectedInitialLanguage = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_selected_initial_language', true);
      if (!prefs.containsKey('app_language')) {
        await prefs.setString('app_language', _currentLanguage.name);
      }
    } catch (e) {
      debugPrint("Error saving has_selected_initial_language: $e");
    }
  }

  void toggleLanguage() {
    setLanguage(_currentLanguage == AppLanguage.mr ? AppLanguage.en : AppLanguage.mr);
  }

  void setRole(UserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  Future<void> _saveLocationPreference(UserLocation location) async {
    if (location.latitude == 0.0 && location.longitude == 0.0) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'saved_user_location_json',
        jsonEncode({
          'cityNameMr': location.cityNameMr,
          'cityNameEn': location.cityNameEn,
          'subAreaMr': location.subAreaMr,
          'subAreaEn': location.subAreaEn,
          'latitude': location.latitude,
          'longitude': location.longitude,
          'isLiveGps': location.isLiveGps,
        }),
      );
    } catch (e) {
      debugPrint("Error saving location preference: $e");
    }
  }

  Future<void> _loadSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('saved_user_location_json');
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final lat = (map['latitude'] is num) ? (map['latitude'] as num).toDouble() : 0.0;
        final lon = (map['longitude'] is num) ? (map['longitude'] as num).toDouble() : 0.0;
        if (lat != 0.0 || lon != 0.0) {
          _currentLocation = UserLocation(
            cityNameMr: map['cityNameMr']?.toString() ?? '',
            cityNameEn: map['cityNameEn']?.toString() ?? '',
            subAreaMr: map['subAreaMr']?.toString() ?? '',
            subAreaEn: map['subAreaEn']?.toString() ?? '',
            latitude: lat,
            longitude: lon,
            isLiveGps: map['isLiveGps'] == true,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Error loading saved location: $e");
    }
  }

  void _applyCityFallbackIfUnresolved(String city, String district) {
    if (_currentLocation.isLiveGps) return;
    final query = city.trim().isNotEmpty ? city.trim() : district.trim();
    if (query.isEmpty || query == "महाराष्ट्र") return;
    final coords = LocationHelper.findCoordinates(city) ?? LocationHelper.findCoordinates(district);
    if (coords != null) {
      _currentLocation = UserLocation(
        cityNameMr: query,
        cityNameEn: LocationHelper.cleanCityName(query),
        subAreaMr: "",
        subAreaEn: "",
        latitude: coords.lat,
        longitude: coords.lon,
        isLiveGps: false,
      );
      _saveLocationPreference(_currentLocation);
      notifyListeners();
    }
  }

  void updateLocation(UserLocation location) {
    _currentLocation = location;
    _saveLocationPreference(location);
    notifyListeners();
  }

  /// Fetches real mobile GPS location and updates customer's current location
  Future<LocationResult> fetchLiveLocation() async {
    _isFetchingLocation = true;
    _lastLocationError = null;
    notifyListeners();

    final result = await LocationHelper.fetchCurrentDeviceLocation();
    _isFetchingLocation = false;

    if (result.isSuccess && result.location != null) {
      _currentLocation = result.location!;
      _lastLocationError = null;
      _saveLocationPreference(_currentLocation);
    } else {
      _lastLocationError = result.getErrorMessage(isMarathi);
    }

    notifyListeners();
    return result;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setFilterOnlyInStock(bool onlyInStock) {
    _filterOnlyInStock = onlyInStock;
    notifyListeners();
  }

  void setMaxPriceFilter(double? maxPrice) {
    _maxPriceFilter = maxPrice;
    notifyListeners();
  }

  void setMaxDistanceFilterKm(double? maxDistanceKm) {
    _maxDistanceFilterKm = maxDistanceKm;
    notifyListeners();
  }

  void clearFilters() {
    _filterOnlyInStock = false;
    _maxPriceFilter = null;
    _maxDistanceFilterKm = null;
    notifyListeners();
  }

  /// Calculates distance from user's current location to a given nursery
  double getDistanceToNursery(Nursery nursery) {
    if (!hasResolvedLocation) return 0.0;
    final coords = LocationHelper.getEffectiveCoordinates(
      latitude: nursery.latitude,
      longitude: nursery.longitude,
      city: nursery.city,
      district: nursery.district,
      address: nursery.address,
    );
    if (coords.latitude == 0.0 && coords.longitude == 0.0) return 0.0;
    return LocationHelper.calculateDistance(
      _currentLocation.latitude,
      _currentLocation.longitude,
      coords.latitude,
      coords.longitude,
    );
  }

  /// Returns approved nurseries sorted nearest first!
  List<Nursery> getNearbyNurseries() {
    final approved = _nurseries.where((n) => n.isApproved).toList();
    approved.sort((a, b) {
      final da = getDistanceToNursery(a);
      final db = getDistanceToNursery(b);
      if (da <= 0 && db > 0) return 1;
      if (db <= 0 && da > 0) return -1;
      return da.compareTo(db);
    });
    return approved;
  }

  /// Nursery by ID lookup
  Nursery? getNurseryById(String nurseryId) {
    try {
      return _nurseries.firstWhere((n) => n.id == nurseryId);
    } catch (_) {
      return null;
    }
  }

  /// Get all plants and products matching a specific material or plant category
  List<Plant> getPlantsForCategory(String categoryKey) {
    final catItem = SellerMaterialCatalog.findById(categoryKey) ??
        SellerMaterialCatalog.findByName(categoryKey);

    return _plants.where((p) {
      if (!p.isActive) return false;
      if (catItem == null) {
        final q = categoryKey.toLowerCase();
        return p.category.toLowerCase().contains(q) ||
            p.nameMr.toLowerCase().contains(q) ||
            p.nameEn.toLowerCase().contains(q);
      }

      final catNameMr = catItem.nameMr.toLowerCase();
      final catNameEn = catItem.nameEn.toLowerCase();
      final pCat = p.category.toLowerCase();
      final pCatId = (p.categoryId ?? '').toLowerCase().trim();
      final pSubcat = (p.subcategory ?? '').toLowerCase();

      // 0. Exact canonical categoryId match
      if (pCatId.isNotEmpty && pCatId == catItem.id) {
        return true;
      }

      // 1. Direct or partial match on category name or ID
      if (pCat == catItem.id ||
          pCat.contains(catNameMr) ||
          catNameMr.contains(pCat) ||
          pCat.contains(catNameEn) ||
          catNameEn.contains(pCat) ||
          pCat.contains(catItem.id) ||
          catItem.id.contains(pCat)) {
        return true;
      }

      // 2. Match against subcategories
      if (pSubcat.isNotEmpty) {
        for (final item in catItem.subItems) {
          if (pSubcat.contains(item.nameMr.toLowerCase()) ||
              pSubcat.contains(item.nameEn.toLowerCase()) ||
              item.nameMr.toLowerCase().contains(pSubcat) ||
              item.id == pSubcat) {
            return true;
          }
        }
      }

      // 3. Match against product names
      final nameMr = p.nameMr.toLowerCase();
      final nameEn = p.nameEn.toLowerCase();
      for (final item in catItem.subItems) {
        if (nameMr.contains(item.nameMr.toLowerCase()) ||
            nameEn.contains(item.nameEn.toLowerCase())) {
          return true;
        }
      }

      // 4. Check nursery category (strict match only)
      final nursery = getNurseryById(p.nurseryId) ??
          ((p.nurseryId == _savedSellerNursery?.id) ? _savedSellerNursery : null);
      if (nursery != null) {
        if (nursery.sellerCategoryIds.isNotEmpty &&
            nursery.sellerCategoryIds.contains(catItem.id)) {
          return true;
        }
        final hasExactSpec = nursery.specialties.any((spec) {
          final sLower = spec.toLowerCase().trim();
          return sLower == catItem.id ||
              sLower == catNameMr ||
              sLower == catNameEn;
        });
        if (hasExactSpec && (catItem.id == 'nursery_plants' || catItem.id == 'live_plants')) {
          return true;
        }
      }

      // 5. Keyword mapping for categories
      final id = catItem.id;
      if ((id == 'nursery_plants' || id == 'live_plants') &&
          (pCat.contains('झाड') ||
              pCat.contains('रोप') ||
              pCat.contains('कलम') ||
              pCat.contains('फुल') ||
              pCat.contains('फळ') ||
              pCat.contains('भाजी') ||
              pCat.contains('plant') ||
              pCat.contains('tree') ||
              pCat.contains('flower') ||
              pCat.contains('fruit'))) {
        return true;
      }
      if (id == 'tissue_culture' &&
          (pCat.contains('टिश्यु') ||
              pCat.contains('tissue') ||
              nameMr.contains('टिश्यु') ||
              nameEn.contains('tissue'))) {
        return true;
      }
      if (id == 'cocopeat' &&
          (pCat.contains('कोकोपीट') ||
              pCat.contains('माती') ||
              pCat.contains('cocopeat') ||
              pCat.contains('soil') ||
              pCat.contains('media'))) {
        return true;
      }
      if ((id == 'seeds_producer' || id == 'seeds_fertilizers') &&
          (pCat.contains('बियाण') ||
              pCat.contains('खत') ||
              pCat.contains('औषध') ||
              pCat.contains('seed') ||
              pCat.contains('fertilizer') ||
              pCat.contains('pesticide'))) {
        return true;
      }
      if ((id == 'nursery_trays' || id == 'pots_trays_bags') &&
          (pCat.contains('कुंड') ||
              pCat.contains('ट्रे') ||
              pCat.contains('बॅग') ||
              pCat.contains('पिशव्या') ||
              pCat.contains('pot') ||
              pCat.contains('planter') ||
              pCat.contains('tray') ||
              pCat.contains('bag'))) {
        return true;
      }
      if (id == 'greenhouse_shadenet' &&
          (pCat.contains('शेडनेट') ||
              pCat.contains('ग्रीन') ||
              pCat.contains('पॉली') ||
              pCat.contains('ताडपत्री') ||
              pCat.contains('shade') ||
              pCat.contains('net') ||
              pCat.contains('polyhouse') ||
              pCat.contains('greenhouse'))) {
        return true;
      }
      if ((id == 'machinery_equipment' || id == 'machinery') &&
          (pCat.contains('मशिनरी') ||
              pCat.contains('अवजार') ||
              pCat.contains('कटर') ||
              pCat.contains('मशीन') ||
              pCat.contains('उपकरण') ||
              pCat.contains('tool') ||
              pCat.contains('machine') ||
              pCat.contains('equipment'))) {
        return true;
      }
      if (id == 'organic_fertilizers' &&
          (pCat.contains('ऑरगॅनिक') ||
              pCat.contains('सेंद्रिय') ||
              pCat.contains('जैविक') ||
              pCat.contains('गांडूळ') ||
              pCat.contains('organic') ||
              pCat.contains('compost') ||
              pCat.contains('bio'))) {
        return true;
      }
      if (id == 'cattle_feed' &&
          (pCat.contains('पशु') ||
              pCat.contains('चारा') ||
              pCat.contains('खाद्य') ||
              pCat.contains('feed') ||
              pCat.contains('cattle') ||
              pCat.contains('fodder'))) {
        return true;
      }
      if (id == 'craft_marking' &&
          (pCat.contains('क्रॉपकव्हर') ||
              pCat.contains('मल्चिंग') ||
              pCat.contains('सुतळी') ||
              pCat.contains('पॅकिंग') ||
              pCat.contains('लेबल') ||
              pCat.contains('टॅग') ||
              pCat.contains('mulch') ||
              pCat.contains('cover') ||
              pCat.contains('twine') ||
              pCat.contains('tag'))) {
        return true;
      }
      if (id == 'irrigation' &&
          (pCat.contains('इरिगेशन') ||
              pCat.contains('सिंचन') ||
              pCat.contains('ठिबक') ||
              pCat.contains('पाईप') ||
              pCat.contains('drip') ||
              pCat.contains('pipe') ||
              pCat.contains('irrigation') ||
              pCat.contains('water') ||
              pCat.contains('spray'))) {
        return true;
      }
      if (id == 'plastic_covers' &&
          (pCat.contains('ताडपत्री') ||
              pCat.contains('कागद') ||
              pCat.contains('शेततळे') ||
              pCat.contains('लाउपत्री') ||
              pCat.contains('tarpaulin') ||
              pCat.contains('plastic') ||
              pCat.contains('pond') ||
              pCat.contains('sheet'))) {
        return true;
      }
      if (id == 'tractor_hardware' &&
          (pCat.contains('ट्रॅक्टर') ||
              pCat.contains('हार्डवेअर') ||
              pCat.contains('टुल्स') ||
              pCat.contains('ब्लेड') ||
              pCat.contains('tractor') ||
              pCat.contains('hardware') ||
              pCat.contains('cutter'))) {
        return true;
      }
      if ((id == 'soil_water_testing' || id == 'lab_supplies') &&
          (pCat.contains('प्रयोगशाळा') ||
              pCat.contains('परीक्षण') ||
              pCat.contains('लॅब') ||
              pCat.contains('माती परीक्षण') ||
              pCat.contains('पाणी परीक्षण') ||
              pCat.contains('lab') ||
              pCat.contains('test') ||
              pCat.contains('chemical'))) {
        return true;
      }
      if (id == 'aquaculture' &&
          (pCat.contains('मत्स्य') ||
              pCat.contains('फिश') ||
              pCat.contains('मासे') ||
              pCat.contains('fish') ||
              pCat.contains('aqua') ||
              pCat.contains('seed') ||
              pCat.contains('feed'))) {
        return true;
      }

      return false;
    }).toList();
  }

  /// Search & filter feature:
  /// Finds matching plants and sorts them by nearest nursery first!
  /// Supports multilingual cross-language search, transliteration, and nursery details.
  List<PlantSearchResult> getFilteredPlantResults() {
    final query = _searchQuery.trim();
    final cat = _selectedCategory;

    final List<PlantSearchResult> results = [];

    for (final plant in _plants) {
      if (!plant.isActive) continue;

      final cleanCat = cat.trim().toLowerCase();
      final isAll = cleanCat == "सर्व" || cleanCat == "all" || cleanCat.isEmpty;
      if (!isAll &&
          s.translateCategory(plant.category).toLowerCase() != s.translateCategory(cat).toLowerCase()) {
        continue;
      }

      // Filter by In-Stock availability
      if (_filterOnlyInStock && !plant.hasStock) {
        continue;
      }

      // Filter by Maximum Price
      if (_maxPriceFilter != null && plant.minPrice > _maxPriceFilter!) {
        continue;
      }

      Nursery? nursery = getNurseryById(plant.nurseryId);
      if (nursery == null) {
        if (_nurseries.isNotEmpty) {
          nursery = _nurseries.firstWhere((n) => n.isApproved, orElse: () => _nurseries.first);
        } else {
          nursery = Nursery(
            id: plant.nurseryId.isNotEmpty ? plant.nurseryId : "admin_nursery",
            ownerUid: "admin",
            nurseryName: "ट्री बाजार प्रमाणित नर्सरी",
            nurseryNameEn: "Tree Bazzar Verified Nursery",
            ownerName: "ॲडमिन",
            ownerNameEn: "Admin",
            phone: "9876543210",
            whatsapp: "9876543210",
            address: "महाराष्ट्र",
            city: "सांगली",
            district: "सांगली",
            latitude: _currentLocation.latitude,
            longitude: _currentLocation.longitude,
            nurseryImages: plant.imageUrl.isNotEmpty ? [plant.imageUrl] : [],
            status: NurseryStatus.approved,
            isVerified: true,
          );
        }
      }

      // Multilingual, cross-script, phonetic & transliteration search matching
      if (query.isNotEmpty) {
        final matches = MultilingualSearchHelper.matches(
          plant: plant,
          nursery: nursery,
          query: query,
        );
        if (!matches) continue;
      }

      final dist = getDistanceToNursery(nursery);

      // Filter by Maximum Distance
      if (_maxDistanceFilterKm != null && dist > _maxDistanceFilterKm!) {
        continue;
      }
      results.add(PlantSearchResult(
        plant: plant,
        nursery: nursery,
        distanceKm: dist,
      ));
    }

    results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return results;
  }

  // --- Nursery Owner Operations ---
  Nursery? get loggedInOwnerNursery {
    if (_currentUser == null) {
      return null;
    }

    // 1. Match by assignedNurseryId
    if (_currentUser!.assignedNurseryId != null && _currentUser!.assignedNurseryId!.isNotEmpty) {
      try {
        return _nurseries.firstWhere((n) => n.id == _currentUser!.assignedNurseryId);
      } catch (_) {}
    }

    // 2. Match by ownerUid
    try {
      return _nurseries.firstWhere((n) => n.ownerUid == _currentUser!.uid);
    } catch (_) {}

    // 3. Match by normalized 10-digit phone number
    final cleanPhone = _normalizePhone10(_currentUser!.phone);
    if (cleanPhone.isNotEmpty) {
      try {
        return _nurseries.firstWhere((n) {
          final nPhone = _normalizePhone10(n.phone);
          final nWa = _normalizePhone10(n.whatsapp);
          return nPhone == cleanPhone ||
              nWa == cleanPhone ||
              n.additionalPhones.any((p) => _normalizePhone10(p) == cleanPhone);
        });
      } catch (_) {}
    }

    // 4. Fallback to cached persistent seller nursery if user is nurseryAdmin
    if (_currentUser!.role == UserRole.nurseryAdmin && _savedSellerNursery != null) {
      return _savedSellerNursery;
    }

    // 5. Default demo fallback if selected
    if (_currentUser!.assignedNurseryId == "nursery_01") {
      return defaultDemoNursery;
    }

    return null;
  }

  List<Plant> get myNurseryPlants {
    final n = loggedInOwnerNursery ?? _savedSellerNursery;
    if (n == null) return [];
    final cleanId = n.id.trim();
    if (cleanId.isEmpty) return [];
    return _plants.where((p) => p.nurseryId == cleanId).toList();
  }

  /// Strictly retrieve plants owned by a specific nursery ID
  List<Plant> getPlantsForNursery(String nurseryId) {
    final cleanId = nurseryId.trim();
    if (cleanId.isEmpty) return [];
    return _plants.where((p) => p.nurseryId == cleanId).toList();
  }

  void addPlant(Plant plant) {
    String effectiveNurseryId = plant.nurseryId.trim();
    if (effectiveNurseryId.isEmpty) {
      effectiveNurseryId = loggedInOwnerNursery?.id ?? _savedSellerNursery?.id ?? "";
    }
    final plantWithTimestamp = plant.copyWith(
      nurseryId: effectiveNurseryId,
      updatedAt: DateTime.now(),
    );
    _plants.removeWhere((p) => p.id == plantWithTimestamp.id);
    _plants.insert(0, plantWithTimestamp);
    _cacheLocalPlants();
    notifyListeners();
    _firestoreService.addPlant(plantWithTimestamp).catchError((e) {
      debugPrint("Error writing new plant to Firestore: $e");
    });
  }

  void updatePlant(Plant updatedPlant) {
    String effectiveNurseryId = updatedPlant.nurseryId.trim();
    if (effectiveNurseryId.isEmpty) {
      effectiveNurseryId = loggedInOwnerNursery?.id ?? _savedSellerNursery?.id ?? "";
    }
    final plantWithTimestamp = updatedPlant.copyWith(
      nurseryId: effectiveNurseryId,
      updatedAt: DateTime.now(),
    );
    final index = _plants.indexWhere((p) => p.id == plantWithTimestamp.id);
    if (index != -1) {
      _plants[index] = plantWithTimestamp;
    } else {
      _plants.insert(0, plantWithTimestamp);
    }
    _cacheLocalPlants();
    notifyListeners();

    _firestoreService.updatePlant(plantWithTimestamp).catchError((e) {
      debugPrint("Error updating plant in Firestore: $e");
    });
  }

  void deletePlant(String plantId) {
    _plants.removeWhere((p) => p.id == plantId);
    _cacheLocalPlants();
    notifyListeners();
    _firestoreService.deletePlant(plantId).catchError((e) {
      debugPrint("Error deleting plant from Firestore: $e");
    });
  }

  void toggleVarietyStock(String plantId, int varietyIndex) {
    final pIndex = _plants.indexWhere((p) => p.id == plantId);
    if (pIndex != -1) {
      final plant = _plants[pIndex];
      // Security check
      if (!isSuperAdmin && plant.nurseryId != loggedInOwnerNursery?.id) {
        debugPrint("Unauthorized: Cannot modify stock of another nursery.");
        return;
      }
      final currentVariety = plant.varieties[varietyIndex];
      final newInStock = !currentVariety.inStock;
      final updatedVariety = currentVariety.copyWith(
        inStock: newInStock,
        stockCount: newInStock ? 50 : 0,
      );
      final updatedList = List<PlantVariety>.from(plant.varieties);
      updatedList[varietyIndex] = updatedVariety;
      final updatedPlant = plant.copyWith(
        varieties: updatedList,
        updatedAt: DateTime.now(),
      );
      _plants[pIndex] = updatedPlant;
      notifyListeners();

      _firestoreService.updatePlant(updatedPlant).catchError((e) {
        debugPrint("Error updating variety stock in Firestore: $e");
      });
    }
  }

  void updateVarietyStockCount(String plantId, int varietyIndex, int newCount) {
    final pIndex = _plants.indexWhere((p) => p.id == plantId);
    if (pIndex != -1) {
      final plant = _plants[pIndex];
      if (!isSuperAdmin && plant.nurseryId != loggedInOwnerNursery?.id) {
        debugPrint("Unauthorized: Cannot modify stock of another nursery.");
        return;
      }
      final currentVariety = plant.varieties[varietyIndex];
      final updatedVariety = currentVariety.copyWith(
        stockCount: newCount,
        inStock: newCount > 0,
      );
      final updatedList = List<PlantVariety>.from(plant.varieties);
      updatedList[varietyIndex] = updatedVariety;
      final updatedPlant = plant.copyWith(
        varieties: updatedList,
        updatedAt: DateTime.now(),
      );
      _plants[pIndex] = updatedPlant;
      notifyListeners();

      _firestoreService.updatePlant(updatedPlant).catchError((e) {
        debugPrint("Error updating variety stock in Firestore: $e");
      });
    }
  }

  // ================= VIRTUAL GARDEN & CARE OPERATIONS =================

  bool isInGarden(String plantId) {
    return _myGarden.any((g) => g.plantId == plantId);
  }

  void addToGarden(
    Plant plant, {
    String? customNickname,
    String locationType = "Outdoor",
    int wateringIntervalDays = 2,
  }) {
    if (isInGarden(plant.id)) return;

    final newGardenItem = UserGardenPlant(
      id: "garden_${DateTime.now().millisecondsSinceEpoch}",
      plantId: plant.id,
      customNickname: (customNickname != null && customNickname.trim().isNotEmpty)
          ? customNickname.trim()
          : plant.getName(true),
      customNicknameEn: (customNickname != null && customNickname.trim().isNotEmpty)
          ? customNickname.trim()
          : plant.getName(false),
      plantNameMr: plant.getName(true),
      plantNameEn: plant.getName(false),
      imageUrl: plant.imageUrl,
      category: plant.category,
      locationType: locationType,
      wateringIntervalDays: wateringIntervalDays,
      addedDate: DateTime.now(),
      lastWateredDate: DateTime.now(),
      notes: [isMarathi ? "माझ्या बागेत जोडले." : "Added to my plants."],
    );

    _myGarden.insert(0, newGardenItem);
    notifyListeners();
  }

  void waterGardenPlant(String gardenPlantId) {
    final idx = _myGarden.indexWhere((g) => g.id == gardenPlantId);
    if (idx != -1) {
      _myGarden[idx].waterNow();
      notifyListeners();
    }
  }

  void waterAllGardenPlants() {
    for (final plant in _myGarden) {
      plant.waterNow();
    }
    notifyListeners();
  }

  void fertilizeGardenPlant(String gardenPlantId) {
    final idx = _myGarden.indexWhere((g) => g.id == gardenPlantId);
    if (idx != -1) {
      _myGarden[idx].fertilizeNow();
      notifyListeners();
    }
  }

  void addGardenNote(String gardenPlantId, String note) {
    if (note.trim().isEmpty) return;
    final idx = _myGarden.indexWhere((g) => g.id == gardenPlantId);
    if (idx != -1) {
      _myGarden[idx].notes.insert(0, note.trim());
      notifyListeners();
    }
  }

  void removeFromGarden(String gardenPlantId) {
    _myGarden.removeWhere((g) => g.id == gardenPlantId);
    notifyListeners();
  }

  // ================= FAVORITES & SAVED =================

  bool isPlantFavorite(String plantId) => _favoritePlantIds.contains(plantId);
  bool isNurseryFavorite(String nurseryId) => _favoriteNurseryIds.contains(nurseryId);

  void togglePlantFavorite(String plantId) {
    if (_favoritePlantIds.contains(plantId)) {
      _favoritePlantIds.remove(plantId);
    } else {
      _favoritePlantIds.add(plantId);
    }
    notifyListeners();
    _saveFavoritesToStorage();
  }

  void toggleNurseryFavorite(String nurseryId) {
    if (_favoriteNurseryIds.contains(nurseryId)) {
      _favoriteNurseryIds.remove(nurseryId);
    } else {
      _favoriteNurseryIds.add(nurseryId);
    }
    notifyListeners();
    _saveFavoritesToStorage();
  }

  Future<void> _saveFavoritesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('fav_plants', _favoritePlantIds.toList());
      await prefs.setStringList('fav_nurseries', _favoriteNurseryIds.toList());

      if (_currentUser != null) {
        _firestoreService.saveUserFavorites(
          _currentUser!.uid,
          _favoritePlantIds.toList(),
          _favoriteNurseryIds.toList(),
        );
      }
    } catch (e) {
      debugPrint("Error saving favorites: $e");
    }
  }

  Future<void> _loadFavoritesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pList = prefs.getStringList('fav_plants') ?? [];
      final nList = prefs.getStringList('fav_nurseries') ?? [];
      _favoritePlantIds.addAll(pList);
      _favoriteNurseryIds.addAll(nList);

      if (_currentUser != null) {
        final cloudFavs = await _firestoreService.getUserFavorites(_currentUser!.uid);
        _favoritePlantIds.addAll(cloudFavs['plants'] ?? []);
        _favoriteNurseryIds.addAll(cloudFavs['nurseries'] ?? []);
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading favorites: $e");
    }
  }

  // ================= ANALYTICS TRACKING =================

  void trackProfileView(String nurseryId) {
    _recordLocalAnalytics(nurseryId, isProfileView: true);
    _firestoreService.trackEvent(nurseryId: nurseryId, isProfileView: true);
  }

  void trackPlantDetailView(String nurseryId) {
    _recordLocalAnalytics(nurseryId, isPlantDetailView: true);
    _firestoreService.trackEvent(nurseryId: nurseryId, isPlantDetailView: true);
  }

  void trackWhatsappClick(String nurseryId) {
    _recordLocalAnalytics(nurseryId, isWhatsappClick: true);
    _firestoreService.trackEvent(nurseryId: nurseryId, isWhatsappClick: true);
  }

  void trackCallClick(String nurseryId) {
    _recordLocalAnalytics(nurseryId, isCallClick: true);
    _firestoreService.trackEvent(nurseryId: nurseryId, isCallClick: true);
  }

  void trackBulkEnquiry(String nurseryId) {
    _recordLocalAnalytics(nurseryId, isBulkEnquiry: true);
    _firestoreService.trackEvent(nurseryId: nurseryId, isBulkEnquiry: true);
  }

  void _recordLocalAnalytics(
    String nurseryId, {
    bool isProfileView = false,
    bool isPlantDetailView = false,
    bool isWhatsappClick = false,
    bool isCallClick = false,
    bool isBulkEnquiry = false,
  }) {
    if (nurseryId.isEmpty) return;
    final current = _nurseryAnalyticsCache[nurseryId] ??
        NurseryAnalytics(
          nurseryId: nurseryId,
          profileViews: 0,
          plantDetailViews: 0,
          whatsappClicks: 0,
          callClicks: 0,
          bulkEnquiries: 0,
        );
    final updated = current.copyWith(
      profileViews: isProfileView ? current.profileViews + 1 : current.profileViews,
      plantDetailViews: isPlantDetailView ? current.plantDetailViews + 1 : current.plantDetailViews,
      whatsappClicks: isWhatsappClick ? current.whatsappClicks + 1 : current.whatsappClicks,
      callClicks: isCallClick ? current.callClicks + 1 : current.callClicks,
      bulkEnquiries: isBulkEnquiry ? current.bulkEnquiries + 1 : current.bulkEnquiries,
      lastUpdated: DateTime.now(),
    );
    _nurseryAnalyticsCache[nurseryId] = updated;
    _saveAnalyticsToPrefs(updated);
    notifyListeners();
  }

  Future<void> _saveAnalyticsToPrefs(NurseryAnalytics analytics) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('analytics_${analytics.nurseryId}', jsonEncode(analytics.toMap()));
    } catch (e) {
      debugPrint("Error saving analytics to prefs: $e");
    }
  }

  Future<void> loadAnalyticsForNursery(String nurseryId) async {
    if (nurseryId.isEmpty) return;
    try {
      // 1. Load from local cache first
      final prefs = await SharedPreferences.getInstance();
      final savedStr = prefs.getString('analytics_$nurseryId');
      if (savedStr != null && savedStr.isNotEmpty) {
        final map = jsonDecode(savedStr) as Map<String, dynamic>;
        _nurseryAnalyticsCache[nurseryId] = NurseryAnalytics.fromMap(map, nurseryId);
        notifyListeners();
      }

      // 2. Fetch live data from Firestore
      final cloudAnalytics = await _firestoreService.getNurseryAnalytics(nurseryId);
      if (cloudAnalytics != null) {
        final local = _nurseryAnalyticsCache[nurseryId] ?? NurseryAnalytics(nurseryId: nurseryId);
        final merged = NurseryAnalytics(
          nurseryId: nurseryId,
          profileViews: cloudAnalytics.profileViews > local.profileViews ? cloudAnalytics.profileViews : local.profileViews,
          plantDetailViews: cloudAnalytics.plantDetailViews > local.plantDetailViews ? cloudAnalytics.plantDetailViews : local.plantDetailViews,
          whatsappClicks: cloudAnalytics.whatsappClicks > local.whatsappClicks ? cloudAnalytics.whatsappClicks : local.whatsappClicks,
          callClicks: cloudAnalytics.callClicks > local.callClicks ? cloudAnalytics.callClicks : local.callClicks,
          bulkEnquiries: cloudAnalytics.bulkEnquiries > local.bulkEnquiries ? cloudAnalytics.bulkEnquiries : local.bulkEnquiries,
          lastUpdated: DateTime.now(),
        );
        _nurseryAnalyticsCache[nurseryId] = merged;
        _saveAnalyticsToPrefs(merged);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading analytics: $e");
    }
  }

  Stream<NurseryAnalytics?> streamAnalyticsForNursery(String nurseryId) {
    return _firestoreService.streamNurseryAnalytics(nurseryId);
  }

  NurseryAnalytics getAnalyticsForNursery(String nurseryId) {
    return _nurseryAnalyticsCache[nurseryId] ??
        NurseryAnalytics(
          nurseryId: nurseryId,
          profileViews: 0,
          plantDetailViews: 0,
          whatsappClicks: 0,
          callClicks: 0,
          bulkEnquiries: 0,
        );
  }

  // ================= BULK ENQUIRY =================

  Future<void> submitFarmerEnquiry({
    required Plant plant,
    required PlantVariety variety,
    required int quantity,
    required Nursery nursery,
    String? note,
  }) async {
    final enquiry = FarmerEnquiry(
      id: "enq_${DateTime.now().millisecondsSinceEpoch}",
      plantId: plant.id,
      plantName: plant.getName(isMarathi),
      varietyName: variety.varietyName,
      pricePerPlant: variety.price,
      quantity: quantity,
      totalEstimatedAmount: variety.price * quantity,
      customerName: _currentUser?.name ?? "शेतकरी / ग्राहक",
      customerPhone: _currentUser?.phone ?? "नोंदणीकृत नाही",
      customerLocation: _currentLocation.cityName,
      nurseryId: nursery.id,
      nurseryName: nursery.nurseryName,
      nurseryPhone: nursery.phone,
      timestamp: DateTime.now(),
      note: note,
    );

    trackBulkEnquiry(nursery.id);
    _enquiries.insert(0, enquiry);
    notifyListeners();
    await _firestoreService.saveEnquiry(enquiry);
  }

  /// Submit a general open bulk plant requirement from farmers
  Future<void> submitGeneralBulkRequirement({
    required String plantName,
    required String category,
    required int quantity,
    required String customerName,
    required String customerPhone,
    required String district,
    String? note,
  }) async {
    final enquiry = FarmerEnquiry(
      id: "lead_${DateTime.now().millisecondsSinceEpoch}",
      plantId: "",
      plantName: plantName,
      varietyName: category,
      pricePerPlant: 0.0,
      quantity: quantity,
      totalEstimatedAmount: 0.0,
      customerName: customerName.isNotEmpty ? customerName : (_currentUser?.name ?? "शेतकरी"),
      customerPhone: customerPhone.isNotEmpty ? customerPhone : (_currentUser?.phone ?? ""),
      customerLocation: district.isNotEmpty ? district : _currentLocation.cityName,
      nurseryId: "",
      nurseryName: isMarathi ? "सर्व रोपवाटिका (All Nurseries)" : "All Nurseries",
      nurseryPhone: "",
      timestamp: DateTime.now(),
      note: note,
    );

    _enquiries.insert(0, enquiry);
    notifyListeners();
    await _firestoreService.saveEnquiry(enquiry);
  }

  // ================= CUSTOMER REPORTS =================

  Future<void> submitCustomerReport({
    required String targetType,
    required String targetId,
    required String targetTitle,
    required String nurseryId,
    required String nurseryName,
    required ReportReason reason,
    required String description,
  }) async {
    final report = CustomerReport(
      id: "rep_${DateTime.now().millisecondsSinceEpoch}",
      reporterUid: _currentUser?.uid ?? "guest_user",
      reporterName: _currentUser?.name ?? "ग्राहक",
      reporterPhone: _currentUser?.phone ?? "",
      targetType: targetType,
      targetId: targetId,
      targetTitle: targetTitle,
      nurseryId: nurseryId,
      nurseryName: nurseryName,
      reason: reason,
      description: description,
      createdAt: DateTime.now(),
    );

    _reports.insert(0, report);
    notifyListeners();
    await _firestoreService.submitReport(report);
  }

  Future<void> refreshReports() async {
    if (!isSuperAdmin) return;
    final fresh = await _firestoreService.getReportsOnce();
    if (fresh.isNotEmpty) {
      _reports = fresh;
      notifyListeners();
    }
  }

  Future<void> updateReportStatus(String reportId, ReportStatus status, [String? notes]) async {
    if (!isSuperAdmin) return;
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx != -1) {
      _reports[idx] = _reports[idx].copyWith(status: status, adminNotes: notes);
      notifyListeners();
      await _firestoreService.updateReportStatus(reportId, status, notes);
    }
  }

  // ================= SUPER ADMIN OPERATIONS =================

  void adminApproveNursery(String nurseryId) {
    if (!isSuperAdmin) return;
    final idx = _nurseries.indexWhere((n) => n.id == nurseryId);
    if (idx != -1) {
      final updated = _nurseries[idx].copyWith(
        status: NurseryStatus.approved,
        isVerified: true,
      );
      _nurseries[idx] = updated;
      notifyListeners();
      _firestoreService.updateNursery(updated);
    }
  }

  void adminSuspendNursery(String nurseryId) {
    if (!isSuperAdmin) return;
    final idx = _nurseries.indexWhere((n) => n.id == nurseryId);
    if (idx != -1) {
      final updated = _nurseries[idx].copyWith(
        status: NurseryStatus.suspended,
        isVerified: false,
      );
      _nurseries[idx] = updated;
      notifyListeners();
      _firestoreService.updateNursery(updated);
    }
  }

  void adminRejectNursery(String nurseryId, [String? reason]) {
    if (!isSuperAdmin) return;
    final idx = _nurseries.indexWhere((n) => n.id == nurseryId);
    if (idx != -1) {
      final updated = _nurseries[idx].copyWith(
        status: NurseryStatus.rejected,
        rejectionReason: reason,
        isVerified: false,
      );
      _nurseries[idx] = updated;
      notifyListeners();
      _firestoreService.updateNursery(updated);
    }
  }

  // ================= ADVERTISEMENT METHODS =================

  Future<bool> saveAdvertisement(Advertisement ad) async {
    final success = await _firestoreService.saveAdvertisement(ad);
    if (success) {
      final idx = _advertisements.indexWhere((a) => a.id == ad.id);
      if (idx != -1) {
        _advertisements[idx] = ad;
      } else {
        _advertisements.insert(0, ad);
      }
      notifyListeners();
    }
    return success;
  }

  Future<bool> toggleAdvertisement(String adId, bool isActive) async {
    final success = await _firestoreService.toggleAdvertisementStatus(adId, isActive);
    if (success) {
      final idx = _advertisements.indexWhere((a) => a.id == adId);
      if (idx != -1) {
        _advertisements[idx] = _advertisements[idx].copyWith(isActive: isActive);
        notifyListeners();
      }
    }
    return success;
  }

  Future<bool> deleteAdvertisement(String adId) async {
    final success = await _firestoreService.deleteAdvertisement(adId);
    if (success) {
      _advertisements.removeWhere((a) => a.id == adId);
      notifyListeners();
    }
    return success;
  }
}
