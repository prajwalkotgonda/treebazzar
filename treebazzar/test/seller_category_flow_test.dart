import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/nursery_auth_screen.dart';
import 'package:treebazzar/screens/auth/seller_category_selection_screen.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_dashboard_screen.dart';
import 'package:treebazzar/screens/role_selection_screen.dart';

Widget createTestableWidget(
  Widget child, {
  TreeBazzarProvider? customProvider,
}) {
  return ChangeNotifierProvider<TreeBazzarProvider>(
    create: (_) => customProvider ?? TreeBazzarProvider(),
    child: MaterialApp(home: child),
  );
}

void main() {
  group('Seller Material Categories & Flow Tests', () {
    test('1. SellerMaterialCatalog static validation', () {
      expect(SellerMaterialCatalog.categories.length, equals(7));

      for (final cat in SellerMaterialCatalog.categories) {
        expect(cat.id.isNotEmpty, isTrue);
        expect(cat.nameMr.isNotEmpty, isTrue);
        expect(cat.nameEn.isNotEmpty, isTrue);
        expect(cat.descriptionMr.isNotEmpty, isTrue);
        expect(
          cat.subItems.isNotEmpty,
          isTrue,
          reason: "Category ${cat.id} has no subItems",
        );

        for (final sub in cat.subItems) {
          expect(sub.id.isNotEmpty, isTrue);
          expect(sub.nameMr.isNotEmpty, isTrue);
          expect(sub.nameEn.isNotEmpty, isTrue);
        }
      }
    });

    testWidgets(
      '2. RoleSelectionScreen navigating to SellerCategorySelectionScreen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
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
            const RoleSelectionScreen(),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Find the Seller / Producer Card (उत्पादक)
        final sellerCard = find.text('उत्पादक');
        expect(sellerCard, findsOneWidget);

        await tester.tap(sellerCard);
        await tester.pumpAndSettle();

        // Should have navigated to SellerCategorySelectionScreen
        expect(find.byType(SellerCategorySelectionScreen), findsOneWidget);
        expect(find.text('विक्रेता श्रेणी निवडा'), findsOneWidget);
        expect(find.text('तुमचा व्यवसाय प्रकार निवडा'), findsOneWidget);
      },
    );

    testWidgets(
      '3. SellerCategorySelectionScreen shows all categories and allows selection',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = TreeBazzarProvider();
        await tester.pumpWidget(
          createTestableWidget(
            const SellerCategorySelectionScreen(),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Categories that are initially visible in list
        expect(find.textContaining('रोपवाटिका, नर्सरी व रोपे उत्पादक'), findsOneWidget);
        expect(find.textContaining('टिश्युकल्चर लॅब'), findsOneWidget);
        expect(find.textContaining('कोकोपीट उत्पादक'), findsOneWidget);

        // Select category 1: रोपवाटिका
        final potsCard = find.textContaining('रोपवाटिका, नर्सरी व रोपे उत्पादक');
        await tester.tap(potsCard);
        await tester.pumpAndSettle();

        // Bottom bar should update to indicate 1 category selected
        expect(find.textContaining('1 श्रेणी निवडल्या'), findsOneWidget);

        // Select another category: टिश्युकल्चर लॅब
        final tarpCard = find.textContaining('टिश्युकल्चर लॅब');
        await tester.tap(tarpCard);
        await tester.pumpAndSettle();

        expect(find.textContaining('2 श्रेणी निवडल्या'), findsOneWidget);

        // Verify bottom continue button is present
        final continueButton = find.text('पुढे जा ➔');
        expect(continueButton, findsOneWidget);

        // Tap Continue to navigate to NurseryAuthScreen
        await tester.tap(continueButton);
        await tester.pumpAndSettle();

        // Should be on NurseryAuthScreen
        expect(find.byType(NurseryAuthScreen), findsOneWidget);
        // The selected category banner should be visible
        expect(find.text('निवडलेली व्यवसाय श्रेणी'), findsOneWidget);
        expect(find.text('रोपवाटिका, नर्सरी व रोपे उत्पादक'), findsOneWidget);
      },
    );

    testWidgets('4. Direct Login shortcut on SellerCategorySelectionScreen', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        createTestableWidget(
          const SellerCategorySelectionScreen(),
          customProvider: provider,
        ),
      );
      await tester.pumpAndSettle();

      final directLoginBtn = find.text('थेट लॉगिन');
      expect(directLoginBtn, findsOneWidget);

      await tester.tap(directLoginBtn);
      await tester.pumpAndSettle();

      // Navigates directly to NurseryAuthScreen in login mode
      expect(find.byType(NurseryAuthScreen), findsOneWidget);
      expect(find.textContaining('रोपवाटिका प्रवेश'), findsOneWidget);
    });

    test('5. TreeBazzarProvider registration with category specialties', () {
      final provider = TreeBazzarProvider();
      final initialCount = provider.nurseries.length;

      provider.registerNurseryOwner(
        ownerName: 'सचिन पाटील',
        phone: '9876543210',
        password: 'pass',
        nurseryName: 'पाटील ॲग्रो नर्सरी सप्लायर्स',
        address: 'शिवाजी चौक, सांगली',
        city: 'सांगली',
        district: 'सांगली',
        bio: 'सर्व प्रकारचे नर्सरी साहित्य उपलब्ध',
        specialties: [
          'कुंड्या आणि ग्रो बॅग्ज',
          'ताडपत्री आणि शेडनेट',
          'कोकोपीट ब्लॉक्स व पावडर',
        ],
      );

      expect(provider.nurseries.length, equals(initialCount + 1));
      final registered = provider.nurseries.firstWhere(
        (n) => n.phone == '9876543210',
      );
      expect(registered.specialties, contains('कुंड्या आणि ग्रो बॅग्ज'));
      expect(registered.specialties, contains('ताडपत्री आणि शेडनेट'));
      expect(registered.specialties, contains('कोकोपीट ब्लॉक्स व पावडर'));
    });

    testWidgets(
      '6. NurseryAuthScreen dynamically adapts labels when pots category is selected',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = TreeBazzarProvider();
        await tester.pumpWidget(
          createTestableWidget(
            const NurseryAuthScreen(
              initialIsRegister: true,
              selectedCategories: ['नर्सरी ट्रे, कुंड्या व बॅग्ज'],
              selectedCategoryIds: ['pots_trays_bags'],
            ),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Check adapted section header and business name
        expect(find.text('२. कुंड्या व साहित्य व्यवसाय तपशील'), findsOneWidget);
        expect(
          find.text('दुकान / व्यवसायाचे नाव (उदा. पॉट्स व ग्रो बॅग्स मार्ट) *'),
          findsOneWidget,
        );
        expect(find.text('व्यवसाय व उत्पादनांचा परिचय *'), findsOneWidget);
        expect(
          find.text('दुकान / गोडाऊन / व्यवसायाचा संपूर्ण पत्ता *'),
          findsOneWidget,
        );
        expect(find.text('विक्रेता नोंदणी'), findsOneWidget);
        expect(find.text('व्यवसाय नोंदणी पूर्ण करा'), findsOneWidget);
      },
    );

    testWidgets(
      '7. NurseryDashboardScreen adapts labels for material seller',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = TreeBazzarProvider();
        provider.registerNurseryOwner(
          nurseryName: 'महावीर कुंड्या मार्ट',
          ownerName: 'सचिन पाटील',
          phone: '9988776655',
          password: 'password123',
          address: 'मार्केट यार्ड, पुणे',
          city: 'Pune',
          district: 'Pune',
          bio: 'सर्व प्रकारच्या नर्सरी कुंड्या व ग्रो बॅग्स होलसेल दरात',
          specialties: const ['नर्सरी ट्रे, कुंड्या व बॅग्ज'],
        );
        provider.demoToggleApproval();

        await tester.pumpWidget(
          createTestableWidget(
            const NurseryDashboardScreen(),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Check adapted dashboard labels
        expect(find.textContaining('माझे प्रॉडक्ट्स'), findsOneWidget);
        expect(find.text('पहिले प्रॉडक्ट जोडा'), findsOneWidget);
        expect(find.text('नवीन प्रॉडक्ट जोडा'), findsOneWidget);
        expect(
          find.text('तुमच्याकडे अजून उत्पादने जोडलेली नाहीत'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '8. AddEditPlantScreen adapts to seller specialty (Pots/Kundya)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final provider = TreeBazzarProvider();
        provider.registerNurseryOwner(
          nurseryName: 'गणेश पॉट्स अँड बॅग्ज',
          ownerName: 'अक्षय',
          phone: '9822001122',
          password: 'password123',
          address: 'पुणे',
          city: 'Pune',
          district: 'Pune',
          bio: 'कुंड्या व ग्रो बॅग्ज विक्रेते',
          specialties: const ['नर्सरी ट्रे, कुंड्या व बॅग्ज'],
        );
        provider.demoToggleApproval();

        await tester.pumpWidget(
          createTestableWidget(
            AddEditPlantScreen(nurseryId: provider.loggedInOwnerNursery!.id),
            customProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        // Check adapted AppBar title specifically for Pots seller
        expect(find.text('नवीन कुंडी / ग्रो बॅग जोडा'), findsOneWidget);

        // Check adapted product name label and hint
        expect(find.text('कुंडी / ग्रो बॅगचे नाव *'), findsOneWidget);

        // Check photo card title for material
        expect(find.text('उत्पादनाचा / साहित्याचा फोटो'), findsOneWidget);

        // Check sizes and prices section header
        expect(
          find.text('आकार / प्रकार व किमती (Sizes & Prices)'),
          findsOneWidget,
        );

        // Check that plant-only Care/Age/Height details card is NOT displayed for material
        expect(find.text('वय, उंची, कुंडी आकार व कुंडी प्रकार (ऐच्छिक)'), findsNothing);

        // Check save button label
        expect(find.text('उत्पादन जोडा'), findsOneWidget);
      },
    );
  });
}
