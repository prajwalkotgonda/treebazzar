import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/seller_material_catalog.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';

void main() {
  group('Free Trial Nursery Visibility Tests', () {
    test('An approved nursery can load with a numeric established year', () {
      final nursery = Nursery.fromMap({
        'status': 'approved',
        'sellerCategoryIds': ['nursery_plants'],
        'establishedYear': 2018,
      }, 'registered_nursery');

      expect(nursery.establishedYear, '2018');
      expect(nursery.isApproved, isTrue);
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: SellerMaterialCatalog.findById('nursery_plants')!,
        ),
        isTrue,
      );
    });

    test('Nurseries in Free Trial are automatically active and visible to customers', () {
      final freeTrialDoc = {
        'nurseryName': 'Anushka Hi-tech Nursery',
        'city': 'ambegaon',
        'phone': '9075479698',
        'status': 'free_trial',
        'sellerCategoryIds': ['nursery_plants'],
      };

      final nursery = Nursery.fromMap(freeTrialDoc, 'nursery_01');
      expect(nursery.isApproved, true);
      expect(nursery.status, NurseryStatus.approved);
      final category = SellerMaterialCatalog.findById('nursery_plants')!;
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: nursery,
          category: category,
        ),
        isTrue,
      );
      expect(
        SellerMaterialCatalog.nurseryMatchesCategory(
          nursery: TreeBazzarProvider.defaultDemoNursery,
          category: category,
        ),
        isFalse,
      );
    });

    test('Nurseries with status "trial" or "pending" are active during free trial', () {
      final trialDoc = {
        'nurseryName': 'Om sai Nursery',
        'city': 'निफाड',
        'status': 'trial',
      };
      final nurseryTrial = Nursery.fromMap(trialDoc, 'nursery_02');
      expect(nurseryTrial.isApproved, true);

      final pendingDoc = {
        'nurseryName': 'चैतन्य हायटेक नर्सरी',
        'city': 'श्रीरामपूर',
        'status': 'pending',
      };
      final nurseryPending = Nursery.fromMap(pendingDoc, 'nursery_03');
      expect(nurseryPending.isApproved, true);
    });

    test('Explicitly rejected or suspended nurseries remain hidden', () {
      final rejectedDoc = {
        'nurseryName': 'Bad Nursery',
        'status': 'rejected',
      };
      final nurseryRejected = Nursery.fromMap(rejectedDoc, 'nursery_04');
      expect(nurseryRejected.isApproved, false);
      expect(nurseryRejected.status, NurseryStatus.rejected);

      final suspendedDoc = {
        'nurseryName': 'Blocked Nursery',
        'status': 'suspended',
      };
      final nurserySuspended = Nursery.fromMap(suspendedDoc, 'nursery_05');
      expect(nurserySuspended.isApproved, false);
      expect(nurserySuspended.status, NurseryStatus.suspended);
    });

    test('Expired trial without premium is suspended/hidden', () {
      final expiredDoc = {
        'nurseryName': 'Expired Nursery',
        'status': 'expired',
        'isPremium': false,
      };
      final nurseryExpired = Nursery.fromMap(expiredDoc, 'nursery_06');
      expect(nurseryExpired.isApproved, false);
      expect(nurseryExpired.status, NurseryStatus.suspended);
    });

    test('Nurseries with autoApproval flags from web are automatically approved and parsed properly', () {
      final webAutoApproveDoc = {
        'name': 'Shivdeep Hi-tech Nursery',
        'owner': 'Shivaji Mhaske',
        'phoneNumber': '9545306054',
        'location': 'Newasa',
        'autoApproval': true,
        'image': 'https://example.com/nursery.jpg',
      };
      final nursery = Nursery.fromMap(webAutoApproveDoc, 'nursery_web_01');
      expect(nursery.isApproved, true);
      expect(nursery.nurseryName, 'Shivdeep Hi-tech Nursery');
      expect(nursery.ownerName, 'Shivaji Mhaske');
      expect(nursery.phone, '9545306054');
      expect(nursery.city, 'Newasa');
      expect(nursery.nurseryImages.isNotEmpty, true);
      expect(nursery.specialties.isNotEmpty, true);
    });
  });
}
