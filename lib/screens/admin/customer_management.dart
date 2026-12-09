import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class CustomerManagement extends StatefulWidget {
  const CustomerManagement({super.key});

  @override
  State<CustomerManagement> createState() => _CustomerManagementState();
}

class _CustomerManagementState extends State<CustomerManagement> {
  List<User> _customers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _customers = await UserService.getCustomers();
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
      appBar: AppBar(title: const Text('Kelola Pelanggan'), backgroundColor: primaryDark, foregroundColor: white),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat pelanggan', style: TextStyle(color: black)),
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
                ]))
              : _customers.isEmpty
                  ? const Center(child: Text('Belum ada pelanggan', style: TextStyle(color: primaryMedium)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _customers.length,
                      itemBuilder: (_, i) {
                        final c = _customers[i];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(backgroundColor: primaryDark, child: const Icon(Icons.person, color: white)),
                            title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                            subtitle: Text(c.email + (c.phone.isNotEmpty ? ' • ${c.phone}' : ''), style: const TextStyle(color: primaryMedium, fontSize: 12)),
                          ),
                        );
                      },
                    ),
    );
  }
}
