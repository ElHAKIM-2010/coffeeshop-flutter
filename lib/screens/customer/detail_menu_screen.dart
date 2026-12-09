import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';

class DetailMenuScreen extends StatefulWidget {
  final Menu menu;
  const DetailMenuScreen({super.key, required this.menu});

  @override
  State<DetailMenuScreen> createState() => _DetailMenuScreenState();
}

class _DetailMenuScreenState extends State<DetailMenuScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menu.name), backgroundColor: primaryDark, foregroundColor: white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/images/${widget.menu.image}', height: 220, width: double.infinity, fit: BoxFit.cover, errorBuilder: (img, ex, st) => Container(height: 220, color: beige))),
            const SizedBox(height: 16),
            Text(widget.menu.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: black)),
            const SizedBox(height: 8),
            Text(widget.menu.description, style: const TextStyle(fontSize: 14, color: primaryMedium)),
            const SizedBox(height: 16),
            Row(children: [
              const Text('Harga', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
              const Spacer(),
              Text('Rp ${widget.menu.price.toInt()}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: primaryDark)),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
              const Spacer(),
              Container(
                width: 120, height: 48,
                decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(12), border: Border.all(color: primaryDark)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(icon: const Icon(Icons.remove, color: primaryDark), onPressed: _qty > 1 ? () => setState(() => _qty--) : null),
                    Text('$_qty', style: const TextStyle(fontWeight: FontWeight.w700, color: black)),
                    IconButton(icon: const Icon(Icons.add, color: primaryDark), onPressed: () => setState(() => _qty++)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () {
                  context.read<CartProvider>().add(widget.menu, _qty);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.menu.name} x$_qty ditambahkan ke keranjang')));
                  Navigator.pop(context);
                },
                child: const Text('Tambah ke Keranjang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

