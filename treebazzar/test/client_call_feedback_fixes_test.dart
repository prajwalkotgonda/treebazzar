import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:treebazzar/providers/tree_bazzar_provider.dart';
import 'package:treebazzar/screens/auth/seller_category_selection_screen.dart';
import 'package:treebazzar/screens/nursery_admin/add_edit_plant_screen.dart';
import 'package:treebazzar/screens/nursery_admin/nursery_dashboard_screen.dart';

Widget createTestWidget(Widget child, {TreeBazzarProvider? provider}) {
  return ChangeNotifierProvider<TreeBazzarProvider>(
    create: (_) => provider ?? TreeBazzarProvider(),
    child: MaterialApp(home: child),
  );
}

void main() {
  group('Client Feedback Fixes Tests', () {
    testWidgets('1. NurseryDashboardScreen displays clean uncluttered dashboard without banners', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      final loggedIn = provider.loginNurseryOwner(phone: "9822012345", password: "1234");
      expect(loggedIn, isTrue);

      await tester.pumpWidget(
        createTestWidget(
          const NurseryDashboardScreen(
            activeCategory: "कोकोपीट उत्पादक",
            activeCategoryId: "cocopeat",
          ),
          provider: provider,
        ),
      );
      await tester.pumpAndSettle();

      // Active category is cleanly in AppBar title
      expect(find.text("कोकोपीट उत्पादक"), findsWidgets);
      // Clutter banners removed per client call recording
      expect(find.text("सक्रिय व्यवसाय श्रेणी"), findsNothing);
      expect(find.text("कॅटेगरी बदला"), findsNothing);
    });

    testWidgets('2. AddEditPlantScreen with Cocopeat initialCategory shows cocopeat specs & suppresses plant fields', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        createTestWidget(
          const AddEditPlantScreen(
            nurseryId: "test_nursery",
            initialCategory: "कोकोपीट उत्पादक",
          ),
          provider: provider,
        ),
      );
      await tester.pumpAndSettle();

      // Cocopeat category is cleanly selected in single common form
      expect(find.textContaining("कोकोपीट उत्पादक"), findsWidgets);

      // Verify Cocopeat common units are loaded (ग्रॅम, किलो, नग) and no Custom chip
      expect(find.text("ग्रॅम"), findsWidgets);
      expect(find.text("किलो"), findsWidgets);
      expect(find.text("नग"), findsWidgets);
      expect(find.text("स्वतः लिहा"), findsNothing);

      // Verify plant-specific age / height labels are NOT in the tree
      expect(find.text("रोपाचे वय निवडा किंवा टाका"), findsNothing);
      expect(find.text("रोपाची उंची निवडा किंवा टाका"), findsNothing);
    });

    testWidgets('3. Seller Category Selection Screen provides back navigation cleanly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      await tester.pumpWidget(
        createTestWidget(
          const SellerCategorySelectionScreen(),
          provider: provider,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((w) => w is PopScope), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
    });

    testWidgets('4. Tapping back button or कॅटेगरी बदला on NurseryDashboardScreen navigates to SellerCategorySelectionScreen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final provider = TreeBazzarProvider();
      provider.loginNurseryOwner(phone: "9822012345", password: "1234");

      await tester.pumpWidget(
        createTestWidget(
          const NurseryDashboardScreen(
            activeCategory: "कोकोपीट उत्पादक",
            activeCategoryId: "cocopeat",
          ),
          provider: provider,
        ),
      );
      await tester.pumpAndSettle();

      // Tap back button in AppBar
      final backButton = find.byTooltip("मागे जा (कॅटेगरी निवडा)");
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Should now show SellerCategorySelectionScreen (the 7 categories)
      expect(find.byType(SellerCategorySelectionScreen), findsOneWidget);
      expect(find.textContaining('विक्रेता श्रेणी निवडा'), findsOneWidget);
    });
  });
}
