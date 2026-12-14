import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_profile_screen.dart';

void main() {
  test('Nursery primaryBannerImage generates unique diverse images across different nurseries', () {
    final customNursery = Nursery(
      id: "nursery_kolhapur_03",
      ownerUid: "owner_03",
      nurseryName: "महालक्ष्मी नर्सरी",
      ownerName: "तानाजी शिंदे",
      phone: "9822112235",
      whatsapp: "9822112235",
      address: "कोल्हापूर",
      city: "कोल्हापूर",
      district: "कोल्हापूर",
      latitude: 16.70,
      longitude: 74.24,
      nurseryImages: const ["https://firebasestorage.googleapis.com/v0/b/treebazzar/custom_nursery.jpg"],
      status: NurseryStatus.approved,
    );

    // Nursery with uploaded photo from Firebase Storage Blaze plan
    expect(customNursery.primaryBannerImage, "https://firebasestorage.googleapis.com/v0/b/treebazzar/custom_nursery.jpg");

    // Across 10 default nurseries, distinct diverse covers are selected
    final nurseries = List.generate(
      10,
      (i) => Nursery(
        id: "nursery_$i",
        ownerUid: "owner_$i",
        nurseryName: "नर्सरी क्र. $i",
        ownerName: "मालक $i",
        phone: "982211223$i",
        whatsapp: "982211223$i",
        address: "पत्ता $i",
        city: "पुणे",
        district: "पुणे",
        latitude: 18.52 + (i * 0.01),
        longitude: 73.85 + (i * 0.01),
        nurseryImages: const [],
        status: NurseryStatus.approved,
      ),
    );

    final covers = nurseries.map((n) => n.primaryBannerImage).toSet();
    expect(covers.length, greaterThanOrEqualTo(5));
  });

  testWidgets('NurseryProfileScreen shows cover photo and फोटो बदला action', (tester) async {
    final provider = TreeBazzarProvider();
    provider.loginNurseryOwner(phone: "9822012345", password: "1234");

    await tester.pumpWidget(
      ChangeNotifierProvider<TreeBazzarProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: NurseryProfileScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('फोटो बदला'), findsOneWidget);
    expect(find.textContaining('रोपवाटिकेचा मुख्य फोटो'), findsOneWidget);
  });
}
