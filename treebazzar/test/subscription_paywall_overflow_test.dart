import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/subscription/nursery_subscription_paywall_screen.dart';

void main() {
  testWidgets('Paywall screen payment methods row does not overflow on narrow screens', (tester) async {
    // Very narrow phone width (320 x 640)
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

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

    // Verify payment accepted text is rendered
    expect(find.textContaining('Visa • Mastercard • RuPay'), findsOneWidget);

    // Verify no exception occurred
    expect(tester.takeException(), isNull);
  });
}
