import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class TransactionReport extends StatefulWidget {
  const TransactionReport({super.key});

  @override
  State<TransactionReport> createState() => _TransactionReportState();
}

class _TransactionReportState extends State<TransactionReport> {
  List<dynamic> _sales = [];
  List<dynamic> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _sales = await ReportService.getSales(days: 30);
      _transactions = await ReportService.getTransactions();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Transaksi'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat laporan', style: TextStyle(color: black)),
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
                ]))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text('Grafik Penjualan (30 hari)', style: TextStyle(fontWeight: FontWeight.w700, color: black, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (_sales.isEmpty) const Center(child: Text('Belum ada data penjualan', style: TextStyle(color: primaryMedium)))
                    else ..._sales.map((s) {
                      final total = parseDouble(s['total']);
                      final count = s['count'] ?? 0;
                      final date = (s['date'] ?? '').toString();
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(12)),
                        child: Row(children: [
                          Expanded(child: Text(date, style: const TextStyle(color: black))),
                          Text('$count trx', style: const TextStyle(color: primaryMedium, fontSize: 12)),
                          const SizedBox(width: 12),
                          Text('Rp ${total.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
                        ]),
                      );
                    }),
                    const SizedBox(height: 24),
                    const Text('Semua Transaksi', style: TextStyle(fontWeight: FontWeight.w700, color: black, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (_transactions.isEmpty) const Center(child: Text('Belum ada transaksi', style: TextStyle(color: primaryMedium)))
                    else ..._transactions.take(50).map((t) {
                      final status = (t['payment_status'] ?? '').toString();
                      final amount = parseDouble(t['amount']);
                      final orderNumber = (t['order_number'] ?? '').toString();
                      final method = (t['payment_method'] ?? '').toString();
                      return ListTile(
                        leading: const Icon(Icons.receipt, color: primaryDark),
                        title: Text(orderNumber.isEmpty ? '#${t['id']}' : orderNumber, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                        subtitle: Text(method, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('Rp ${amount.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
                          Chip(label: Text(status, style: const TextStyle(fontSize: 10)), backgroundColor: status == 'paid' ? const Color(0xFFE8F5E9) : beige, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, padding: EdgeInsets.zero),
                        ]),
                      );
                    }),
                  ],
                ),
    );
  }
}
