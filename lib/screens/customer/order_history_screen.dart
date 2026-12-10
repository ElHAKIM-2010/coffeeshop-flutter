import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';
import 'package:coffeeshop_flutter/screens/customer/order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _orders = await OrderService.getMyOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                  const SizedBox(height: 12),
                  Text('Gagal memuat pesanan', style: const TextStyle(color: black)),
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
                ]))
              : _orders.isEmpty
                  ? const Center(child: Text('Belum ada pesanan', style: TextStyle(color: primaryMedium)))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) {
                          final o = _orders[i];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.receipt, color: primaryDark),
                              title: Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                              subtitle: Text(
                                '${o.createdAt.toIso8601String().split('T').first} • Rp ${o.totalPrice.toInt()}',
                                style: const TextStyle(color: primaryMedium),
                              ),
                              trailing: Chip(label: Text(o.status), backgroundColor: beige),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id))),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
