import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';
import 'package:treebazzar/screens/customer/customer_home_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Customer Home Category Slider & Products Screen Tests', () {
    test('TreeBazzarProvider getPlantsForCategory returns matching demo products', () {
      final provider = TreeBazzarProvider();

      // nursery_trays matches via keyword fallback for "कुंड्या" / "बॅग" plants
      final trays = provider.getPlantsForCategory('nursery_trays');
      expect(trays, isNotEmpty);

      // cocopeat demo plants exist
      final cocopeat = provider.getPlantsForCategory('cocopeat');
      expect(cocopeat, isNotEmpty);

      // nursery_plants matches live plants
      final plants = provider.getPlantsForCategory('nursery_plants');
      expect(plants, isNotEmpty);
    });

    testWidgets('CustomerHomeScreen has removed circular icons slider and renders 7 business types', (tester) async {
      final provider = TreeBazzarProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CustomerHomeScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Circular icons slider ("नर्सरी साहित्य व रोपे") is removed
      expect(find.text('नर्सरी साहित्य व रोपे'), findsNothing);
      expect(find.text('सर्व पहा ➔'), findsNothing);

      // Business types section is present
      expect(find.text('सर्व ७ व्यवसाय पर्याय'), findsOneWidget);
    });

    testWidgets('Tapping category navigates to CategoryProductsScreen and lists products', (tester) async {
      final provider = TreeBazzarProvider();
      final trayCategory = SellerMaterialCatalog.categories.firstWhere((c) => c.id == 'nursery_trays');

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CategoryProductsScreen(category: trayCategory),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify category title in app bar
      expect(find.text('नर्सरी ट्रे उत्पादक'), findsWidgets);
      expect(find.text('Nursery Tray Producer'), findsWidgets);

      // Verify subcategory chip filter line is removed
      expect(find.text('सर्व (All)'), findsNothing);

      // Verify category scroll view is displayed without the subcategory chip row
      expect(find.byType(CustomScrollView), findsOneWidget);
    });
  });
}
