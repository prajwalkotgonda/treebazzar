import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/nursery_auth_screen.dart';
import 'package:treebazzar/widgets/nursery_contact_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Additional Phone Numbers (Sales Team) Tests', () {
    test('Nursery model preserves, serializes, and deduplicates additionalPhones', () {
      final nursery = Nursery(
        id: 'n_100',
        ownerUid: 'o_100',
        nurseryName: 'साई नर्सरी',
        ownerName: 'अक्षय',
        phone: '9822011111',
        whatsapp: '9822022222',
        additionalPhones: const ['9822033333', '9822044444', '9822011111'],
        address: 'तासगाव',
        city: 'तासगाव',
        district: 'सांगली',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: const [],
      );

      expect(nursery.allCallNumbers, equals(['9822011111', '9822033333', '9822044444']));
      expect(nursery.allWhatsAppNumbers, equals(['9822022222', '9822033333', '9822044444', '9822011111']));

      final map = nursery.toMap();
      expect(map['additionalPhones'], equals(['9822033333', '9822044444', '9822011111']));

      final restored = Nursery.fromMap(map, 'n_100');
      expect(restored.additionalPhones, equals(['9822033333', '9822044444', '9822011111']));
    });

    testWidgets('NurseryAuthScreen allows adding unlimited extra phone numbers without name fields and removing them', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: NurseryAuthScreen(initialIsRegister: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addBtn = find.text('+ आणखी नंबर जोडा');
      expect(addBtn, findsOneWidget);

      await tester.ensureVisible(addBtn);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('अतिरिक्त नंबर 1'), findsOneWidget);

      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('अतिरिक्त नंबर 1'), findsOneWidget);
      expect(find.text('अतिरिक्त नंबर 2'), findsOneWidget);

      // Delete the second added number
      await tester.tap(find.byIcon(Icons.delete_outline_rounded).last);
      await tester.pumpAndSettle();

      expect(find.text('अतिरिक्त नंबर 1'), findsOneWidget);
      expect(find.text('अतिरिक्त नंबर 2'), findsNothing);
    });

    testWidgets('NurseryContactHelper shows number picker bottom sheet when multiple numbers exist', (tester) async {
      final provider = TreeBazzarProvider();
      final nursery = Nursery(
        id: 'n_200',
        ownerUid: 'o_200',
        nurseryName: 'ग्रीन व्हॅली नर्सरी',
        ownerName: 'भूषण',
        phone: '9822011111',
        whatsapp: '9822011111',
        additionalPhones: const ['9822099999', '9822088888'],
        address: 'सांगली',
        city: 'सांगली',
        district: 'सांगली',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: const [],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => NurseryContactHelper.callNursery(context, nursery),
                    child: const Text('Call Now'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Call Now'));
      await tester.pumpAndSettle();

      expect(find.text('कॉल करण्यासाठी नंबर निवडा'), findsOneWidget);
      expect(find.text('9822011111'), findsOneWidget);
      expect(find.text('9822099999'), findsOneWidget);
      expect(find.text('9822088888'), findsOneWidget);
    });
  });
}
