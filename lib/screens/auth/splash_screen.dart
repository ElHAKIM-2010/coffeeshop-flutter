import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/screens/auth/login_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/home_screen.dart';
import 'package:coffeeshop_flutter/screens/admin/admin_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(const Duration(seconds: 2));
    final auth = context.read<AuthProvider>();
    if (!mounted) return;
    if (auth.isLoggedIn()) {
      Navigator.pushReplacementNamed(
        context,
        auth.isAdmin() ? '/admin/dashboard' : '/customer/home',
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.coffee, size: 80, color: cream),
            const SizedBox(height: 16),
            const Text('CoffeeShop', style: TextStyle(color: white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 8),
            const Text('Premium Coffee Experience', style: TextStyle(color: beige, fontSize: 14)),
            const SizedBox(height: 40),
            const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: cream, strokeWidth: 3)),
          ],
        ),
      ),
    );
  }
}
