import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/models/subscription_model.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/subscription/nursery_subscription_paywall_screen.dart';

void main() {
  group('Dynamic SubscriptionPlanConfig Tests', () {
    test('Defaults to 6499 / 6 months / 3 trial days when Firestore doc is absent', () {
      final cfg = SubscriptionPlanConfig.fromMap(null);
      expect(cfg.planAmount, 6499.0);
      expect(cfg.formattedAmount, '6,499');
      expect(cfg.planDurationMonths, 6);
      expect(cfg.trialDays, 3);
      expect(cfg.showDuration, isTrue);
    });

    test('Parses showDuration visibility flag from app_config/subscription', () {
      final hiddenCfg = SubscriptionPlanConfig.fromMap({
        'planAmount': 2500,
        'planDurationMonths': 6,
        'trialDays': 3,
        'showDuration': false,
      });
      expect(hiddenCfg.showDuration, isFalse);

      final visibleCfg = SubscriptionPlanConfig.fromMap({
        'planAmount': 2500,
        'planDurationMonths': 6,
        'trialDays': 3,
        'showDuration': true,
      });
      expect(visibleCfg.showDuration, isTrue);

      final invalidCfg = SubscriptionPlanConfig.fromMap({
        'showDuration': 'invalid',
      });
      expect(invalidCfg.showDuration, isTrue);
    });

    test('Parses updated Web Admin app_config/subscription values cleanly', () {
      final cfg = SubscriptionPlanConfig.fromMap({
        'planAmount': 4999,
        'planDurationMonths': 12,
        'trialDays': 7,
      });
      expect(cfg.planAmount, 4999.0);
      expect(cfg.formattedAmount, '4,999');
      expect(cfg.planDurationMonths, 12);
      expect(cfg.trialDays, 7);
      expect(cfg.formattedPerMonth, '417');

      final bigCfg = SubscriptionPlanConfig.fromMap({
        'planAmount': 125000,
        'planDurationMonths': 12,
        'trialDays': 5,
      });
      expect(bigCfg.formattedAmount, '1,25,000');
    });

    test('Falls back safely on invalid/negative Web Admin values', () {
      final cfg = SubscriptionPlanConfig.fromMap({
        'planAmount': 0,
        'planDurationMonths': -1,
        'trialDays': -3,
      });
      expect(cfg.planAmount, 6499.0);
      expect(cfg.planDurationMonths, 6);
      expect(cfg.trialDays, 3);
    });

    testWidgets('Paywall renders default 6,499 initially when app_config/subscription is unset', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>(
          create: (_) => TreeBazzarProvider(),
          child: const MaterialApp(
            home: NurserySubscriptionPaywallScreen(
              nurseryId: 'test_nursery',
              nurseryName: 'Green Valley',
              ownerName: 'Akshay',
              ownerPhone: '9876543210',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('6,499'), findsOneWidget);
      expect(find.textContaining('6,499'), findsWidgets);
    });

    test('Web Admin +3 Days extension via trialEndDate on nurseries doc reactivates expired trial', () {
      final tenDaysAgo = DateTime.now().subtract(const Duration(days: 10));
      final expiredSub = NurserySubscription(
        nurseryId: 'n_1',
        ownerName: 'Test Owner',
        ownerPhone: '9822012345',
        createdAt: tenDaysAgo,
        trialDays: 3,
      );
      expect(expiredSub.isTrialActive, isFalse);
      expect(expiredSub.hasActiveAccess, isFalse);

      // Web Admin extends +3 Days by setting trialEndDate on `nurseries/{id}`
      final extendedSub = expiredSub.mergeWithNurseryDoc({
        'trialEndDate': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
        'trialExtensionsCount': 1,
      });
      expect(extendedSub.isTrialActive, isTrue);
      expect(extendedSub.hasActiveAccess, isTrue);
      expect(extendedSub.daysLeftInTrial, 3);
      expect(extendedSub.trialExtensionsCount, 1);
    });

    test('Web Admin +3 Days extension via trialDays and Approve Plan / Suspend sync properly', () {
      final sub = NurserySubscription(
        nurseryId: 'n_2',
        ownerName: 'Owner',
        ownerPhone: '9822012346',
        createdAt: DateTime.now(),
        trialDays: 3,
      );

      final extended = sub.mergeWithNurseryDoc({'trialDays': 6, 'trialExtensionsCount': 1});
      expect(extended.daysLeftInTrial, 6);
      expect(extended.isTrialActive, isTrue);

      final approved = extended.mergeWithNurseryDoc({
        'isPremium': true,
        'premiumExpiryDate': DateTime.now().add(const Duration(days: 180)).toIso8601String(),
      });
      expect(approved.isPremiumActive, isTrue);
      expect(approved.hasActiveAccess, isTrue);

      final suspended = approved.mergeWithNurseryDoc({
        'isSuspended': true,
        'status': 'suspended',
      });
      expect(suspended.isPremiumActive, isFalse);
      expect(suspended.isTrialActive, isFalse);
      expect(suspended.hasActiveAccess, isFalse);
    });
  });
}
