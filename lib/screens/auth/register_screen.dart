import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _phone = TextEditingController();
  bool _obscure = true;

  Future<void> _register() async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _pass.text.trim(),
        phone: _phone.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Register berhasil')));
      Navigator.pushReplacementNamed(
        context,
        auth.isAdmin() ? '/admin/dashboard' : '/customer/home',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_add, size: 72, color: primaryDark),
                const SizedBox(height: 24),
                const Text('Buat Akun', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: black)),
                const SizedBox(height: 8),
                const Text('Bergabunglah dengan CoffeeShop', style: TextStyle(fontSize: 14, color: primaryMedium)),
                const SizedBox(height: 32),
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 16),
                TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))),
                const SizedBox(height: 16),
                TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined))),
                const SizedBox(height: 16),
                TextField(controller: _pass, obscureText: _obscure, decoration: InputDecoration(
                  labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)),
                )),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _register, child: const Text('Daftar'))),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Sudah punya akun? ', style: TextStyle(color: black)),
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Masuk', style: TextStyle(color: primaryDark, fontWeight: FontWeight.w600))),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
