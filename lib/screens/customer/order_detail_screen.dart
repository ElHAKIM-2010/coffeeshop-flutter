import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _order = await OrderService.getOrderById(widget.orderId);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                    const SizedBox(height: 12),
                    Text('Gagal memuat detail pesanan', style: const TextStyle(color: black)),
                    const SizedBox(height: 4),
                    Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
                  ]),
                )
              : _buildBody(_order!),
    );
  }

  Widget _buildBody(Order o) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Nomor Pesanan', style: TextStyle(color: primaryMedium, fontSize: 12)),
        const SizedBox(height: 4),
        Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w700, color: black, fontSize: 18)),
        const SizedBox(height: 8),
        Text('Tipe: ${o.orderType == "dine_in" ? "Dine In" : "Takeaway"}', style: const TextStyle(color: primaryMedium)),
        Text('Tanggal: ${o.createdAt.toIso8601String().split('T').first}', style: const TextStyle(color: primaryMedium)),
        if (o.notes != null && o.notes!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Catatan: ${o.notes}', style: const TextStyle(color: primaryMedium)),
        ],
        const SizedBox(height: 16),
        const Text('Produk', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
        const SizedBox(height: 8),
        if (o.items.isEmpty)
          const Text('Tidak ada item', style: TextStyle(color: primaryMedium))
        else
          ...o.items.map((it) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: beige, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.coffee, color: primaryDark)),
                title: Text('Menu #${it.menuId}', style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                subtitle: Text('x${it.quantity} @ Rp ${it.price.toInt()}', style: const TextStyle(color: primaryMedium)),
                trailing: Text('Rp ${it.subtotal.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
              )),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, color: black)),
          trailing: Text('Rp ${o.totalPrice.toInt()}', style: const TextStyle(fontWeight: FontWeight.w700, color: primaryDark, fontSize: 18)),
        ),
        const SizedBox(height: 24),
        const Text('Status', style: TextStyle(fontWeight: FontWeight.w600, color: black)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: primaryDark, borderRadius: BorderRadius.circular(12)),
          child: Text(_statusLabel(o.status), style: const TextStyle(color: white, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  String _statusLabel(String s) {
    const map = {
      'pending': 'Menunggu Konfirmasi',
      'confirmed': 'Dikonfirmasi',
      'preparing': 'Sedang Diproses',
      'ready': 'Siap Diambil',
      'completed': 'Selesai',
      'cancelled': 'Dibatalkan',
    };
    return map[s] ?? s;
  }
}
