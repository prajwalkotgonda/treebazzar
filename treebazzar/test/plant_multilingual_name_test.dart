import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Plant Multi-Language Translation Tests', () {
    test('PlantTranslationHelper and Plant resolve "rose" across all supported languages', () {
      final mapEn = Plant.resolveAllLanguageNames('rose');
      expect(mapEn[AppLanguage.mr], 'गुलाब');
      expect(mapEn[AppLanguage.en], 'Rose');
      expect(mapEn[AppLanguage.hi], 'गुलाब');
      expect(mapEn[AppLanguage.gu], 'ગુલાબ');
      expect(mapEn[AppLanguage.kn], 'ಗುಲಾಬಿ');
      expect(mapEn[AppLanguage.ta], 'ரோஜா');

      final mapMr = Plant.resolveAllLanguageNames('गुलाब');
      expect(mapMr[AppLanguage.mr], 'गुलाब');
      expect(mapMr[AppLanguage.en], 'Rose');
      expect(mapMr[AppLanguage.hi], 'गुलाब');
      expect(mapMr[AppLanguage.gu], 'ગુલાબ');
      expect(mapMr[AppLanguage.kn], 'ಗುಲಾಬಿ');
      expect(mapMr[AppLanguage.ta], 'ரோஜா');
    });

    test('Plant resolves "mango" and "kesar mango" across languages', () {
      final mapMango = Plant.resolveAllLanguageNames('mango');
      expect(mapMango[AppLanguage.mr], 'आंबा');
      expect(mapMango[AppLanguage.en], 'Mango');
      expect(mapMango[AppLanguage.hi], 'आम');
      expect(mapMango[AppLanguage.gu], 'કેરી');
      expect(mapMango[AppLanguage.kn], 'ಮಾವು');
      expect(mapMango[AppLanguage.ta], 'மாம்பழம்');

      final mapKesar = Plant.resolveAllLanguageNames('kesar mango');
      expect(mapKesar[AppLanguage.mr], 'केशर आंबा');
      expect(mapKesar[AppLanguage.en], 'Kesar Mango');
      expect(mapKesar[AppLanguage.hi], 'केसर आम');
      expect(mapKesar[AppLanguage.gu], 'કેસર કેરી');
    });

    test('Plant.getName adapts to any selected AppLanguage', () {
      final plant = Plant(
        id: 'p1',
        nurseryId: 'n1',
        nameEn: 'Rose',
        nameMr: 'गुलाब',
        category: 'फुलझाडे',
        description: 'सुंदर गुलाब',
        imageUrl: '',
        varieties: [],
      );

      expect(plant.getName(AppLanguage.mr), 'गुलाब');
      expect(plant.getName(AppLanguage.en), 'Rose');
      expect(plant.getName(AppLanguage.hi), 'गुलाब');
      expect(plant.getName(AppLanguage.gu), 'ગુલાબ');
      expect(plant.getName(AppLanguage.kn), 'ಗುಲಾಬಿ');
      expect(plant.getName(AppLanguage.ta), 'ரோஜா');
    });

    testWidgets('AddEditPlantScreen shows multi-language preview when producer types "rose"', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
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

      // Find the plant name text field
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'rose');
      await tester.pumpAndSettle();

      // Check that Multi-Language preview rendered
      expect(find.textContaining('सर्व भाषांमध्ये आपोआप नाव'), findsOneWidget);
      expect(find.text('मराठी: '), findsWidgets);
      expect(find.text('गुलाब'), findsWidgets);
      expect(find.text('Rose'), findsWidgets);
      expect(find.text('ગુલાબ'), findsWidgets);
      expect(find.text('ಗುಲಾಬಿ'), findsWidgets);
      expect(find.text('ரோஜா'), findsWidgets);

      // Check quick Marathi apply chip
      expect(find.textContaining('मराठीत नाव: '), findsOneWidget);

      // Tap on quick apply button
      await tester.tap(find.textContaining('मराठीत नाव: '));
      await tester.pumpAndSettle();

      // The field should now contain the Marathi text "गुलाब"
      final formField = tester.widget<TextFormField>(nameField);
      expect(formField.controller?.text, 'गुलाब');
    });
  });
}
