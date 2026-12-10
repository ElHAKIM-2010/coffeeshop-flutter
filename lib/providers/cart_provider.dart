import 'package:flutter/foundation.dart';
import 'package:coffeeshop_flutter/models/models.dart';

class CartItem {
  final Menu menu;
  int quantity;
  CartItem({required this.menu, this.quantity = 1});

  double get subtotal => menu.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get totalItems => _items.fold(0, (sum, it) => sum + it.quantity);
  double get totalPrice => _items.fold(0, (sum, it) => sum + it.subtotal);
  bool get isEmpty => _items.isEmpty;

  bool contains(Menu menu) => _items.any((it) => it.menu.id == menu.id);

  void add(Menu menu, [int qty = 1]) {
    final existing = _items.firstWhereOrNull((it) => it.menu.id == menu.id);
    if (existing != null) {
      existing.quantity += qty;
    } else {
      _items.add(CartItem(menu: menu, quantity: qty));
    }
    notifyListeners();
  }

  void increment(Menu menu) {
    final it = _items.firstWhereOrNull((e) => e.menu.id == menu.id);
    if (it != null) it.quantity++;
    notifyListeners();
  }

  void decrement(Menu menu) {
    final it = _items.firstWhereOrNull((e) => e.menu.id == menu.id);
    if (it == null) return;
    if (it.quantity <= 1) {
      _items.removeWhere((i) => i.menu.id == menu.id);
    } else {
      it.quantity--;
    }
    notifyListeners();
  }

  void remove(Menu menu) {
    _items.removeWhere((it) => it.menu.id == menu.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  List<Map<String, dynamic>> toApiItems() => _items
      .map((it) => {
            'menu_id': it.menu.id,
            'quantity': it.quantity,
            'price': it.menu.price,
            'subtotal': it.subtotal,
          })
      .toList();
}

extension FirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
