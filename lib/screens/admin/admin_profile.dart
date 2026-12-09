import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/screens/auth/login_screen.dart';

class AdminProfile extends StatelessWidget {
  const AdminProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Admin'), backgroundColor: primaryDark, foregroundColor: white),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                CircleAvatar(radius: 40, backgroundColor: primaryDark, child: const Icon(Icons.admin_panel_settings, size: 48, color: white)),
                const SizedBox(height: 12),
                Text(auth.user?.name ?? 'Admin', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: black)),
                const SizedBox(height: 4),
                Text(auth.user?.email ?? '', style: const TextStyle(color: primaryMedium, fontSize: 13)),
                const SizedBox(height: 4),
                Text('Role: Admin', style: const TextStyle(color: black, fontSize: 13)),
              ],
            ),
          ),
          const Divider(),
          const Divider(),
          ListTile(leading: const Icon(Icons.logout, color: Colors.redAccent), title: const Text('Keluar', style: TextStyle(color: Colors.redAccent)), onTap: () async {
            await auth.logout();
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
          }),
        ],
      ),
    );
  }
}
