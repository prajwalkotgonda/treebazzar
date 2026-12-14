import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';

Widget createTestWidget(Widget child, {TreeBazzarProvider? provider}) {
  return ChangeNotifierProvider<TreeBazzarProvider>.value(
    value: provider ?? TreeBazzarProvider(),
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  group('Category-Specific Units Form Verification Tests', () {
    testWidgets('1. Cocopeat category displays [ग्रॅम, किलो, नग] and keeps custom input empty initially', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "कोकोपीट उत्पादक",
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining("कोकोपीट उत्पादक"), findsWidgets);
      expect(find.textContaining("विक्रीचे एकक व पॅकिंग *"), findsWidgets);
      expect(find.text("ग्रॅम"), findsWidgets);
      expect(find.text("किलो"), findsWidgets);
      expect(find.text("नग"), findsWidgets);
      expect(find.text("स्वतः लिहा"), findsNothing);

      final customField = tester.widget<TextFormField>(find.byKey(const ValueKey('custom_unit_field_0')));
      expect(customField.controller?.text, isEmpty);
    });

    testWidgets('2. Seeds, Fertilizers & Pesticides category displays [पाकीट, बॉटल, किलो, ग्रॅम, लिटर]', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "बियाणे, खते आणि औषधे",
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining("बियाणे, खते आणि औषधे"), findsWidgets);
      expect(find.text("पाकीट"), findsWidgets);
      expect(find.text("बॉटल"), findsWidgets);
      expect(find.text("किलो"), findsWidgets);
      expect(find.text("ग्रॅम"), findsWidgets);
      expect(find.text("लिटर"), findsWidgets);
      expect(find.text("स्वतः लिहा"), findsNothing);
    });

    testWidgets('3. Machinery & Equipment category displays [नग, सेट, किट]', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "नर्सरी मशिनरी व उपकरणे उत्पादक",
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining("नर्सरी मशिनरी व उपकरणे उत्पादक"), findsWidgets);
      expect(find.text("नग"), findsWidgets);
      expect(find.text("सेट"), findsWidgets);
      expect(find.text("किट"), findsWidgets);
      expect(find.text("किलो"), findsNothing);
    });

    testWidgets('4. Soil & Water Testing category displays [नमुना, चाचणी, पॅकेज] and service labels', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "माती व पाणी परीक्षण लॅब",
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining("माती व पाणी परीक्षण लॅब"), findsWidgets);
      expect(find.text("चाचणी / सेवेचे नाव *"), findsWidgets);
      expect(find.text("नमुना"), findsWidgets);
      expect(find.text("चाचणी"), findsWidgets);
      expect(find.text("पॅकेज"), findsWidgets);
      expect(find.textContaining("दैनिक क्षमता"), findsWidgets);
    });

    testWidgets('5. Tapping a unit chip dynamically updates price label', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "कोकोपीट उत्पादक",
          ),
        ),
      );
      await tester.pumpAndSettle();

      // By default for cocopeat, first unit "ग्रॅम" is selected
      expect(find.textContaining("दर (₹) * / ग्रॅम"), findsWidgets);

      // Tap on "किलो" and verify box remains empty
      await tester.tap(find.text("किलो").first);
      await tester.pumpAndSettle();
      expect(find.textContaining("दर (₹) * / किलो"), findsWidgets);

      // Tap on "नग"
      await tester.tap(find.text("नग").first);
      await tester.pumpAndSettle();
      expect(find.textContaining("दर (₹) * / नग"), findsWidgets);

      final customField = tester.widget<TextFormField>(find.byKey(const ValueKey('custom_unit_field_0')));
      expect(customField.controller?.text, isEmpty);
    });

    testWidgets('6. Typing pack weight for Cocopeat combines cleanly with selected unit chip', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "कोकोपीट उत्पादक",
          ),
        ),
      );
      await tester.pumpAndSettle();

      final customField = find.byKey(const ValueKey('custom_unit_field_0'));
      expect(customField, findsOneWidget);

      await tester.enterText(customField, "650");
      await tester.pumpAndSettle();

      expect(find.textContaining("दर (₹) * / 650 ग्रॅम"), findsWidgets);
      expect(find.textContaining("उपलब्ध साठा / प्रमाण * (650 ग्रॅम)"), findsWidgets);

      await tester.enterText(customField, "५ किलो बॅग");
      await tester.pumpAndSettle();

      expect(find.textContaining("दर (₹) * / ५ किलो बॅग"), findsWidgets);
      expect(find.textContaining("उपलब्ध साठा / प्रमाण * (५ किलो बॅग)"), findsWidgets);
    });

    testWidgets('7. Tapping popular item suggestion fills product name for Seeds', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "बियाणे, खते आणि औषधे",
          ),
          provider: provider,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text("टोमॅटो हायब्रिड बियाणे").first);
      await tester.pumpAndSettle();

      expect(find.text("टोमॅटो हायब्रिड बियाणे"), findsWidgets);
    });
  });
}
