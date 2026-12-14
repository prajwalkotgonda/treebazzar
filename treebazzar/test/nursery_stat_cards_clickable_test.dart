import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_dashboard_screen.dart';

void main() {
  group('Nursery Dashboard Clickable Stat Cards Tests', () {
    testWidgets(
      'Clicking on एकूण रोपे, उपलब्ध, एकूण प्रकार and ग्राहक आकडेवारी opens their respective detailed sheets',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final provider = TreeBazzarProvider();
        provider.registerNurseryOwner(
          nurseryName: 'साई समर्थ नर्सरी',
          ownerName: 'अक्षय कुंभार',
          phone: '9822012345',
          password: 'password123',
          address: 'तासगाव रोड',
          city: 'Sangli',
          district: 'Sangli',
          bio: 'उत्कृष्ट रोपे मिळण्याचे ठिकाण',
        );
        provider.demoToggleApproval();

        final plant = Plant(
          id: 'plant_01',
          nurseryId: provider.loggedInOwnerNursery!.id,
          nameMr: 'गुलाब',
          nameEn: 'Rose',
          category: 'फुलझाडे',
          description: 'सुंदर गुलाब रोपे',
          imageUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23',
          varieties: [
            PlantVariety(varietyName: 'लाल गुलाब', price: 50, inStock: true),
            PlantVariety(varietyName: 'पिवळा गुलाब', price: 70, inStock: true),
            PlantVariety(varietyName: 'काळा गुलाब', price: 120, inStock: false),
          ],
        );

        provider.addPlant(plant);

        await tester.pumpWidget(
          ChangeNotifierProvider<TreeBazzarProvider>.value(
            value: provider,
            child: const MaterialApp(
              home: NurseryDashboardScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Verify "एकूण रोपे" is clickable and opens total plants sheet
        final totalPlantsCard = find.text('एकूण रोपे');
        expect(totalPlantsCard, findsOneWidget);
        await tester.tap(totalPlantsCard);
        await tester.pumpAndSettle();

        expect(find.text('एकूण रोपांची यादी'), findsOneWidget);
        expect(find.text('गुलाब'), findsWidgets);
        expect(find.text('फुलझाडे • 3 प्रकार'), findsOneWidget);

        // Close sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 2. Verify "उपलब्ध" is clickable and opens in-stock sheet
        final inStockCard = find.text('उपलब्ध').first;
        await tester.tap(inStockCard);
        await tester.pumpAndSettle();

        expect(find.text('उपलब्ध रोपे व साठा'), findsOneWidget);
        expect(find.text('2 प्रकार उपलब्ध'), findsOneWidget);
        expect(find.text('लाल गुलाब: ₹50'), findsOneWidget);
        expect(find.text('पिवळा गुलाब: ₹70'), findsOneWidget);

        // Close sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 3. Verify "एकूण प्रकार" is clickable and opens all varieties sheet
        final totalVarietiesCard = find.text('एकूण प्रकार');
        expect(totalVarietiesCard, findsOneWidget);
        await tester.tap(totalVarietiesCard);
        await tester.pumpAndSettle();

        expect(find.text('एकूण सर्व रोपांचे प्रकार'), findsOneWidget);
        expect(find.text('लाल गुलाब'), findsWidgets);
        expect(find.text('पिवळा गुलाब'), findsWidgets);
        expect(find.text('काळा गुलाब'), findsWidgets);
        expect(find.text('₹120'), findsWidgets);

        // Close sheet
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 4. Verify Contact Analytics row is clickable and opens analytics sheet
        final analyticsCard = find.textContaining('ग्राहकांच्या संपर्काची आकडेवारी');
        expect(analyticsCard, findsOneWidget);
        await tester.tap(analyticsCard);
        await tester.pumpAndSettle();

        expect(find.text('ग्राहकांच्या संपर्काचा तपशील'), findsOneWidget);
        expect(find.text('रोपवाटिका प्रोफाइल पाहिले'), findsOneWidget);
        expect(find.text('रोपांची माहिती पाहिली'), findsOneWidget);
        expect(find.text('WhatsApp संपर्क (Inquiries)'), findsOneWidget);
        expect(find.text('थेट फोन कॉल क्लीक'), findsOneWidget);
      },
    );
  });
}
