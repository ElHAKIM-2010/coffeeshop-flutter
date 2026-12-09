import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class PaymentManagement extends StatefulWidget {
  const PaymentManagement({super.key});

  @override
  State<PaymentManagement> createState() => _PaymentManagementState();
}

class _PaymentManagementState extends State<PaymentManagement> {
  List<Payment> _payments = [];
  bool _loading = true;
  String? _error;

  static const statuses = ['pending', 'paid', 'failed', 'refunded'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _payments = await PaymentService.getPayments();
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

  Future<void> _updateStatus(Payment p, String status) async {
    try {
      await PaymentService.updatePaymentStatus(p.id, status);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pembayaran'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat pembayaran', style: TextStyle(color: black)),
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _refresh, child: const Text('Coba Lagi')),
                ]))
              : _payments.isEmpty
                  ? const Center(child: Text('Belum ada pembayaran', style: TextStyle(color: primaryMedium)))
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _payments.length,
                        itemBuilder: (_, i) {
                          final p = _payments[i];
                          return Card(
                            child: ListTile(
                              leading: Icon(p.paymentMethod == 'qris' ? Icons.qr_code : p.paymentMethod == 'bank_transfer' ? Icons.account_balance_wallet : Icons.money, color: primaryDark),
                              title: Text('Order #${p.orderId} • Rp ${p.amount.toInt()}', style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                              subtitle: Text('${p.paymentMethod}${p.transactionReference != null && p.transactionReference!.isNotEmpty ? ' • ${p.transactionReference}' : ''}', style: const TextStyle(color: primaryMedium, fontSize: 12)),
                              trailing: DropdownButton<String>(
                                value: p.paymentStatus,
                                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                                onChanged: (v) { if (v != null) _updateStatus(p, v); },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
