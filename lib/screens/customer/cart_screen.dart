import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang'), backgroundColor: primaryDark, foregroundColor: white),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.isEmpty) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.shopping_cart_outlined, size: 64, color: beige),
                const SizedBox(height: 12),
                const Text('Keranjang kosong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: black)),
                const SizedBox(height: 8),
                const Text('Tambah produk dari menu', style: TextStyle(fontSize: 13, color: primaryMedium)),
              ]),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final it = cart.items[i];
                    return Card(
                      child: ListTile(
                        leading: Image.asset(
                          'assets/images/${it.menu.image}',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (img, ex, st) => Container(width: 56, height: 56, color: beige),
                        ),
                        title: Text(it.menu.name, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                        subtitle: Text('Rp ${it.menu.price.toInt()} x ${it.quantity}', style: const TextStyle(color: primaryMedium)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.remove, color: primaryDark), onPressed: () => cart.decrement(it.menu)),
                            Text('${it.quantity}', style: const TextStyle(fontWeight: FontWeight.w700, color: black)),
                            IconButton(icon: const Icon(Icons.add, color: primaryDark), onPressed: () => cart.increment(it.menu)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: white, boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 8)]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Total', style: TextStyle(fontSize: 16, color: black)),
                      Text('Rp ${cart.totalPrice.toInt()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: primaryDark)),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/customer/checkout'),
                        child: const Text('Checkout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
