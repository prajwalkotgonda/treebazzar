import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';
import 'package:treebazzar/screens/customer/nursery_detail_screen.dart';

void main() {
  group('CategoryProductsScreen - Nearby Nurseries First & Specific Search Bar Tests', () {
    testWidgets('1. Shows nearby nurseries first by default with top search bar', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final nurseryCategory = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'nursery_plants',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: nurseryCategory),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top search bar is prominently displayed
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('शोधा: रोपवाटिका, आंबा, गुलाब, परिसर...'), findsOneWidget);

      // View toggle shows Nearby Nurseries active by default
      expect(find.textContaining('जवळच्या रोपवाटिका'), findsWidgets);
      expect(find.textContaining('सर्व रोपे'), findsWidgets);

      // Verify that nearby nurseries are displayed in the list
      expect(find.textContaining('व्हेरीफाईड उत्पादक'), findsWidgets);
      expect(find.textContaining('माहिती व रोपे ➔'), findsWidgets);
    });

    testWidgets('2. Searching a plant name filters nurseries and displays match badge', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final nurseryCategory = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'nursery_plants',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: nurseryCategory),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter search term "आंबा"
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'आंबा');
      await tester.pumpAndSettle();

      // Check that matching badge is shown on nursery cards that stock mango
      expect(find.textContaining('उपलब्ध!'), findsWidgets);
    });

    testWidgets('3. Tapping a nursery card navigates to NurseryDetailScreen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      final nurseryCategory = SellerMaterialCatalog.categories.firstWhere(
        (c) => c.id == 'nursery_plants',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: nurseryCategory),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on the first "माहिती व रोपे ➔" button
      final infoButton = find.text('माहिती व रोपे ➔').first;
      await tester.ensureVisible(infoButton);
      await tester.tap(infoButton);
      await tester.pumpAndSettle();

      // Verify NurseryDetailScreen is opened
      expect(find.byType(NurseryDetailScreen), findsOneWidget);
    });
  });
}
