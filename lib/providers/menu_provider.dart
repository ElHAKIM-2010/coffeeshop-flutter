import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class MenuProvider extends ChangeNotifier {
  List<Menu> _menus = [];
  List<Category> _categories = [];
  bool _loading = false;
  String? _error;
  int? _selectedCategory;

  List<Menu> get menus => _selectedCategory == null
      ? _menus
      : _menus.where((m) => m.categoryId == _selectedCategory).toList();
  List<Category> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;
  int? get selectedCategory => _selectedCategory;
  bool get isEmpty => _menus.isEmpty;

  Future<void> load({int? categoryId, String? search}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _menus = await MenuService.getMenus(categoryId: categoryId, search: search, availableOnly: true);
      _categories = await MenuService.getCategories();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectCategory(int? id) {
    _selectedCategory = id;
    notifyListeners();
  }

  Future<void> delete(Menu menu) async {
    await MenuService.deleteMenu(menu.id);
    _menus.removeWhere((m) => m.id == menu.id);
    notifyListeners();
  }
}
