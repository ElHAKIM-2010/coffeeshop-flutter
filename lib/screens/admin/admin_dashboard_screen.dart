import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/providers/auth_provider.dart';
import 'package:coffeeshop_flutter/screens/admin/admin_menu_management.dart';
import 'package:coffeeshop_flutter/screens/admin/admin_order_management.dart';
import 'package:coffeeshop_flutter/screens/admin/payment_management.dart';
import 'package:coffeeshop_flutter/screens/admin/customer_management.dart';
import 'package:coffeeshop_flutter/screens/admin/transaction_report.dart';
import 'package:coffeeshop_flutter/screens/admin/admin_profile.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DashboardHome(),
      const AdminMenuManagement(),
      const AdminOrderManagement(),
      const PaymentManagement(),
      const CustomerManagement(),
      const TransactionReport(),
      const AdminProfile(),
    ];
    return Scaffold(
      body: pages[_page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) => setState(() => _page = i),
        backgroundColor: cream,
        indicatorColor: primaryDark,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.coffee_outlined), selectedIcon: Icon(Icons.coffee), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.receipt_outlined), selectedIcon: Icon(Icons.receipt), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.payment_outlined), selectedIcon: Icon(Icons.payment), label: 'Pembayaran'),
          NavigationDestination(icon: Icon(Icons.people_outlined), selectedIcon: Icon(Icons.people), label: 'Pelanggan'),
          NavigationDestination(icon: Icon(Icons.assessment_outlined), selectedIcon: Icon(Icons.assessment), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _DashboardHome extends StatefulWidget {
  const _DashboardHome();

  @override
  State<_DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<_DashboardHome> {
  bool _loading = true;
  String? _error;

  int totalRevenue = 0;
  int totalOrders = 0;
  int totalMenus = 0;
  int totalCustomers = 0;
  List<dynamic> recentOrders = [];
  List<dynamic> sales = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ReportService.getDashboard();
      final d = (data['dashboard'] as Map<String, dynamic>? ?? {});
      totalRevenue = ((d['total_revenue'] ?? 0) as num).toInt();
      totalOrders = (d['total_orders'] ?? 0) as int;
      totalMenus = (d['total_menus'] ?? 0) as int;
      totalCustomers = (d['total_customers'] ?? 0) as int;
      recentOrders = (data['recentOrders'] as List? ?? []);
      sales = (data['sales'] as List? ?? []);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Selamat datang, ${auth.user?.name ?? 'Admin'}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: black)),
          const Text('Kelola CoffeeShop Anda', style: TextStyle(fontSize: 13, color: primaryMedium)),
          const SizedBox(height: 24),
          if (_loading)
            const Center(child: CircularProgressIndicator(color: primaryDark))
          else if (_error != null) ...[
            const SizedBox(height: 8),
            Text('Gagal memuat data: $_error', style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            const SizedBox(height: 12),
            Center(child: ElevatedButton(onPressed: _load, child: const Text('Coba Lagi'))),
          ] else ...[
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Total Pendapatan', value: 'Rp $totalRevenue', color: primaryDark)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(title: 'Total Pesanan', value: '$totalOrders', color: primaryMedium)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Total Menu', value: '$totalMenus', color: primaryDark)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(title: 'Total Pelanggan', value: '$totalCustomers', color: primaryMedium)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Grafik Penjualan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: black)),
            const SizedBox(height: 12),
            if (sales.isEmpty)
              const Padding(padding: EdgeInsets.only(top: 8), child: Text('Belum ada data penjualan', style: TextStyle(color: primaryMedium)))
            else
              ...sales.map((s) {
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
            const Text('Pesanan Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: black)),
            const SizedBox(height: 12),
            if (recentOrders.isEmpty)
              const Padding(padding: EdgeInsets.only(top: 8), child: Text('Belum ada pesanan', style: TextStyle(color: primaryMedium)))
            else
              ...recentOrders.map((o) {
                final total = parseDouble(o['total_price']);
                final name = (o['user_name'] ?? '').toString();
                final number = (o['order_number'] ?? '').toString();
                final status = (o['status'] ?? '').toString();
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt, color: primaryDark),
                    title: Text(number.isEmpty ? '#${o['id']}' : number, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                    subtitle: Text(name, style: const TextStyle(color: primaryMedium)),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('Rp ${total.toInt()}', style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w600)),
                      Chip(label: Text(status, style: const TextStyle(fontSize: 10)), backgroundColor: beige, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, padding: EdgeInsets.zero),
                    ]),
                  ),
                );
              }),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 6)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 13, color: primaryMedium)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
