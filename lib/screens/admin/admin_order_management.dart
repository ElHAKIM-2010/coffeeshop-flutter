import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';
import 'package:coffeeshop_flutter/screens/admin/order_detail_admin.dart';

class AdminOrderManagement extends StatefulWidget {
  const AdminOrderManagement({super.key});

  @override
  State<AdminOrderManagement> createState() => _AdminOrderManagementState();
}

class _AdminOrderManagementState extends State<AdminOrderManagement> {
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;

  static const statuses = ['pending', 'confirmed', 'preparing', 'ready', 'completed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _orders = await OrderService.getAllOrders();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await _load();
  }

  Future<void> _updateStatus(Order order, String status) async {
    try {
      await OrderService.updateOrderStatus(order.id, status);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pesanan'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat pesanan', style: TextStyle(color: black)),
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _refresh, child: const Text('Coba Lagi')),
                ]))
              : _orders.isEmpty
                  ? const Center(child: Text('Belum ada pesanan', style: TextStyle(color: primaryMedium)))
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) {
                          final o = _orders[i];
                          return Card(
                            child: ListTile(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailAdmin(orderId: o.id))),
                              leading: const Icon(Icons.receipt, color: primaryDark),
                              title: Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                              subtitle: Text('Rp ${o.totalPrice.toInt()} • ${o.orderType}', style: const TextStyle(color: primaryMedium)),
                              trailing: DropdownButton<String>(
                                value: o.status,
                                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                                onChanged: (v) { if (v != null) _updateStatus(o, v); },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
