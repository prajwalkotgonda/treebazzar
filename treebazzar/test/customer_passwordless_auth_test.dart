import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/customer_auth_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Customer Passwordless Auth Tests', () {
    test('Provider allows passwordless customer registration and login with mobile number only', () {
      final provider = TreeBazzarProvider();

      // Register new customer with just name, phone, city
      provider.registerCustomer(
        name: 'विजय पाटील',
        phone: '9890123456',
        city: 'कोल्हापूर',
      );

      expect(provider.currentUser?.name, 'विजय पाटील');
      expect(provider.currentUser?.phone, '9890123456');
      expect(provider.currentUser?.city, 'कोल्हापूर');

      // Simulate logout
      provider.logout();
      expect(provider.currentUser, isNull);

      // Log back in using ONLY the 10-digit mobile number!
      final loginSuccess = provider.loginCustomer(phone: '9890123456');
      expect(loginSuccess, isTrue);
      expect(provider.currentUser?.name, 'विजय पाटील');
      expect(provider.currentUser?.city, 'कोल्हापूर');

      // Unregistered phone cannot log in
      final unregLogin = provider.loginCustomer(phone: '7507700162');
      expect(unregLogin, isFalse);
      expect(provider.isCustomerRegistered('7507700162'), isFalse);
    });

    testWidgets('CustomerAuthScreen Login and Register tabs do not show password fields', (tester) async {
      final provider = TreeBazzarProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<TreeBazzarProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CustomerAuthScreen(initialIsRegister: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Login tab should have mobile number field and login button, NO password field
      expect(find.textContaining('मोबाईल नंबर'), findsWidgets);
      expect(find.text('लॉगिन करा'), findsWidgets);
      expect(find.textContaining('पासवर्ड'), findsNothing);

      // Switch to Register tab
      await tester.tap(find.text('नवीन नोंदणी'));
      await tester.pumpAndSettle();

      // Register tab should have Name, Mobile Number, City, and NO password field
      expect(find.textContaining('आपले पूर्ण नाव'), findsOneWidget);
      expect(find.textContaining('मोबाईल नंबर'), findsWidgets);
      expect(find.textContaining('गाव / शहर'), findsOneWidget);
      expect(find.text('नोंदणी पूर्ण करा'), findsOneWidget);
      expect(find.textContaining('पासवर्ड'), findsNothing);
    });
  });
}
