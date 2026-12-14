import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';

void main() {
  testWidgets('Cocopeat CategoryProductsScreen hides 0 count badge and shows Info & Products CTA', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final provider = TreeBazzarProvider();
    provider.registerNurseryOwner(
      ownerName: 'S. V. Coirs',
      phone: '9822098761',
      password: '1234',
      nurseryName: 'S. V. Coirs Export',
      address: 'Begumpeth',
      city: 'Hyderabad',
      district: 'Hyderabad',
      bio: 'Cocopeat & coir',
      sellerCategoryIds: const ['cocopeat'],
      specialties: const ['कोकोपीट उत्पादक'],
    );

    final cocopeatCategory = SellerMaterialCatalog.findById('cocopeat')!;

    await tester.pumpWidget(
      ChangeNotifierProvider<TreeBazzarProvider>.value(
        value: provider,
        child: MaterialApp(
          home: CategoryProductsScreen(category: cocopeatCategory),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('माहिती व उत्पादने ➔'), findsWidgets);
    expect(find.text('माहिती व रोपे ➔'), findsNothing);
    expect(find.textContaining('रोपे उपलब्ध'), findsNothing);
    expect(find.textContaining('0 उत्पादने उपलब्ध'), findsNothing);
  });

  testWidgets('Cocopeat CategoryProductsScreen shows N उत्पादने उपलब्ध when seller has products', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final provider = TreeBazzarProvider();
    provider.registerNurseryOwner(
      ownerName: 'Datta Coir',
      phone: '9822098762',
      password: '1234',
      nurseryName: 'Shri Datta Coir Industries',
      address: 'Sawantwadi',
      city: 'Sawantwadi',
      district: 'Sindhudurg',
      bio: 'Cocopeat producer',
      sellerCategoryIds: const ['cocopeat'],
      specialties: const ['कोकोपीट उत्पादक'],
    );
    final nurseryId = provider.loggedInOwnerNursery!.id;

    provider.addPlant(
      Plant(
        id: 'coco_1',
        nurseryId: nurseryId,
        nameMr: '५ किलो कोकोपीट ब्लॉक',
        nameEn: '5 kg Cocopeat Block',
        category: 'कोकोपीट उत्पादक',
        categoryId: 'cocopeat',
        description: 'Low EC',
        imageUrl: '',
        varieties: [PlantVariety(varietyName: '५ किलो बॅग', price: 180, stockCount: 40)],
      ),
    );

    final cocopeatCategory = SellerMaterialCatalog.findById('cocopeat')!;

    await tester.pumpWidget(
      ChangeNotifierProvider<TreeBazzarProvider>.value(
        value: provider,
        child: MaterialApp(
          home: CategoryProductsScreen(category: cocopeatCategory),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 उत्पादने उपलब्ध'), findsWidgets);
    expect(find.textContaining('रोपे उपलब्ध'), findsNothing);
    expect(find.text('माहिती व उत्पादने ➔'), findsWidgets);
    expect(find.text('माहिती व रोपे ➔'), findsNothing);
  });
}
