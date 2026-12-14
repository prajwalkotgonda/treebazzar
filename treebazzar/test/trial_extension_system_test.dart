import 'package:flutter_test/flutter_test.dart';
import 'package:treebazzar/models/subscription_model.dart';

void main() {
  group('3-Day Free Trial and 3x Extension Tests', () {
    test('New subscription defaults to 3 days trial and 0 extensions', () {
      final sub = NurserySubscription(
        nurseryId: 'test_nursery',
        ownerName: 'Test Owner',
        ownerPhone: '9876543210',
        createdAt: DateTime.now(),
      );

      expect(sub.trialDays, 3);
      expect(sub.trialExtensionsCount, 0);
      expect(sub.canExtendTrial, isTrue);
      expect(sub.extensionsLeft, 3);
      expect(sub.isTrialActive, isTrue);
      expect(sub.daysLeftInTrial, 3);
    });

    test('Can extend trial up to 3 times (max limit 3)', () {
      var sub = NurserySubscription(
        nurseryId: 'test_nursery',
        ownerName: 'Test Owner',
        ownerPhone: '9876543210',
        createdAt: DateTime.now(),
      );

      // Extension 1 (+3 days -> total 6 days)
      sub = sub.copyWith(
        trialDays: sub.trialDays + 3,
        trialExtensionsCount: sub.trialExtensionsCount + 1,
      );
      expect(sub.trialDays, 6);
      expect(sub.trialExtensionsCount, 1);
      expect(sub.canExtendTrial, isTrue);
      expect(sub.extensionsLeft, 2);

      // Extension 2 (+3 days -> total 9 days)
      sub = sub.copyWith(
        trialDays: sub.trialDays + 3,
        trialExtensionsCount: sub.trialExtensionsCount + 1,
      );
      expect(sub.trialDays, 9);
      expect(sub.trialExtensionsCount, 2);
      expect(sub.canExtendTrial, isTrue);
      expect(sub.extensionsLeft, 1);

      // Extension 3 (+3 days -> total 12 days)
      sub = sub.copyWith(
        trialDays: sub.trialDays + 3,
        trialExtensionsCount: sub.trialExtensionsCount + 1,
      );
      expect(sub.trialDays, 12);
      expect(sub.trialExtensionsCount, 3);
      expect(sub.canExtendTrial, isFalse); // Can no longer extend!
      expect(sub.extensionsLeft, 0);
    });

    test('Serialization toMap and fromMap preserves trialExtensionsCount and trialDays', () {
      final sub = NurserySubscription(
        nurseryId: 'test_nursery',
        ownerName: 'Test Owner',
        ownerPhone: '9876543210',
        createdAt: DateTime.now(),
        trialDays: 6,
        trialExtensionsCount: 1,
      );

      final map = sub.toMap();
      final parsed = NurserySubscription.fromMap(map, 'test_nursery');

      expect(parsed.trialDays, 6);
      expect(parsed.trialExtensionsCount, 1);
      expect(parsed.canExtendTrial, isTrue);
      expect(parsed.extensionsLeft, 2);
    });
  });
}
