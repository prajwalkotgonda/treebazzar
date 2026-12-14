import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebazzar/models/location_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/customer_auth_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Location Catalog Auto-Detect & Proper Dropdowns Tests', () {
    test('LocationCatalog.findLocationForCity accurately resolves district and taluka for cities', () {
      // Sangli cities/talukas
      final miraj = LocationCatalog.findLocationForCity('मिरज');
      expect(miraj, isNotNull);
      expect(miraj!.district, 'सांगली');
      expect(miraj.taluka, 'मिरज');

      final sangli = LocationCatalog.findLocationForCity('सांगली');
      expect(sangli, isNotNull);
      expect(sangli!.district, 'सांगली');

      final islampur = LocationCatalog.findLocationForCity('इस्लामपूर');
      expect(islampur, isNotNull);
      expect(islampur!.district, 'सांगली');
      expect(islampur.taluka, contains('इस्लामपूर'));

      // Kolhapur cities
      final kolhapur = LocationCatalog.findLocationForCity('कोल्हापूर');
      expect(kolhapur, isNotNull);
      expect(kolhapur!.district, 'कोल्हापूर');

      final ichalkaranji = LocationCatalog.findLocationForCity('इचलकरंजी');
      expect(ichalkaranji, isNotNull);
      expect(ichalkaranji!.district, 'कोल्हापूर');
      expect(ichalkaranji.taluka, 'हातकणंगले');

      // Satara cities
      final karad = LocationCatalog.findLocationForCity('कराड');
      expect(karad, isNotNull);
      expect(karad!.district, 'सातारा');
      expect(karad.taluka, 'कराड');

      // Pune cities
      final baramati = LocationCatalog.findLocationForCity('बारामती');
      expect(baramati, isNotNull);
      expect(baramati!.district, 'पुणे');
      expect(baramati.taluka, 'बारामती');

      // Solapur cities
      final pandharpur = LocationCatalog.findLocationForCity('पंढरपूर');
      expect(pandharpur, isNotNull);
      expect(pandharpur!.district, 'सोलापूर');
      expect(pandharpur.taluka, 'पंढरपूर');
    });

    test('LocationCatalog.findDistrictForTaluka finds parent district', () {
      expect(LocationCatalog.findDistrictForTaluka('मिरज'), 'सांगली');
      expect(LocationCatalog.findDistrictForTaluka('कराड'), 'सातारा');
      expect(LocationCatalog.findDistrictForTaluka('बारामती'), 'पुणे');
      expect(LocationCatalog.findDistrictForTaluka('पंढरपूर'), 'सोलापूर');
      expect(LocationCatalog.findDistrictForTaluka('हातकणंगले'), 'कोल्हापूर');
    });

    testWidgets('Customer registration starts with empty location defaults and auto-populates upon entering city', (tester) async {
      final provider = TreeBazzarProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CustomerAuthScreen(initialIsRegister: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find text fields in registration
      // Initially, fields should not contain "सांगली" or "मिरज" pre-filled
      final cityFields = find.byWidgetPredicate(
        (w) => w is TextFormField && w.controller?.text == 'सांगली',
      );
      expect(cityFields, findsNothing, reason: 'Registration must start empty without default Sangli');

      // Enter city "कराड" into city field
      final cityInput = find.widgetWithText(TextFormField, '');
      expect(cityInput, findsWidgets);

      // Find the specific city field by hint
      final cityFieldFinder = find.byWidgetPredicate(
        (w) => w is TextField && (w.decoration?.hintText?.contains('मिरज') ?? false),
      );
      expect(cityFieldFinder, findsOneWidget);

      await tester.enterText(cityFieldFinder, 'कराड');
      await tester.pumpAndSettle();

      // Check that district and taluka got auto-populated with Satara / Karad
      expect(find.text('सातारा'), findsWidgets);
      expect(find.text('कराड'), findsWidgets);
    });
  });
}
