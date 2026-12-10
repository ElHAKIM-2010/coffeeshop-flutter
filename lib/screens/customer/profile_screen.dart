import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/screens/auth/login_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.refreshProfile();
    } catch (_) {
      // Sesi/token tidak valid -> kembali ke login
      if (!mounted) return;
      await auth.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      return;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _editProfile() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final nameC = TextEditingController(text: user?.name ?? '');
    final phoneC = TextEditingController(text: user?.phone ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Nama')),
            const SizedBox(height: 12),
            TextField(controller: phoneC, decoration: const InputDecoration(labelText: 'Nomor Telepon')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await auth.updateProfile(name: nameC.text.trim(), phone: phoneC.text.trim());
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : ListView(
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(radius: 40, backgroundColor: primaryDark, child: const Icon(Icons.person, size: 48, color: white)),
                      const SizedBox(height: 12),
                      Text(auth.user?.name ?? 'Customer', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: black)),
                      const SizedBox(height: 4),
                      Text(auth.user?.email ?? '', style: const TextStyle(color: primaryMedium, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('Role: ${auth.user?.role ?? ''}', style: const TextStyle(color: black, fontSize: 13)),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.edit, color: primaryDark),
                  title: const Text('Edit Profil'),
                  trailing: const Icon(Icons.chevron_right, color: primaryMedium),
                  onTap: _editProfile,
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_outlined, color: primaryDark),
                  title: const Text('Riwayat Pesanan'),
                  trailing: const Icon(Icons.chevron_right, color: primaryMedium),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Keluar', style: TextStyle(color: Colors.redAccent)),
                  onTap: () async {
                    await auth.logout();
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                  },
                ),
              ],
            ),
    );
  }
}
