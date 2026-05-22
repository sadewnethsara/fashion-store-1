import 'package:flutter/material.dart';
import 'package:nkz_fashion/controllers/auth_controller.dart';
import 'package:nkz_fashion/controllers/cart_controller.dart';
import 'package:nkz_fashion/controllers/order_controller.dart';
import 'package:nkz_fashion/controllers/product_controller.dart';
import 'package:nkz_fashion/controllers/user_controller.dart';
import 'package:nkz_fashion/controllers/wishlist_controller.dart';
import 'package:nkz_fashion/core/theme.dart';
import 'package:nkz_fashion/core/theme_controller.dart';
import 'package:nkz_fashion/models/user_model.dart';
import 'package:nkz_fashion/views/admin/admin_navigation.dart';
import 'package:nkz_fashion/views/auth/login_screen.dart';
import 'package:nkz_fashion/views/main_navigation.dart';
import 'package:provider/provider.dart';

/// Test harness that mirrors [MyApp] routing without Firebase initialization.
class TestFashionApp extends StatelessWidget {
  final AuthController authController;
  final ProductController? productController;

  const TestFashionApp({
    super.key,
    required this.authController,
    this.productController,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authController),
        ChangeNotifierProvider(
          create: (_) => productController ?? ProductController(syncFromFirestore: false),
        ),
        ChangeNotifierProvider(create: (_) => CartController()),
        ChangeNotifierProvider(create: (_) => OrderController()),
        ChangeNotifierProvider(create: (_) => UserController()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => WishlistController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.themeMode,
            home: _TestRootRouter(authController: authController),
          );
        },
      ),
    );
  }
}

class _TestRootRouter extends StatelessWidget {
  final AuthController authController;

  const _TestRootRouter({required this.authController});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (context, _) {
        if (authController.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!authController.isAuthenticated) {
          return const LoginScreen();
        }
        if (authController.isAdmin) {
          return const AdminNavigation();
        }
        return const MainNavigation();
      },
    );
  }
}

/// Auth controller preset for widget tests (no Firebase listeners).
AuthController unauthenticatedAuth() => AuthController(listenToAuth: false);

AuthController adminAuth() {
  final controller = AuthController(listenToAuth: false);
  controller.setTestUser(
    UserModel(
      id: 'admin-1',
      name: 'Admin User',
      email: 'nismal@admin.com',
      address: '',
      phone: '',
      isAdmin: true,
    ),
  );
  return controller;
}
