import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class AddMenuScreen extends StatefulWidget {
  const AddMenuScreen({super.key});

  @override
  State<AddMenuScreen> createState() => _AddMenuScreenState();
}

class _AddMenuScreenState extends State<AddMenuScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _image = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _price.text.isEmpty || _stock.text.isEmpty) {
      _snack('Nama, harga, dan stok wajib diisi');
      return;
    }
    setState(() => _saving = true);
    try {
      await MenuService.createMenu({
        'name': _name.text.trim(),
        'description': _desc.text.trim(),
        'price': num.tryParse(_price.text) ?? 0,
        'stock': num.tryParse(_stock.text) ?? 0,
        'image': _image.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Menu'), backgroundColor: primaryDark, foregroundColor: white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama Menu', prefixIcon: Icon(Icons.coffee))),
          const SizedBox(height: 12),
          TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Deskripsi', prefixIcon: Icon(Icons.description))),
          const SizedBox(height: 12),
          TextField(controller: _price, decoration: const InputDecoration(labelText: 'Harga', prefixIcon: Icon(Icons.attach_money)), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _stock, decoration: const InputDecoration(labelText: 'Stok', prefixIcon: Icon(Icons.inventory)), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _image, decoration: const InputDecoration(labelText: 'Nama gambar (opsional)', prefixIcon: Icon(Icons.image))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: white, strokeWidth: 2)) : const Text('Simpan Menu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          )),
        ],
      ),
    );
  }
}
