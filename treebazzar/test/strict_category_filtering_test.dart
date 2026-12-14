import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';

void main() {
  group('Strict Seller Category Filtering Tests', () {
    final ropvatikaCat = SellerMaterialCatalog.findById('nursery_plants')!;
    final tissueCultureCat = SellerMaterialCatalog.findById('tissue_culture')!;
    final cocopeatCat = SellerMaterialCatalog.findById('cocopeat')!;

    test('Nursery with explicit sellerCategoryIds [nursery_plants] only shows in ropvatika', () {
      final nursery = Nursery(
        id: 'test_nursery_1',
        ownerUid: 'uid_1',
        nurseryName: 'Om Agriculture Hi-Tech Nursery',
        ownerName: 'Ramesh',
        phone: '9876543210',
        whatsapp: '9876543210',
        address: 'Sangli',
        city: 'Sangli',
        district: 'Sangli',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: const [],
        bio: 'Leading agriculture and tissue culture plant research center', // has "culture"
        specialties: const ['रोपवाटिका, नर्सरी व रोपे उत्पादक', 'फळझाडे कलमे'],
        sellerCategoryIds: const ['nursery_plants'],
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: ropvatikaCat,
        ),
        isTrue,
      );

      // Must NOT leak into Tissue Culture even with "culture" in bio!
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: tissueCultureCat,
        ),
        isFalse,
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: cocopeatCat,
        ),
        isFalse,
      );
    });

    test('Legacy nursery with ropvatika specialties does NOT leak into tissue culture', () {
      final nursery = Nursery(
        id: 'test_nursery_2',
        ownerUid: 'uid_2',
        nurseryName: 'Shri Ram Nursery & Rose Lab', // has "Lab"
        ownerName: 'Suresh',
        phone: '9876543211',
        whatsapp: '9876543211',
        address: 'Miraj',
        city: 'Miraj',
        district: 'Sangli',
        latitude: 16.85,
        longitude: 74.58,
        nurseryImages: const [],
        bio: 'All types of grafted seedlings and plants available.',
        specialties: const ['रोपवाटिका, नर्सरी व रोपे उत्पादक', 'फळझाडे कलमे', 'फुलझाडे'],
        sellerCategoryIds: const [],
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: ropvatikaCat,
        ),
        isTrue,
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: tissueCultureCat,
        ),
        isFalse,
      );
    });

    test('Tissue culture nursery only shows in tissue culture', () {
      final nursery = Nursery(
        id: 'test_nursery_3',
        ownerUid: 'uid_3',
        nurseryName: 'Green Biotech Labs',
        ownerName: 'Mahesh',
        phone: '9876543212',
        whatsapp: '9876543212',
        address: 'Kolhapur',
        city: 'Kolhapur',
        district: 'Kolhapur',
        latitude: 16.7,
        longitude: 74.2,
        nurseryImages: const [],
        specialties: const ['टिश्युकल्चर लॅब / वनस्पती', 'केळी व ऊस टिश्युकल्चर'],
        sellerCategoryIds: const ['tissue_culture'],
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: tissueCultureCat,
        ),
        isTrue,
      );

      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: ropvatikaCat,
        ),
        isFalse,
      );
    });
  });
}
