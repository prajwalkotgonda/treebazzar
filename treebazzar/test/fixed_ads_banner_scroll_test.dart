import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';

void main() {
  testWidgets('CategoryProductsScreen keeps Ads Banner fixed while only data below scrolls', (tester) async {
    tester.view.physicalSize = const Size(400, 750);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final provider = TreeBazzarProvider();
    for (int i = 1; i <= 6; i++) {
      provider.registerNurseryOwner(
        ownerName: 'मालक $i',
        phone: '982200000$i',
        password: '1234',
        nurseryName: 'ॲग्रो विक्रेता $i',
        address: 'सांगली रोड',
        city: 'सांगली',
        district: 'सांगली',
        bio: 'बियाणे व खते',
        sellerCategoryIds: const ['seeds_producer'],
      );
      provider.addPlant(
        Plant(
          id: 'p_seed_$i',
          nurseryId: provider.loggedInOwnerNursery!.id,
          nameEn: 'Seed Item $i',
          nameMr: 'बियाणे पॅकेट $i',
          category: 'बियाणे, खते आणि औषधे',
          categoryId: 'seeds_producer',
          description: 'उत्तम बियाणे',
          imageUrl: '',
          varieties: [PlantVariety(varietyName: 'किलो', price: 120)],
        ),
      );
    }

    final seedsCategory = SellerMaterialCatalog.findById('seeds_producer')!;

    await tester.pumpWidget(
      ChangeNotifierProvider<TreeBazzarProvider>.value(
        value: provider,
        child: MaterialApp(
          home: CategoryProductsScreen(category: seedsCategory),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final adFinder = find.byType(PageView);
    expect(adFinder, findsOneWidget);
    final initialAdTopLeft = tester.getTopLeft(adFinder);

    final firstCardFinder = find.text('ॲग्रो विक्रेता 6');
    expect(firstCardFinder, findsOneWidget);
    final initialFirstCardY = tester.getTopLeft(firstCardFinder).dy;

    // Scroll down in the list below
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    // Ads banner must stay fixed at the exact same Y position
    expect(tester.getTopLeft(adFinder), equals(initialAdTopLeft));

    // List item below must have scrolled up (or off screen)
    if (firstCardFinder.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(firstCardFinder).dy, lessThan(initialFirstCardY));
    }

    // Switch to "सर्व उत्पादने" tab and verify ads still stay fixed when scrolling products
    await tester.tap(find.text('सर्व उत्पादने'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(adFinder), equals(initialAdTopLeft));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(adFinder), equals(initialAdTopLeft));
  });
}
