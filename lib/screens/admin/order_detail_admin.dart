import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class OrderDetailAdmin extends StatefulWidget {
  final int orderId;
  const OrderDetailAdmin({super.key, required this.orderId});

  @override
  State<OrderDetailAdmin> createState() => _OrderDetailAdminState();
}

class _OrderDetailAdminState extends State<OrderDetailAdmin> {
  Order? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _order = await OrderService.getOrderById(widget.orderId);
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _order == null
              ? const Center(child: Text('Pesanan tidak ditemukan', style: TextStyle(color: primaryMedium)))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Nomor Pesanan', style: TextStyle(color: primaryMedium, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(_order!.orderNumber, style: const TextStyle(fontWeight: FontWeight.w700, color: black, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Jenis: ${_order!.orderType} • Status: ${_order!.status}', style: const TextStyle(color: primaryMedium)),
                    const SizedBox(height: 16),
                    const Text('Produk', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
                    const SizedBox(height: 8),
                    ..._order!.items.map((it) => ListTile(
                      leading: const Icon(Icons.coffee, color: primaryDark),
                      title: Text('Menu #${it.menuId}', style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                      subtitle: Text('x${it.quantity}', style: const TextStyle(color: primaryMedium)),
                      trailing: Text('Rp ${it.subtotal.toInt()}', style: const TextStyle(color: primaryDark)),
                    )),
                    const Divider(),
                    ListTile(
                      title: const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, color: black)),
                      trailing: Text('Rp ${_order!.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.w700, color: primaryDark, fontSize: 18)),
                    ),
                  ],
                ),
    );
  }
}
