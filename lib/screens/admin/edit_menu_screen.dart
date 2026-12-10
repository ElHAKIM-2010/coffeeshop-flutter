import 'package:flutter/material.dart';
import 'package:coffeeshop_flutter/core/theme/app_theme.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class EditMenuScreen extends StatefulWidget {
  final Menu menu;
  const EditMenuScreen({super.key, required this.menu});

  @override
  State<EditMenuScreen> createState() => _EditMenuScreenState();
}

class _EditMenuScreenState extends State<EditMenuScreen> {
  late TextEditingController _name;
  late TextEditingController _desc;
  late TextEditingController _price;
  late TextEditingController _stock;
  late TextEditingController _image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.menu.name);
    _desc = TextEditingController(text: widget.menu.description);
    _price = TextEditingController(text: widget.menu.price.toString());
    _stock = TextEditingController(text: widget.menu.stock.toString());
    _image = TextEditingController(text: widget.menu.image);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _price.text.isEmpty || _stock.text.isEmpty) {
      _snack('Nama, harga, dan stok wajib diisi');
      return;
    }
    setState(() => _saving = true);
    try {
      await MenuService.updateMenu(widget.menu.id, {
        'name': _name.text.trim(),
        'description': _desc.text.trim(),
        'price': num.tryParse(_price.text) ?? widget.menu.price,
        'stock': num.tryParse(_stock.text) ?? widget.menu.stock,
        'image': _image.text.trim(),
        'is_available': widget.menu.isAvailable ? 1 : 0,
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
      appBar: AppBar(title: const Text('Edit Menu'), backgroundColor: primaryDark, foregroundColor: white),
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
          TextField(controller: _image, decoration: const InputDecoration(labelText: 'Nama gambar', prefixIcon: Icon(Icons.image))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: white, strokeWidth: 2)) : const Text('Perbarui Menu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          )),
        ],
      ),
    );
  }
}
