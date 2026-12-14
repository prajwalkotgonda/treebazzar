import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/main.dart';
import 'package:treebazzar/models/analytics_model.dart';
import 'package:treebazzar/models/enquiry_model.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/models/report_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/models/user_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/splash_screen.dart';
import 'package:treebazzar/services/location_helper.dart';

void main() {
  testWidgets('Tree Bazaar app loads splash and navigates to role selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TreeBazzarApp());

    // Initially on splash screen
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('ट्री बाजार'), findsOneWidget);

    // Advance time past the splash delay and settle into role selection
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Should now be on Role Selection Screen
    expect(find.text('तुम्ही कोण?'), findsOneWidget);
    expect(find.text('ग्राहक'), findsOneWidget);
    expect(find.text('उत्पादक'), findsOneWidget);
  });

  group('Feature 1: Smart Plant Search & Filters', () {
    late TreeBazzarProvider provider;
    late Nursery sampleNursery;
    late Plant samplePlant;

    setUp(() {
      provider = TreeBazzarProvider();
      sampleNursery = Nursery(
        id: 'nursery_01',
        ownerUid: 'owner_01',
        nurseryName: 'ग्रीन व्हॅली नर्सरी',
        nurseryNameEn: 'Green Valley Nursery',
        ownerName: 'भूषण पाटील',
        ownerNameEn: 'Bhushan Patil',
        phone: '9822012345',
        whatsapp: '9822012345',
        address: 'कवलापूर रोड',
        city: 'सांगली',
        district: 'सांगली',
        latitude: 16.9824, // ~16 km away from preset location
        longitude: 74.6815,
        nurseryImages: [],
        status: NurseryStatus.approved,
        isVerified: true,
      );

      samplePlant = Plant(
        id: 'plant_01',
        nurseryId: 'nursery_01',
        nameMr: 'झेंडू रोपे',
        nameEn: 'Marigold Seedlings',
        category: 'फुलझाडे',
        description: 'उत्कृष्ट दर्जाची रोपे',
        descriptionEn: 'High quality seedlings',
        imageUrl: '',
        varieties: [
          PlantVariety(
            varietyName: 'कलकत्ता ऑरेंज',
            varietyNameEn: 'Calcutta Orange',
            price: 5.0,
            inStock: true,
            stockCount: 100,
          ),
          PlantVariety(
            varietyName: 'पिवळा झेंडू',
            varietyNameEn: 'Yellow Marigold',
            price: 8.0,
            inStock: false,
            stockCount: 0,
          ),
        ],
        isActive: true,
      );

      provider.setInitialDataForTesting(
        nurseries: [sampleNursery],
        plants: [samplePlant],
      );
    });

    test('Searches plant by Marathi and English names & varieties', () {
      provider.setSearchQuery('झेंडू');
      var results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));
      expect(results.first.plant.nameMr, equals('झेंडू रोपे'));

      provider.setSearchQuery('Marigold');
      results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));

      provider.setSearchQuery('कलकत्ता');
      results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));
    });

    test('Filter by In-Stock availability', () {
      provider.setSearchQuery('');
      provider.setFilterOnlyInStock(true);
      var results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));

      // Make all varieties out of stock
      final outPlant = samplePlant.copyWith(
        varieties: [
          samplePlant.varieties[0].copyWith(inStock: false, stockCount: 0),
          samplePlant.varieties[1].copyWith(inStock: false, stockCount: 0),
        ],
      );
      provider.setInitialDataForTesting(plants: [outPlant]);

      results = provider.getFilteredPlantResults();
      expect(results.isEmpty, isTrue);
    });

    test('Filter by Max Price and Distance', () {
      provider.setMaxPriceFilter(4.0);
      var results = provider.getFilteredPlantResults();
      expect(results.isEmpty, isTrue); // min price is 5.0

      provider.setMaxPriceFilter(10.0);
      results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));

      // Distance filter (sampleNursery is ~16 km away)
      provider.setMaxDistanceFilterKm(5.0); // 5 km max limit
      results = provider.getFilteredPlantResults();
      expect(results.isEmpty, isTrue);

      provider.clearFilters();
      results = provider.getFilteredPlantResults();
      expect(results.length, equals(1));
    });
  });

  group('Feature 2: Verified Nursery Status', () {
    test('NurseryStatus supports pending, approved, rejected, suspended', () {
      final pendingNursery = Nursery(
        id: 'n1',
        ownerUid: 'o1',
        nurseryName: 'Test 1',
        ownerName: 'O1',
        phone: '1',
        whatsapp: '1',
        address: 'A',
        city: 'C',
        district: 'D',
        latitude: 0,
        longitude: 0,
        nurseryImages: [],
        status: NurseryStatus.pending,
      );
      expect(pendingNursery.isPending, isTrue);
      expect(pendingNursery.isApproved, isFalse);
      expect(pendingNursery.isVerified, isFalse);

      final suspendedNursery = pendingNursery.copyWith(
        status: NurseryStatus.suspended,
      );
      expect(suspendedNursery.isSuspended, isTrue);
      expect(suspendedNursery.isApproved, isFalse);

      final approvedNursery = pendingNursery.copyWith(
        status: NurseryStatus.approved,
        isVerified: true,
      );
      expect(approvedNursery.isApproved, isTrue);
      expect(approvedNursery.isVerified, isTrue);
    });
  });

  group('Feature 3: Advanced Inventory Management', () {
    test('Variety stock states and updatedAt timestamp updates properly', () {
      final variety = PlantVariety(
        varietyName: 'केसर',
        varietyNameEn: 'Kesar',
        price: 150.0,
        inStock: true,
        stockCount: 5,
      );
      expect(variety.stockStatus, equals(StockStatus.lowStock));
      expect(variety.isLowStock, isTrue);

      final outVariety = variety.copyWith(inStock: false, stockCount: 0);
      expect(outVariety.stockStatus, equals(StockStatus.outOfStock));

      final fullVariety = variety.copyWith(stockCount: 100);
      expect(fullVariety.stockStatus, equals(StockStatus.inStock));

      final plant = Plant(
        id: 'plant_mango',
        nurseryId: 'nursery_01',
        nameMr: 'आंबा कलम',
        nameEn: 'Mango Graft',
        category: 'फळझाडे',
        imageUrl: '',
        description: 'गोड फळे',
        descriptionEn: 'Sweet fruits',
        varieties: [variety],
        updatedAt: DateTime.now(),
      );
      expect(plant.updatedAt, isNotNull);
    });
  });

  group('Feature 4: Bulk Enquiry for Farmers', () {
    test('FarmerEnquiry model serialization and calculations', () {
      final enquiry = FarmerEnquiry(
        id: 'enq_123',
        nurseryId: 'nursery_01',
        nurseryName: 'ग्रीन व्हॅली',
        nurseryPhone: '9822012345',
        plantId: 'plant_01',
        plantName: 'झेंडू रोपे',
        varietyName: 'कलकत्ता ऑरेंज',
        quantity: 500,
        pricePerPlant: 5.0,
        totalEstimatedAmount: 2500.0,
        customerName: 'रमेश जाधव',
        customerPhone: '9876543210',
        customerLocation: 'सांगली',
        timestamp: DateTime.now(),
      );

      final map = enquiry.toMap();
      expect(map['quantity'], equals(500));
      expect(map['totalEstimatedAmount'], equals(2500.0));

      final reconstituted = FarmerEnquiry.fromMap(map, 'enq_123');
      expect(reconstituted.plantName, equals('झेंडू रोपे'));
      expect(reconstituted.totalEstimatedAmount, equals(2500.0));
    });
  });

  group('Feature 5: Nursery Contact Analytics', () {
    test('NurseryAnalytics model and increment methods', () {
      final analytics = NurseryAnalytics(
        nurseryId: 'nursery_01',
        profileViews: 10,
        plantDetailViews: 25,
        whatsappClicks: 5,
        callClicks: 8,
        bulkEnquiries: 2,
      );

      final updated = analytics.copyWith(
        profileViews: analytics.profileViews + 1,
        whatsappClicks: analytics.whatsappClicks + 1,
      );

      expect(updated.profileViews, equals(11));
      expect(updated.whatsappClicks, equals(6));
      expect(updated.callClicks, equals(8));
      expect(updated.bulkEnquiries, equals(2));
    });
  });

  group('Feature 6: Favorites & Saved Nurseries', () {
    test(
      'User can toggle favorite plants and nurseries without duplicates',
      () {
        final provider = TreeBazzarProvider();
        expect(provider.isPlantFavorite('p1'), isFalse);

        provider.togglePlantFavorite('p1');
        expect(provider.isPlantFavorite('p1'), isTrue);
        expect(provider.favoritePlantIds.length, equals(1));

        // Remove
        provider.togglePlantFavorite('p1');
        expect(provider.isPlantFavorite('p1'), isFalse);
        expect(provider.favoritePlantIds.isEmpty, isTrue);

        // Nursery favorite
        provider.toggleNurseryFavorite('n1');
        expect(provider.isNurseryFavorite('n1'), isTrue);
        provider.toggleNurseryFavorite('n1');
        expect(provider.isNurseryFavorite('n1'), isFalse);
      },
    );
  });

  group('Feature 7 & 8: Location & Distance calculation', () {
    test('Haversine distance calculates correctly', () {
      final dist = LocationHelper.calculateDistance(
        16.8524,
        74.5815,
        16.8580,
        74.5900,
      );
      expect(dist, greaterThan(0.5));
      expect(dist, lessThan(3.0));
      expect(LocationHelper.formatDistance(1.2), equals('1.2 किमी दूर'));
    });
  });

  group('Feature 9: Customer Reports & Feedback', () {
    test('CustomerReport model validation and serialization', () {
      final report = CustomerReport(
        id: 'rep_001',
        targetType: 'plant',
        targetId: 'plant_01',
        targetTitle: 'झेंडू रोपे',
        nurseryId: 'nursery_01',
        nurseryName: 'ग्रीन व्हॅली',
        reason: ReportReason.outOfStockOrUnavailable,
        description: 'स्टॉक उपलब्ध नाही तरीही ॲपमध्ये दिसत आहे',
        reporterUid: 'user_123',
        reporterName: 'गणेश पाटील',
        reporterPhone: '9822112233',
        status: ReportStatus.pending,
        createdAt: DateTime.now(),
      );

      final map = report.toMap();
      expect(map['reason'], equals('outOfStockOrUnavailable'));
      expect(map['status'], equals('pending'));

      final fromMap = CustomerReport.fromMap(map, 'rep_001');
      expect(fromMap.reason, equals(ReportReason.outOfStockOrUnavailable));
      expect(fromMap.status, equals(ReportStatus.pending));
    });
  });

  group('Feature 10: Admin Management & Localization', () {
    test('Language switching updates translations properly', () {
      final provider = TreeBazzarProvider();
      expect(provider.currentLanguage, equals(AppLanguage.mr));
      expect(provider.s.selectRoleTitle, equals('तुम्ही कोण?'));
      expect(provider.categories.contains('फुलझाडे'), isTrue);

      // Toggle to English
      provider.toggleLanguage();
      expect(provider.currentLanguage, equals(AppLanguage.en));
      expect(provider.s.selectRoleTitle, equals('Who Are You?'));
      expect(provider.categories.contains('Flower Plants'), isTrue);
      expect(
        provider.s.getPlantName(
          nameMr: 'झेंडू रोपे',
          nameEn: 'Marigold Seedlings',
        ),
        equals('Marigold Seedlings'),
      );

      // Toggle back to Marathi
      provider.toggleLanguage();
      expect(provider.currentLanguage, equals(AppLanguage.mr));
      expect(
        provider.s.getPlantName(
          nameMr: 'झेंडू रोपे',
          nameEn: 'Marigold Seedlings',
        ),
        equals('झेंडू रोपे'),
      );
    });

    test('Single-entry plant name auto-resolves between Marathi and English on language switch', () {
      // 1. Plant entered with English name only (e.g. user typed "rose")
      final rosePlant = Plant(
        id: 'plant_rose',
        nurseryId: 'nur_1',
        nameMr: Plant.resolveMarathiName('rose'),
        nameEn: Plant.resolveEnglishName('rose'),
        category: 'फुलझाडे',
        imageUrl: '',
        description: 'सुंदर गुलाब',
        varieties: [],
      );

      // In Marathi mode:
      expect(rosePlant.getName(true), equals('गुलाब'));
      // In English mode:
      expect(rosePlant.getName(false), equals('Rose'));

      // 2. Plant entered with Marathi name only (e.g. user typed "केशर आंबा")
      final mangoPlant = Plant(
        id: 'plant_mango',
        nurseryId: 'nur_1',
        nameMr: Plant.resolveMarathiName('केशर आंबा'),
        nameEn: Plant.resolveEnglishName('केशर आंबा'),
        category: 'फळझाडे',
        imageUrl: '',
        description: 'उत्कृष्ट आंबा',
        varieties: [],
      );

      // In Marathi mode:
      expect(mangoPlant.getName(true), equals('केशर आंबा'));
      // In English mode:
      expect(mangoPlant.getName(false), equals('Kesar Mango'));

      // 3. Botanical / Scientific Name auto-resolution
      expect(Plant.resolveScientificName('rose'), equals('Rosa indica'));
      expect(Plant.resolveScientificName('गुलाब'), equals('Rosa indica'));
      expect(
        Plant.resolveScientificName('केशर आंबा'),
        equals("Mangifera indica 'Kesar'"),
      );
    });

    test('Super Admin user login and authorization', () {
      final provider = TreeBazzarProvider();
      final success = provider.loginNurseryOwner(
        phone: '9999999999',
        password: 'admin',
      );
      expect(success, isTrue);
      expect(provider.isSuperAdmin, isTrue);
      expect(provider.currentUser?.role, equals(UserRole.superAdmin));
    });

    test('Seller Material Catalog contains all nursery raw materials and categories', () {
      expect(SellerMaterialCatalog.categories.length, equals(7));
      final catIds = SellerMaterialCatalog.categories.map((c) => c.id).toList();
      // IDs per client's exact 7 categories
      expect(catIds, contains('nursery_plants'));
      expect(catIds, contains('tissue_culture'));
      expect(catIds, contains('cocopeat'));
      expect(catIds, contains('seeds_producer'));
      expect(catIds, contains('nursery_trays'));
      expect(catIds, contains('machinery_equipment'));
      expect(catIds, contains('soil_water_testing'));

      // Check subitems in nursery_trays
      final trayCat = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'nursery_trays',
      );
      expect(trayCat.subItems.any((s) => s.id == 'seedling_trays'), isTrue);
      expect(trayCat.subItems.any((s) => s.id == 'cavity_trays'), isTrue);

      // Check subitems in machinery_equipment
      final machCat = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'machinery_equipment',
      );
      expect(machCat.subItems.any((s) => s.id == 'sprayer_machine'), isTrue);
      expect(machCat.subItems.any((s) => s.id == 'soil_mixer'), isTrue);

      // Check subitems in cocopeat
      final soilCat = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'cocopeat',
      );
      expect(soilCat.subItems.any((s) => s.id == 'cocopeat_block'), isTrue);
    });

    test('Initial language selection marks persistence and prevents repeated auto popup', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = TreeBazzarProvider();
      expect(provider.hasSelectedInitialLanguage, isFalse);

      await provider.markInitialLanguageSelected();
      expect(provider.hasSelectedInitialLanguage, isTrue);

      provider.setLanguage(AppLanguage.en);
      expect(provider.hasSelectedInitialLanguage, isTrue);
      expect(provider.currentLanguage, equals(AppLanguage.en));
    });
  });
}
