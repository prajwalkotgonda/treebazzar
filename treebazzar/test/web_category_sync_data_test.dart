import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/plant_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('7-Category Web & Firestore Data Sync Tests', () {
    test('Plant.toMap and Plant.fromMap preserve and resolve canonical categoryId for all 7 categories', () {
      for (final cat in SellerMaterialCatalog.categories) {
        final plant = Plant(
          id: 'p_${cat.id}',
          nurseryId: 'n_1',
          nameEn: 'Test Item',
          nameMr: 'चाचणी उत्पादन',
          category: cat.nameMr,
          subcategory: cat.nameEn,
          description: 'desc',
          imageUrl: '',
          varieties: [PlantVariety(varietyName: 'नग', price: 100)],
        );

        final map = plant.toMap();
        expect(map['categoryId'], equals(cat.id), reason: 'toMap must include categoryId for ${cat.id}');

        final parsed = Plant.fromMap({
          'id': 'p_${cat.id}',
          'nurseryId': 'n_1',
          'nameEn': 'Test Item',
          'nameMr': 'चाचणी उत्पादन',
          'category': cat.nameMr,
          'subcategory': cat.nameEn,
          'varieties': [],
        });
        expect(parsed.categoryId, equals(cat.id), reason: 'fromMap must resolve categoryId for ${cat.id}');
      }
    });

    test('addSpecialtyToNursery updates both specialties and sellerCategoryIds', () async {
      final provider = TreeBazzarProvider();
      provider.registerNurseryOwner(
        ownerName: 'अक्षय',
        phone: '9822012345',
        password: '1234',
        nurseryName: 'साई नर्सरी',
        address: 'सांगली',
        city: 'सांगली',
        district: 'सांगली',
        bio: 'रोपे',
        specialties: const ['रोपवाटिका, नर्सरी व रोपे उत्पादक'],
        sellerCategoryIds: const ['nursery_plants'],
      );

      final nurseryId = provider.loggedInOwnerNursery!.id;
      await provider.addSpecialtyToNursery(
        nurseryId: nurseryId,
        specialty: 'कोकोपीट उत्पादक',
        categoryId: 'cocopeat',
      );

      final updated = provider.getNurseryById(nurseryId)!;
      expect(updated.specialties, contains('कोकोपीट उत्पादक'));
      expect(updated.sellerCategoryIds, contains('nursery_plants'));
      expect(updated.sellerCategoryIds, contains('cocopeat'));
    });

    test('Nursery.fromMap parses web facilities and matches nursery_plants category', () {
      final webDoc = {
        'id': 'nur-1795711673072',
        'nurseryName': 'Girme Nursery',
        'ownerName': 'Girme',
        'phone': '9822000111',
        'address': 'Uruli Kanchan',
        'city': 'Pune',
        'district': 'Pune',
        'status': 'approved',
        'facilities': ['Grafted Fruit Trees', 'Indoor Plants'],
      };

      final nursery = Nursery.fromMap(webDoc, 'nur-1795711673072');
      expect(nursery.specialties, containsAll(['Grafted Fruit Trees', 'Indoor Plants']));
      final plantCat = SellerMaterialCatalog.findById('nursery_plants')!;
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(nursery: nursery, category: plantCat),
        isTrue,
      );
    });
  });
}
