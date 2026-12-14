import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';

void main() {
  group('Category Specific Nurseries & Empty State Filtering Tests', () {
    test('1. SellerMaterialCatalog.nurseryMatchesCategory correctly classifies nurseries', () {
      final plantNursery = Nursery(
        id: 'nursery_01',
        ownerUid: 'owner_01',
        nurseryName: 'ग्रीन व्हॅली हायटेक नर्सरी',
        nurseryNameEn: 'Green Valley Hi-Tech Nursery',
        ownerName: 'भूषण पाटील',
        phone: '9822012345',
        whatsapp: '9822012345',
        address: 'सांगली',
        city: 'सांगली',
        district: 'सांगली',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: ['https://example.com/img1.jpg'],
        status: NurseryStatus.approved,
        specialties: const ['कलमी आंबा', 'झेंडू रोपे', 'डाळिंब कलमे', 'गुलाब'],
      );

      final cocopeatProducer = Nursery(
        id: 'cocopeat_01',
        ownerUid: 'owner_coco',
        nurseryName: 'महाराष्ट्र कोकोपीट इंडस्ट्रीज',
        nurseryNameEn: 'Maharashtra Cocopeat Industries',
        ownerName: 'अमित कदम',
        phone: '9822000000',
        whatsapp: '9822000000',
        address: 'इचलकरंजी',
        city: 'इचलकरंजी',
        district: 'कोल्हापूर',
        latitude: 16.70,
        longitude: 74.45,
        nurseryImages: ['https://example.com/coco.jpg'],
        status: NurseryStatus.approved,
        specialties: const ['कोकोपीट उत्पादक', 'कोकोपीट ब्लॉक्स व पावडर', 'पॉटिंग मिक्स'],
      );

      final soilTestingLab = Nursery(
        id: 'lab_01',
        ownerUid: 'owner_lab',
        nurseryName: 'कृषी विज्ञान माती व पाणी परीक्षण प्रयोगशाळा',
        nurseryNameEn: 'Krishi Vigyan Soil & Water Testing Lab',
        ownerName: 'डॉ. सावंत',
        phone: '9822111111',
        whatsapp: '9822111111',
        address: 'सांगली',
        city: 'सांगली',
        district: 'सांगली',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: ['https://example.com/lab.jpg'],
        status: NurseryStatus.approved,
        specialties: const ['माती व पाणी परीक्षण लॅब', 'माती परीक्षण लॅब (Soil Testing)'],
      );

      final catRopvatika = SellerMaterialCatalog.findById('nursery_plants')!;
      final catCocopeat = SellerMaterialCatalog.findById('cocopeat')!;
      final catSoilTesting = SellerMaterialCatalog.findById('soil_water_testing')!;
      final catTissueCulture = SellerMaterialCatalog.findById('tissue_culture')!;

      // ── Ropvatika category checks ──
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: plantNursery, category: catRopvatika),
        isTrue,
        reason: 'Plant nursery must match ropvatika category',
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: plantNursery, category: catCocopeat),
        isFalse,
        reason: 'Plant nursery must NOT match cocopeat category',
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: plantNursery, category: catSoilTesting),
        isFalse,
        reason: 'Plant nursery must NOT match soil testing category',
      );

      // ── Cocopeat category checks ──
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: cocopeatProducer, category: catCocopeat),
        isTrue,
        reason: 'Cocopeat producer must match cocopeat category',
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: cocopeatProducer, category: catRopvatika),
        isFalse,
        reason: 'Cocopeat producer must NOT match ropvatika category',
      );

      // ── Soil testing category checks ──
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: soilTestingLab, category: catSoilTesting),
        isTrue,
        reason: 'Soil testing lab must match soil testing category',
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: soilTestingLab, category: catRopvatika),
        isFalse,
        reason: 'Soil testing lab must NOT match ropvatika category',
      );

      // ── Empty category check: Neither matches tissue culture ──
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: plantNursery, category: catTissueCulture),
        isFalse,
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: cocopeatProducer, category: catTissueCulture),
        isFalse,
      );
    });

    testWidgets('2. CategoryProductsScreen: When ropvatika selected, shows ropvatika nurseries', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final catRopvatika = SellerMaterialCatalog.findById('nursery_plants')!;

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: catRopvatika),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should show nurseries for ropvatika
      expect(find.textContaining('ग्रीन व्हॅली हायटेक नर्सरी'), findsWidgets);
      expect(find.textContaining('जवळच्या रोपवाटिका'), findsWidgets);
    });

    testWidgets('3. CategoryProductsScreen: When category has no nurseries, shows empty state & NO nursery', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final catSoilTesting = SellerMaterialCatalog.findById('soil_water_testing')!;

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: catSoilTesting),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Green Valley (plant nursery) must NOT show under Soil Testing!
      expect(find.textContaining('ग्रीन व्हॅली हायटेक नर्सरी'), findsNothing);

      // Tab count should be 0
      expect(find.textContaining('(0)'), findsWidgets);

      // Proper empty state must be shown
      expect(find.textContaining('माती व पाणी परीक्षण लॅब उपलब्ध नाहीत'), findsOneWidget);
    });

    testWidgets('4. CategoryProductsScreen: Cocopeat category without registered nursery shows empty state', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final catCocopeat = SellerMaterialCatalog.findById('cocopeat')!;

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: catCocopeat),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Green Valley (plant nursery) must NOT show under Cocopeat!
      expect(find.textContaining('ग्रीन व्हॅली हायटेक नर्सरी'), findsNothing);

      // Empty state for cocopeat
      expect(find.textContaining('कोकोपीट उत्पादक उपलब्ध नाहीत'), findsOneWidget);
    });

    testWidgets('5. Nursery Card action buttons are in one single line with WhatsApp icon image', (tester) async {
      tester.view.physicalSize = const Size(390, 844); // Typical smartphone size (iPhone 14)
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final catRopvatika = SellerMaterialCatalog.findById('nursery_plants')!;

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: catRopvatika),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Call, WhatsApp, and Info buttons exist
      expect(find.text('कॉल'), findsWidgets);
      expect(find.text('WhatsApp'), findsWidgets);
      expect(find.textContaining('माहिती व रोपे'), findsWidgets);

      // Verify WhatsApp image asset is present
      final imageFinder = find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName.contains('whatsapp'),
      );
      expect(imageFinder, findsWidgets);

      // Verify no overflow occurred
      expect(tester.takeException(), isNull);
    });
  });
}
