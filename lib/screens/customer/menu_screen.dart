import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';
import 'package:coffeeshop_flutter/providers/menu_provider.dart';
import 'package:coffeeshop_flutter/screens/customer/detail_menu_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _query = '';

  Future<void> _onSearch(String q) async {
    setState(() => _query = q);
    await context.read<MenuProvider>().load(search: q);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu'), backgroundColor: primaryDark, foregroundColor: white),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari kopi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _onSearch(''))
                    : null,
                filled: true,
                fillColor: white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
              onChanged: _onSearch,
            ),
          ),
          Expanded(
            child: Consumer3<AuthProvider, CartProvider, MenuProvider>(
              builder: (context, auth, cart, menus, child) {
                if (menus.loading) {
                  return const Center(child: CircularProgressIndicator(color: primaryDark));
                }
                if (menus.error != null) {
                  return Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                      const SizedBox(height: 12),
                      Text('Gagal memuat menu', style: const TextStyle(color: black)),
                      const SizedBox(height: 4),
                      Text(menus.error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => menus.load(), child: const Text('Coba Lagi')),
                    ]),
                  );
                }
                if (menus.isEmpty) {
                  return const Center(child: Text('Belum ada menu', style: TextStyle(color: primaryMedium)));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.8, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  itemCount: menus.menus.length,
                  itemBuilder: (_, i) {
                    final m = menus.menus[i];
                    final inCart = cart.contains(m);
                    return _MenuCard(
                      menu: m,
                      inCart: inCart,
                      onAdd: () => cart.add(m),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailMenuScreen(menu: m))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final Menu menu;
  final bool inCart;
  final VoidCallback onAdd;
  final VoidCallback onTap;
  const _MenuCard({required this.menu, required this.inCart, required this.onAdd, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 6)]),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                'assets/images/${menu.image}',
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (img, ex, st) => Container(height: 100, color: beige),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(menu.name, style: const TextStyle(fontWeight: FontWeight.w700, color: black), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('Rp ${menu.price.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, height: 36, child: ElevatedButton(onPressed: onAdd, child: Text(inCart ? 'Tambah Lagi' : 'Tambah', style: const TextStyle(fontSize: 12)))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
