import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/customer/customer_home_screen.dart';

void main() {
  group('Customer Logout Confirmation Popup Tests', () {
    testWidgets('Tapping logout button opens confirmation dialog and cancel keeps user logged in', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      provider.registerCustomer(
        name: 'रमेश जाधव',
        phone: '9876543210',
      );
      expect(provider.isLoggedIn, true);

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CustomerHomeScreen(),
          ),
        ),
      );
      await tester.pump();

      // Navigate to Settings / Profile tab (bottom bar index 4)
      final profileTab = find.byIcon(Icons.person_outline_rounded);
      expect(profileTab, findsOneWidget);
      await tester.tap(profileTab);
      await tester.pumpAndSettle();

      // Find logout ListTile and ensure it's visible
      final logoutTile = find.text('लॉगआउट करा');
      await tester.ensureVisible(logoutTile);
      await tester.pumpAndSettle();

      // Tap logout tile
      await tester.tap(logoutTile);
      await tester.pumpAndSettle();

      // Verify Popup dialog appears with confirmation message
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('लॉगआउट करायचे आहे का?'), findsOneWidget);
      expect(find.text('रद्द करा'), findsOneWidget);
      expect(find.text('होय, लॉगआउट'), findsOneWidget);

      // Tap 'रद्द करा' (Cancel)
      await tester.tap(find.text('रद्द करा'));
      await tester.pumpAndSettle();

      // Dialog is dismissed and user is STILL logged in
      expect(find.byType(AlertDialog), findsNothing);
      expect(provider.isLoggedIn, true);
    });

    testWidgets('Confirming logout logs out user and removes session', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TreeBazzarProvider();
      provider.registerCustomer(
        name: 'अमोल पाटील',
        phone: '9822001122',
      );
      expect(provider.isLoggedIn, true);

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CustomerHomeScreen(),
          ),
        ),
      );
      await tester.pump();

      // Navigate to Profile tab
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();

      // Find logout ListTile and ensure it's visible
      final logoutTile = find.text('लॉगआउट करा');
      await tester.ensureVisible(logoutTile);
      await tester.pumpAndSettle();

      // Tap logout tile
      await tester.tap(logoutTile);
      await tester.pumpAndSettle();

      // Tap 'होय, लॉगआउट' (Confirm logout)
      await tester.tap(find.text('होय, लॉगआउट'));
      await tester.pumpAndSettle();

      // User is now logged out
      expect(provider.isLoggedIn, false);
      expect(provider.currentUser, isNull);
    });
  });
}
