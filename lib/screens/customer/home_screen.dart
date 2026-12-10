import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/providers/menu_provider.dart';
import 'package:coffeeshop_flutter/screens/customer/menu_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/cart_screen.dart';
import 'package:coffeeshop_flutter/screens/customer/profile_screen.dart';
import 'package:coffeeshop_flutter/widgets/menu_image.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeBody(),
      const MenuScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: pages[_page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) => setState(() => _page = i),
        backgroundColor: cream,
        indicatorColor: primaryDark,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.coffee_outlined), selectedIcon: Icon(Icons.coffee), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Keranjang'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  @override
  Widget build(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menus, child) {
        if (menus.loading) {
          return const Center(child: CircularProgressIndicator(color: primaryDark));
        }
        if (menus.error != null) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
              const SizedBox(height: 12),
              Text('Gagal memuat beranda', style: const TextStyle(color: black)),
              const SizedBox(height: 4),
              Text(menus.error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => menus.load(), child: const Text('Coba Lagi')),
            ]),
          );
        }
        final popular = menus.menus.take(4).toList();
        final categories = menus.categories;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text('Good Morning!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: black)),
              const Text('Nikmati kopi terbaik hari ini', style: TextStyle(fontSize: 13, color: primaryMedium)),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: primaryDark, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Promo Spesial', style: TextStyle(color: beige, fontSize: 14, fontWeight: FontWeight.w500)),
                    SizedBox(height: 8),
                    Text('Diskon 10%', style: TextStyle(color: white, fontSize: 22, fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    Text('untuk semua menu kopi', style: TextStyle(color: beige, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Menu Populer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: black)),
              const SizedBox(height: 12),
              SizedBox(
                height: 240,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: popular.isEmpty
                      ? []
                      : List.generate(popular.length * 2 - 1, (i) {
                          if (i.isOdd) return const SizedBox(width: 12);
                          return _ProductCard(menu: popular[i ~/ 2]);
                        }),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kategori', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: black)),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuScreen())),
                    child: const Text('Lihat Semua', style: TextStyle(color: primaryDark)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _CategoryChip(name: 'Semua', onTap: () => menus.selectCategory(null)),
                    ...categories.map((c) => _CategoryChip(name: c.name, onTap: () => menus.selectCategory(c.id))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(child: OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuScreen())),
                icon: const Icon(Icons.explore, color: primaryDark),
                label: const Text('Lihat Semua Menu', style: TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
              )),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Menu menu;
  const _ProductCard({required this.menu});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(18)), child: MenuImage(image: menu.image, height: 120, width: double.infinity)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu.name, style: const TextStyle(fontWeight: FontWeight.w700, color: black)),
                const SizedBox(height: 4),
                Text('Rp ${menu.price.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _CategoryChip({required this.name, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(label: Text(name, style: const TextStyle(color: black, fontSize: 12)), backgroundColor: white, side: const BorderSide(color: primaryDark)),
    );
  }
}
