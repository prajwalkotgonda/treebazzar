import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';

void main() {
  group('AddEditPlantScreen - Dynamic Category Detection & Default Tests', () {
    testWidgets(
      'Category is empty by default (not defaulting to फलझाडे) and auto-detects from plant name',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final provider = TreeBazzarProvider();
        await tester.pumpWidget(
          ChangeNotifierProvider<TreeBazzarProvider>.value(
            value: provider,
            child: const MaterialApp(
              home: AddEditPlantScreen(nurseryId: 'nursery_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Find plant name field and category field
        final nameField = find.byType(TextField).first;
        final categoryField = find.byWidgetPredicate((w) =>
            w is TextField &&
            w.decoration?.hintText != null &&
            w.decoration!.hintText!.contains('फुलझाडे, फळझाडे'));

        expect(categoryField, findsOneWidget);
        final initialCatWidget = tester.widget<TextField>(categoryField);
        // By default, category must NOT be pre-filled with फळझाडे or any other category
        expect(initialCatWidget.controller?.text, isEmpty);

        // 2. Type "गुलाब" (Rose) -> Category must automatically change to "फुलझाडे"
        await tester.enterText(nameField, 'गुलाब');
        await tester.pumpAndSettle();

        final flowerCatWidget = tester.widget<TextField>(categoryField);
        expect(flowerCatWidget.controller?.text, 'फुलझाडे');

        // 3. Type "आंबा" (Mango) -> Category must automatically change to "फळझाडे"
        await tester.enterText(nameField, 'आंबा');
        await tester.pumpAndSettle();

        final fruitCatWidget = tester.widget<TextField>(categoryField);
        expect(fruitCatWidget.controller?.text, 'फळझाडे');

        // 4. Type "टोमॅटो" (Tomato) -> Category must automatically change to "भाजीपाला रोपे"
        await tester.enterText(nameField, 'टोमॅटो');
        await tester.pumpAndSettle();

        final vegCatWidget = tester.widget<TextField>(categoryField);
        expect(vegCatWidget.controller?.text, 'भाजीपाला रोपे');

        // 5. Producer can also manually type custom category
        await tester.enterText(categoryField, 'माझी खास जात');
        await tester.pumpAndSettle();

        final customCatWidget = tester.widget<TextField>(categoryField);
        expect(customCatWidget.controller?.text, 'माझी खास जात');
      },
    );
  });
}
