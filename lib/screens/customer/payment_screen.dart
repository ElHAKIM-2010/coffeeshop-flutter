import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/providers/cart_provider.dart';
import 'package:coffeeshop_flutter/screens/customer/order_history_screen.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  final String orderType;
  const PaymentScreen({super.key, this.orderType = 'dine_in'});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'cash';
  String _ref = '';
  bool _processing = false;

  Future<void> _pay() async {
    if (!mounted) return;
    final cart = context.read<CartProvider>();
    final total = cart.totalPrice.toInt();

    // Simulasi aman: konfirmasi, pesanan + pembayaran dibuat pending, admin konfirmasi
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Text('Bayar Rp $total dengan $_method?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Bayar')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _processing = true);
    try {
      // 1. Buat pesanan
      final order = await OrderService.createOrder(
        items: cart.toApiItems(),
        orderType: widget.orderType,
        notes: '',
      );
      // 2. Buat catatan pembayaran (status pending, admin konfirmasi)
      await PaymentService.createPayment(
        orderId: order.id,
        paymentMethod: _method,
        transactionReference: _ref.isEmpty ? null : _ref,
      );
      cart.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pesanan ${order.orderNumber} dibuat. Menunggu konfirmasi admin.')),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran'), backgroundColor: primaryDark, foregroundColor: white),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Pilih Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
                const SizedBox(height: 12),
                _MethodTile(value: 'cash', label: 'Cash', icon: Icons.money, groupValue: _method, onChanged: (v) => setState(() => _method = v)),
                _MethodTile(value: 'qris', label: 'QRIS', icon: Icons.qr_code, groupValue: _method, onChanged: (v) => setState(() => _method = v)),
                _MethodTile(value: 'bank_transfer', label: 'Transfer Bank', icon: Icons.account_balance_wallet, groupValue: _method, onChanged: (v) => setState(() => _method = v)),
                const SizedBox(height: 24),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Referensi Transaksi (opsional)',
                    prefixIcon: const Icon(Icons.receipt_long),
                    filled: true, fillColor: white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => _ref = v,
                ),
                const SizedBox(height: 20),
                Text('Total: Rp ${cart.totalPrice.toInt()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: primaryDark)),
                const SizedBox(height: 8),
                const Text('Pembayaran akan ditandai menunggu konfirmasi admin.', style: TextStyle(fontSize: 12, color: primaryMedium)),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: (cart.isEmpty || _processing) ? null : _pay,
              child: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: white, strokeWidth: 2))
                  : const Text('Konfirmasi Pesanan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final String groupValue;
  final ValueChanged<String> onChanged;
  const _MethodTile({required this.value, required this.label, required this.icon, required this.groupValue, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return RadioListTile<String>(
      title: Text(label, style: const TextStyle(color: black)),
      secondary: Icon(icon, color: selected ? primaryDark : primaryMedium),
      value: value,
      groupValue: groupValue,
      onChanged: (v) => onChanged(v!),
      activeColor: primaryDark,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
