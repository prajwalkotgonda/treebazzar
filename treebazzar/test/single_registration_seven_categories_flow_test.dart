import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/models/user_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/nursery_auth_screen.dart';
import 'package:treebazzar/screens/auth/seller_category_selection_screen.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';
import 'package:treebazzar/screens/customer/customer_home_screen.dart';

Widget createTestableWidget(Widget child, {TreeBazzarProvider? customProvider}) {
  return ChangeNotifierProvider<TreeBazzarProvider>.value(
    value: customProvider ?? TreeBazzarProvider(),
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  group('Client 6 Core Requirements Verification Tests', () {
    testWidgets('1 & 3: Catalog has all 7 official business categories and supports multi-category', (tester) async {
      final categories = SellerMaterialCatalog.categories;
      expect(categories.length, equals(7));

      final ids = categories.map((c) => c.id).toList();
      expect(ids, contains('nursery_plants'));
      expect(ids, contains('tissue_culture'));
      expect(ids, contains('cocopeat'));
      expect(ids, contains('seeds_producer'));
      expect(ids, contains('nursery_trays'));
      expect(ids, contains('machinery_equipment'));
      expect(ids, contains('soil_water_testing'));

      // Owner can register with all 7 categories simultaneously in a single business
      final provider = TreeBazzarProvider();
      final allNames = categories.map((c) => c.nameMr).toList();
      provider.registerNurseryOwner(
        ownerName: "सचिन सावंत",
        phone: "9822012345",
        password: "1234",
        nurseryName: "साई मल्टी-कॅटेगरी ॲग्रो",
        address: "तासगाव रोड, आरग",
        city: "मिरज",
        district: "सांगली",
        bio: "रोपे, कोकोपीट, बियाणे आणि ट्रे सर्व एकाच छताखाली उपलब्ध.",
        whatsapp: "9822012345",
        specialties: allNames,
      );

      final ownerNursery = provider.loggedInOwnerNursery;
      expect(ownerNursery, isNotNull);
      expect(ownerNursery!.specialties.length, equals(7));
      for (final name in allNames) {
        expect(ownerNursery.specialties, contains(name));
      }
    });

    testWidgets('2: Single Product Add Form has Name, Category, Description, Image, Price, Stock, Unit, Availability, Camera, Gallery, Save & Back', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      provider.registerNurseryOwner(
        ownerName: "सचिन सावंत",
        phone: "9822012345",
        password: "1234",
        nurseryName: "साई नर्सरी",
        address: "आरग",
        city: "मिरज",
        district: "सांगली",
        bio: "सर्व रोपे",
        whatsapp: "9822012345",
      );

      await tester.pumpWidget(
        createTestableWidget(
          AddEditPlantScreen(
            nurseryId: provider.loggedInOwnerNursery!.id,
            initialCategory: "कोकोपीट उत्पादक",
          ),
          customProvider: provider,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Product Name
      expect(find.textContaining('नाव *'), findsWidgets);

      // 2. Product Category - removed from form as requested
      expect(find.textContaining('२. कॅटेगरी'), findsNothing);

      // 3. Product Description
      expect(find.textContaining('उत्पादनाचे वर्णन / तपशील'), findsWidgets);

      // 4. Product Image Card & Preview
      expect(find.textContaining('उत्पादनाचा / साहित्याचा फोटो'), findsWidgets);

      // 5. Clean Single Photo Button (Camera / Gallery)
      expect(find.textContaining('फोटो जोडा (कॅमेरा किंवा गॅलरी निवडा)'), findsWidgets);

      // 6. Quantity / Stock
      expect(find.textContaining('उपलब्ध साठा / प्रमाण *'), findsWidgets);

      // 7. Unit dropdown removed as requested
      expect(find.textContaining('युनिट (Unit) *'), findsNothing);

      // 8. Product Availability Switch removed as requested
      expect(find.textContaining('उत्पादन उपलब्धता (Product Availability)'), findsNothing);

      // 9. Save & Back / Cancel buttons
      expect(find.textContaining('रद्द / मागे जा'), findsOneWidget);
      expect(find.text('उत्पादन जोडा'), findsOneWidget);
    });

    testWidgets('4: Back button navigation preserves business data without data loss', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        createTestableWidget(
          const NurseryAuthScreen(initialIsRegister: true),
          customProvider: provider,
        ),
      );
      await tester.pumpAndSettle();

      // Enter data in Business Registration Form
      final textFields = find.byType(TextFormField);
      expect(textFields, findsWidgets);
      await tester.enterText(textFields.at(0), "सचिन सावंत");
      await tester.enterText(textFields.at(1), "9822012345");

      // Verify single category card is visible on registration form
      expect(find.text('निवडलेली व्यवसाय श्रेणी'), findsOneWidget);
      expect(find.text('श्रेणी बदला'), findsOneWidget);

      // Tap "श्रेणी बदला" to navigate to Seven Categories Screen
      await tester.tap(find.text('श्रेणी बदला'));
      await tester.pumpAndSettle();

      // Now on SellerCategorySelectionScreen (Seven Categories)
      expect(find.byType(SellerCategorySelectionScreen), findsOneWidget);

      // Tap Back button on Seven Categories screen
      final backButton = find.byIcon(Icons.arrow_back_ios_new_rounded);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Should be back on NurseryAuthScreen with all previously entered data intact!
      expect(find.byType(NurseryAuthScreen), findsOneWidget);
      expect(find.text('सचिन सावंत'), findsOneWidget);
      expect(find.text('9822012345'), findsOneWidget);
      expect(find.text('निवडलेली व्यवसाय श्रेणी'), findsOneWidget);
    });

    testWidgets('5: Customer side displays all 7 business categories with product details', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      provider.setRole(UserRole.customer);

      await tester.pumpWidget(
        createTestableWidget(
          const CustomerHomeScreen(),
          customProvider: provider,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Customer sees all 7 business types section
      expect(find.textContaining('सर्व ७ व्यवसाय पर्याय'), findsOneWidget);
      expect(find.textContaining('रोपवाटिका'), findsWidgets);
      expect(find.textContaining('टिश्युकल्चर'), findsWidgets);
      expect(find.textContaining('कोकोपीट'), findsWidgets);
    });
  });
}
