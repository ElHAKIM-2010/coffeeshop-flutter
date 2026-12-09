import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/screens/customer/detail_menu_screen.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _q = '';
  List<Menu> _result = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    setState(() {
      _q = q;
      _loading = true;
      _error = null;
    });
    try {
      _result = await MenuService.getMenus(search: q.isNotEmpty ? q : null);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Menu'), backgroundColor: primaryDark, foregroundColor: white),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Cari kopi atau makanan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _q.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                        _controller.clear();
                        _search('');
                      })
                    : null,
                filled: true,
                fillColor: white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _q = v),
              onSubmitted: (v) => _search(v),
            ),
          ),
          if (_error != null)
            Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.cloud_off, size: 48, color: primaryMedium),
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: primaryMedium, fontSize: 13)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => _search(_q), child: const Text('Coba Lagi')),
              ]),
            )
          else
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: primaryDark))
                  : _result.isEmpty
                      ? const Center(child: Text('Tidak ditemukan', style: TextStyle(color: primaryMedium)))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _result.length,
                          itemBuilder: (_, i) {
                            final m = _result[i];
                            return ListTile(
                              leading: Image.asset('assets/images/${m.image}', width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (img, ex, st) => Container(width: 56, height: 56, color: beige)),
                              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, color: black)),
                              subtitle: Text('Rp ${m.price.toInt()}', style: const TextStyle(color: primaryDark)),
                              trailing: const Icon(Icons.chevron_right, color: primaryMedium),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailMenuScreen(menu: m))),
                            );
                          },
                        ),
            ),
        ],
      ),
    );
  }
}
