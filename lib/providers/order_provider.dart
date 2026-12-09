import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';

class OrderProvider {
  List<Order> _orders = [];
  bool _loading = false;

  List<Order> get orders => _orders;
  bool get loading => _loading;

  Future<void> loadMine() async {
    _loading = true;
    try {
      _orders = await OrderService.getMyOrders();
    } finally {
      _loading = false;
    }
  }

  Future<void> loadAll() async {
    _loading = true;
    try {
      _orders = await OrderService.getAllOrders();
    } finally {
      _loading = false;
    }
  }
}
