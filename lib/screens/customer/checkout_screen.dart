import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';
import 'package:coffeeshop_flutter/screens/customer/payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _type = 'dine_in';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout'), backgroundColor: primaryDark, foregroundColor: white),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Jenis Pesanan', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ChoiceChip(label: 'Dine In', value: 'dine_in', groupValue: _type, onChanged: (v) => setState(() => _type = v!)),
                    const SizedBox(width: 12),
                    _ChoiceChip(label: 'Takeaway', value: 'takeaway', groupValue: _type, onChanged: (v) => setState(() => _type = v!)),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Ringkasan', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
                const SizedBox(height: 8),
                ...cart.items.map((it) => ListTile(
                  leading: Image.asset('assets/images/${it.menu.image}', width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (img, ex, st) => Container(width: 44, height: 44, color: beige)),
                  title: Text(it.menu.name, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                  subtitle: Text('x${it.quantity}', style: const TextStyle(color: primaryMedium)),
                  trailing: Text('Rp ${it.subtotal.toInt()}', style: const TextStyle(fontWeight: FontWeight.w600, color: primaryDark)),
                )),
                const Divider(),
                ListTile(
                  title: const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, color: black)),
                  trailing: Text('Rp ${cart.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.w700, color: primaryDark, fontSize: 18)),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(onPressed: cart.isEmpty ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(orderType: _type))), child: const Text('Lanjutkan Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;
  const _ChoiceChip({required this.label, required this.value, required this.groupValue, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return FilterChip(
      selected: selected,
      onSelected: (sel) {
        if (sel) onChanged(value);
      },
      label: Text(label, style: TextStyle(color: selected ? white : black, fontWeight: FontWeight.w500)),
      backgroundColor: white,
      selectedColor: primaryDark,
      checkmarkColor: white,
      side: BorderSide(color: selected ? primaryDark : const Color(0xFFCCCCCC)),
    );
  }
}

