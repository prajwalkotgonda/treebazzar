import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_dashboard_screen.dart';

void main() {
  testWidgets('Nursery dashboard renders without overflow on narrow screens in Marathi',
      (tester) async {
    // Test on a narrow screen (360 width, standard phone)
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final provider = TreeBazzarProvider();
    provider.setLanguage(AppLanguage.mr);
    provider.registerNurseryOwner(
      nurseryName: 'साई समर्थ नर्सरी आणि कृषी सेवा केंद्र',
      ownerName: 'अक्षय कुंभार पाटील',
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
      imageUrl: '',
      varieties: [
        PlantVariety(
          varietyName: 'लाल गुलाब स्पेशल व्हरायटी',
          price: 150,
          inStock: true,
          stockCount: 500,
        ),
        PlantVariety(
          varietyName: 'पिवळा गुलाब संकरित',
          price: 180,
          inStock: false,
          stockCount: 0,
        ),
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

    // Verify dashboard rendered without any overflow
    expect(find.byType(NurseryDashboardScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap on total plants stat card to open detail sheet
    final totalPlantsCard = find.text('एकूण रोपे');
    if (totalPlantsCard.evaluate().isNotEmpty) {
      await tester.tap(totalPlantsCard.first);
      await tester.pumpAndSettle();

      // Verify no overflow in the bottom sheet
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
