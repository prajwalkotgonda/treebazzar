import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/nursery_model.dart';
import 'package:treebazzar/models/user_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/services/firestore_service.dart';

void main() {
  group('Web-Added Nursery Login & Sync Tests', () {
    test('normalizePhone10 handles +91, 91, 0, spaces and hyphens cleanly', () {
      expect(FirestoreService.normalizePhone10('+91 98220 12345'), '9822012345');
      expect(FirestoreService.normalizePhone10('919822012345'), '9822012345');
      expect(FirestoreService.normalizePhone10('09822012345'), '9822012345');
      expect(FirestoreService.normalizePhone10('98220-12345'), '9822012345');
      expect(FirestoreService.normalizePhone10('9822012345'), '9822012345');
    });

    test('parseUserRole handles web seller role aliases properly', () {
      expect(FirestoreService.parseUserRole('nurseryAdmin'), UserRole.nurseryAdmin);
      expect(FirestoreService.parseUserRole('nursery_admin'), UserRole.nurseryAdmin);
      expect(FirestoreService.parseUserRole('seller'), UserRole.nurseryAdmin);
      expect(FirestoreService.parseUserRole('producer'), UserRole.nurseryAdmin);
      expect(FirestoreService.parseUserRole('owner'), UserRole.nurseryAdmin);
      expect(FirestoreService.parseUserRole('superAdmin'), UserRole.superAdmin);
      expect(FirestoreService.parseUserRole('customer'), UserRole.customer);
    });

    test('Web-added nursery with +91 phone and customer on same phone logs in with exact password', () async {
      final provider = TreeBazzarProvider();
      final webNursery = Nursery.fromMap({
        'id': 'web_nursery_101',
        'ownerUid': 'web_owner_101',
        'nurseryName': 'सह्याद्री हायटेक नर्सरी',
        'ownerName': 'सुनील देशमुख',
        'phone': '+91 97650 11223',
        'whatsapp': '+91 97650 11223',
        'address': 'मिरज रोड',
        'city': 'सांगली',
        'district': 'सांगली',
        'status': 'approved',
        'sellerCategoryIds': ['nursery_plants', 'cocopeat'],
      }, 'web_nursery_101');

      provider.setInitialDataForTesting(nurseries: [webNursery]);

      // Simulate Firestore users sync: first seller doc (from web), then customer doc on same phone
      provider.mergeLiveUsersForTesting([
        {
          'uid': 'web_owner_101',
          'name': 'सुनील देशमुख',
          'phone': '+91 97650 11223',
          'password': 'pass@9765',
          'role': 'seller',
          'assignedNurseryId': 'web_nursery_101',
          'city': 'सांगली',
        },
        {
          'uid': 'cust_9765',
          'name': 'सुनील देशमुख',
          'phone': '9765011223',
          'password': '1234',
          'role': 'customer',
          'city': 'सांगली',
        },
      ]);

      // Wrong password must fail (must NOT fall through to unauthenticated _nurseries)
      final wrongResult = await provider.loginNurseryOwnerAsync(
        phone: '9765011223',
        password: 'wrong_password',
      );
      expect(wrongResult, isFalse);
      expect(provider.isLoggedIn, isFalse);

      // Exact password from web must succeed even when app login uses 10 digits without +91
      final okResult = await provider.loginNurseryOwnerAsync(
        phone: '9765011223',
        password: 'pass@9765',
      );
      expect(okResult, isTrue);
      expect(provider.isLoggedIn, isTrue);
      expect(provider.currentUser?.role, UserRole.nurseryAdmin);
      expect(provider.loggedInOwnerNursery?.id, 'web_nursery_101');
      expect(provider.loggedInOwnerNursery?.nurseryName, 'सह्याद्री हायटेक नर्सरी');
    });
  });
}
