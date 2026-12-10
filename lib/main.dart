import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';
import 'package:coffeeshop_flutter/providers/menu_provider.dart';
import 'package:coffeeshop_flutter/providers/order_provider.dart';
import 'package:coffeeshop_flutter/screens/auth/splash_screen.dart';
import 'package:coffeeshop_flutter/screens/auth/login_screen.dart';
import 'package:coffeeshop_flutter/screens/auth/register_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/home_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/checkout_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/payment_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/order_history_screen.dart';
import 'package:coffeeshop_flutter/screens/admin/admin_dashboard_screen.dart';

void main() {
  runApp(const CoffeeShopApp());
}

class CoffeeShopApp extends StatelessWidget {
  const CoffeeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()..initSession()),
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
        ChangeNotifierProvider<MenuProvider>(create: (_) => MenuProvider()..load()),
        ChangeNotifierProvider<OrderProvider>(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'CoffeeShop',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const SplashScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/customer/home': (_) => const CustomerHomeScreen(),
          '/admin/dashboard': (_) => const AdminDashboardScreen(),
          '/customer/checkout': (_) => const CheckoutScreen(),
          '/customer/payment': (_) => const PaymentScreen(),
          '/customer/order-history': (_) => const OrderHistoryScreen(),
        },
      ),
    );
  }
}
