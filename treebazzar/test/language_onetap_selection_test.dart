import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/l10n/app_strings.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/widgets/language_selection_dialog.dart';

void main() {
  group('LanguageSelectionDialog - One-Tap Selection Tests', () {
    testWidgets(
      'One-tap selection: Tapping a language sets it, closes sheet, without needing a continue button',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final provider = TreeBazzarProvider();
        // Start in English
        provider.setLanguage(AppLanguage.en);

        await tester.pumpWidget(
          ChangeNotifierProvider<TreeBazzarProvider>.value(
            value: provider,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => LanguageSelectionDialog.show(context),
                      child: const Text('Open Language Dialog'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open Dialog
        await tester.tap(find.text('Open Language Dialog'));
        await tester.pumpAndSettle();

        // Check that dialog is open
        expect(find.byType(LanguageSelectionDialog), findsOneWidget);
        expect(find.text('मराठी'), findsOneWidget);
        expect(find.text('हिन्दी'), findsOneWidget);

        // Verify that the old "Continue" / "पुढे जा" button is NO longer present
        expect(find.text('Continue'), findsNothing);
        expect(find.text('पुढे जा →'), findsNothing);
        expect(find.text('पुढे जा ➔'), findsNothing);

        // Tap on Marathi (One-Tap Click)
        await tester.tap(find.text('मराठी'));
        // Allow micro-pause (100ms) and modal animation to finish
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();

        // Check that language was changed to Marathi
        expect(provider.currentLanguage, equals(AppLanguage.mr));
        expect(provider.isMarathi, isTrue);

        // Check that dialog is now closed
        expect(find.byType(LanguageSelectionDialog), findsNothing);
      },
    );
  });
}
