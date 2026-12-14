import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/category_products_screen.dart';

void main() {
  testWidgets('CategoryProductsScreen shows व्हेरीफाईड उत्पादक badge on nursery card', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final provider = TreeBazzarProvider();
    provider.registerNurseryOwner(
      ownerName: 'रमेश पाटील',
      phone: '9822098765',
      password: '1234',
      nurseryName: 'साई हायटेक नर्सरी',
      address: 'तासगाव रोड',
      city: 'सांगली',
      district: 'सांगली',
      bio: 'रोपे',
      sellerCategoryIds: const ['nursery_plants'],
    );

    final nurseryCategory = SellerMaterialCatalog.findById('nursery_plants')!;

    await tester.pumpWidget(
      ChangeNotifierProvider<TreeBazzarProvider>.value(
        value: provider,
        child: MaterialApp(
          home: CategoryProductsScreen(category: nurseryCategory),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('व्हेरीफाईड उत्पादक'), findsWidgets);
    expect(find.text('व्हेरीफाईड रोपवाटिका'), findsNothing);

    provider.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();

    expect(find.text('Verified Producer'), findsWidgets);
    expect(find.text('Verified Nursery'), findsNothing);
  });
}
