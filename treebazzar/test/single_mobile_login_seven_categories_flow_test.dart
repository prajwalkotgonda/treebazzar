import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/nursery_auth_screen.dart';
import 'package:treebazzar/screens/auth/seller_category_selection_screen.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_dashboard_screen.dart';
import 'package:treebazzar/screens/subscription/nursery_subscription_paywall_screen.dart';

Widget createTestableWidget(Widget child, {TreeBazzarProvider? customProvider}) {
  return ChangeNotifierProvider<TreeBazzarProvider>.value(
    value: customProvider ?? TreeBazzarProvider(),
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  group('Single Mobile Login → Seven Categories → Separate Dashboard → Subscription & Back Flow', () {
    testWidgets(
      'Flow: Single Mobile Login → Seven Categories → Select Category → Separate Dashboard → Manage Products, Orders & Subscription → Back → Return to Seven Categories',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = TreeBazzarProvider();
        // Register an owner with multiple categories
        provider.registerNurseryOwner(
          ownerName: "सचिन सावंत",
          phone: "9822012345",
          password: "1234",
          nurseryName: "साई मल्टी-ॲग्रो",
          address: "आरग",
          city: "मिरज",
          district: "सांगली",
          bio: "सर्व रोपे व कोकोपीट",
          whatsapp: "9822012345",
          specialties: const ["रोपवाटिका, नर्सरी व रोपे उत्पादक", "कोकोपीट उत्पादक"],
        );

        // Add 1 Plant product and 1 Cocopeat product to verify separate dashboard product management
        provider.addPlant(
          Plant(
            id: 'plant_mango',
            nurseryId: provider.loggedInOwnerNursery!.id,
            nameMr: 'केशर आंबा',
            nameEn: 'Kesar Mango',
            category: 'रोपवाटिका, नर्सरी व रोपे उत्पादक',
            description: 'उत्कृष्ट केशर कलम',
            imageUrl: '',
            varieties: [
              PlantVariety(varietyName: 'कलम', price: 150, inStock: true, stockCount: 50),
            ],
            isActive: true,
          ),
        );

        provider.addPlant(
          Plant(
            id: 'plant_cocopeat',
            nurseryId: provider.loggedInOwnerNursery!.id,
            nameMr: '५ किलो कोकोपीट ब्लॉक',
            nameEn: '5kg Cocopeat Block',
            category: 'कोकोपीट उत्पादक',
            description: 'Low EC कोकोपीट',
            imageUrl: '',
            varieties: [
              PlantVariety(varietyName: 'ब्लॉक', price: 200, inStock: true, stockCount: 30),
            ],
            isActive: true,
          ),
        );

        // Set screen size tall enough to view full dashboard content
        tester.view.physicalSize = const Size(800, 3200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // 1. Single Mobile Login Screen
        await tester.pumpWidget(
          createTestableWidget(
            const NurseryAuthScreen(initialIsRegister: false),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Print debug info
        debugPrint("Current tree has ${find.byType(TextFormField).evaluate().length} TextFormFields");
        for (final elem in find.byType(Text).evaluate()) {
          final t = elem.widget as Text;
          if (t.data != null && t.data!.contains("लॉगिन")) {
            debugPrint("Found text: ${t.data}");
          }
        }

        // Enter mobile number and password
        final phoneField = find.byType(TextFormField).at(0);
        final passField = find.byType(TextFormField).at(1);
        await tester.enterText(phoneField, "9822012345");
        await tester.enterText(passField, "1234");
        await tester.pumpAndSettle();

        // Tap Login Button
        final loginBtn = find.text("डॅशबोर्डमध्ये लॉगिन करा");
        debugPrint("loginBtn count: ${loginBtn.evaluate().length}");
        expect(loginBtn, findsOneWidget);
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();

        debugPrint("After login tap, is SellerCategorySelectionScreen visible? ${find.byType(SellerCategorySelectionScreen).evaluate().length}");

        // 2. Verified: Lands on Seven Category Selection Screen
        expect(find.byType(SellerCategorySelectionScreen), findsOneWidget);
        expect(find.textContaining('रोपवाटिका, नर्सरी व रोपे उत्पादक'), findsWidgets);
        expect(find.textContaining('कोकोपीट उत्पादक'), findsWidgets);
        expect(find.textContaining('बियाणे, खते आणि औषधे'), findsWidgets);

        // 3. Select Category: Tap "कोकोपीट उत्पादक"
        final cocopeatCard = find.text('कोकोपीट उत्पादक');
        debugPrint("cocopeatCard count: ${cocopeatCard.evaluate().length}");
        expect(cocopeatCard, findsOneWidget);
        await tester.tap(cocopeatCard);
        await tester.pumpAndSettle();

        debugPrint("After category tap, is NurseryDashboardScreen visible? ${find.byType(NurseryDashboardScreen).evaluate().length}");

        // 4. Verified: Opens Separate Dashboard for "कोकोपीट उत्पादक"
        expect(find.byType(NurseryDashboardScreen), findsOneWidget);
        expect(find.textContaining('कोकोपीट उत्पादक'), findsWidgets);

        // Manage Subscription: Verified Subscription Banner is present at top
        expect(find.textContaining('व्यवसाय सदस्यता प्लॅन'), findsWidgets);
        expect(find.textContaining('प्लॅन व्यवस्थापन'), findsOneWidget);

        // Manage Orders tab is present
        expect(find.textContaining('शेतकरी ऑर्डर्स'), findsOneWidget);

        // Manage Products: Verified that cocopeat product is displayed in inventory
        expect(find.textContaining('कोकोपीट'), findsWidgets);
        expect(find.textContaining('ब्लॉक'), findsWidgets);
        // And plant product is filtered out for this separate category dashboard
        expect(find.textContaining('केशर आंबा'), findsNothing);

        // Tap Subscription Management button
        await tester.tap(find.textContaining('प्लॅन व्यवस्थापन'));
        await tester.pumpAndSettle();

        // Verified: Opens NurserySubscriptionPaywallScreen
        expect(find.byType(NurserySubscriptionPaywallScreen), findsOneWidget);
        expect(find.textContaining('६ महिने प्रीमियम सदस्यता'), findsWidgets);

        // Close Subscription screen back to Dashboard
        final subBackBtn = find.byIcon(Icons.arrow_back_ios_new);
        expect(subBackBtn, findsOneWidget);
        await tester.tap(subBackBtn);
        await tester.pumpAndSettle();

        // 5. Back: Return to Seven Category Selection Screen
        final dashboardBackBtn = find.byIcon(Icons.arrow_back_ios_new);
        expect(dashboardBackBtn, findsOneWidget);
        await tester.tap(dashboardBackBtn);
        await tester.pumpAndSettle();

        // Verified: Returned to Seven Category Selection Screen
        expect(find.byType(SellerCategorySelectionScreen), findsOneWidget);
        expect(find.textContaining('रोपवाटिका, नर्सरी व रोपे उत्पादक'), findsWidgets);

        // Now select the other category: "रोपवाटिका, नर्सरी व रोपे उत्पादक"
        final nurseryPlantsCard = find.textContaining('रोपवाटिका, नर्सरी व रोपे उत्पादक');
        await tester.tap(nurseryPlantsCard.first);
        await tester.pumpAndSettle();

        // Verified: Opens separate dashboard for Nursery Plants
        expect(find.byType(NurseryDashboardScreen), findsOneWidget);
        expect(find.textContaining('केशर आंबा'), findsOneWidget);
        expect(find.text('ब्लॉक'), findsNothing);
        expect(find.textContaining('५ किलो कोकोपीट ब्लॉक'), findsNothing);
      },
    );
  });
}
