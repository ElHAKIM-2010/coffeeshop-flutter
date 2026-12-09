import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';
import 'package:coffeeshop_flutter/screens/admin/add_menu_screen.dart';
import 'package:coffeeshop_flutter/screens/admin/edit_menu_screen.dart';

class AdminMenuManagement extends StatefulWidget {
  const AdminMenuManagement({super.key});

  @override
  State<AdminMenuManagement> createState() => _AdminMenuManagementState();
}

class _AdminMenuManagementState extends State<AdminMenuManagement> {
  List<Menu> _menus = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _menus = await MenuService.getMenus();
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

  Future<void> _add() async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AddMenuScreen()));
    if (changed == true) await _refresh();
  }

  Future<void> _edit(Menu m) async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => EditMenuScreen(menu: m)));
    if (changed == true) await _refresh();
  }

  Future<void> _delete(Menu m) async {
    try {
      await MenuService.deleteMenu(m.id);
      _menus.removeWhere((x) => x.id == m.id);
      if (mounted) setState(() {});
    } catch (e) {
      _snack(e.toString());
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Menu'), backgroundColor: primaryDark, foregroundColor: white),
      floatingActionButton: FloatingActionButton(backgroundColor: primaryDark, onPressed: _add, child: const Icon(Icons.add, color: white)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: primaryDark))
          : _error != null
              ? _errorBox(_error!, _refresh)
              : _menus.isEmpty
                  ? const Center(child: Text('Belum ada menu', style: TextStyle(color: primaryMedium)))
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _menus.length,
                        itemBuilder: (_, i) {
                          final m = _menus[i];
                          return Card(
                            child: ListTile(
                              leading: Image.asset('assets/images/${m.image}', width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (img, ex, st) => Container(width: 56, height: 56, color: beige)),
                              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                              subtitle: Text('Stok: ${m.stock} • Rp ${m.price.toInt()}${m.isAvailable ? '' : ' • nonaktif'}', style: const TextStyle(color: primaryMedium)),
                              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(icon: const Icon(Icons.edit, color: primaryDark), onPressed: () => _edit(m)),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _delete(m)),
                              ]),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  Widget _errorBox(String msg, Future<void> Function() retry) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
      const SizedBox(height: 12),
      const Text('Gagal memuat menu', style: TextStyle(color: black)),
      const SizedBox(height: 4),
      Text(msg, style: const TextStyle(color: primaryMedium, fontSize: 12)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: retry, child: const Text('Coba Lagi')),
    ]));
  }
}
