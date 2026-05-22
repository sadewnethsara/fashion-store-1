import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/views/admin/admin_dashboard_screen.dart';
import 'package:provider/provider.dart';

import 'package:nkz_fashion/controllers/order_controller.dart';
import 'package:nkz_fashion/controllers/product_controller.dart';

import 'helpers/test_app.dart';

void main() {
  group('App routing', () {
    testWidgets('shows login screen when not authenticated', (tester) async {
      await tester.pumpWidget(TestFashionApp(authController: unauthenticatedAuth()));
      await tester.pump();

      expect(find.text('Fashion'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('Sign up'), findsOneWidget);
    });

    testWidgets('shows admin panel for admin user', (tester) async {
      await tester.pumpWidget(TestFashionApp(authController: adminAuth()));
      await tester.pump();

      expect(find.text('Admin Panel'), findsOneWidget);
      expect(find.text('Welcome, Admin'), findsOneWidget);
    });
  });

  group('AdminDashboardScreen', () {
    testWidgets('displays product and order counts', (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProductController(syncFromFirestore: false)),
            ChangeNotifierProvider(create: (_) => OrderController()),
          ],
          child: const MaterialApp(home: AdminDashboardScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('Welcome, Admin'), findsOneWidget);
      expect(find.text('Products'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
    });
  });
}
