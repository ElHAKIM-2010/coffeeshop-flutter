import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:coffeeshop_flutter/core/config/api.dart';
import 'package:coffeeshop_flutter/models/models.dart' as m;
import 'package:coffeeshop_flutter/services/storage_service.dart';

class ApiService {
  static String get baseUrl => ApiConfig.baseUrlForPlatform;

  static Future<String?> _token() async {
    final prefs = await StorageService.getToken();
    return prefs;
  }

  static Future<Map<String, String>> authHeaders() async {
    final token = await _token();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> get(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = auth ? await authHeaders() : {'Content-Type': 'application/json', 'Accept': 'application/json'};
    return http.get(uri, headers: headers);
  }

  static Future<http.Response> post(String path, dynamic body, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = auth ? await authHeaders() : {'Content-Type': 'application/json', 'Accept': 'application/json'};
    return http.post(uri, headers: headers, body: jsonEncode(body));
  }

  static Future<http.Response> put(String path, dynamic body, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = auth ? await authHeaders() : {'Content-Type': 'application/json', 'Accept': 'application/json'};
    return http.put(uri, headers: headers, body: jsonEncode(body));
  }

  static Future<http.Response> delete(String path, {bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = auth ? await authHeaders() : {'Content-Type': 'application/json', 'Accept': 'application/json'};
    return http.delete(uri, headers: headers);
  }
}

Map<String, dynamic> _decode(http.Response res) {
  final body = jsonDecode(res.body) as Map<String, dynamic>;
  if (res.statusCode >= 200 && res.statusCode < 300) return body;
  throw Exception(body['message'] ?? 'Request failed');
}

// ---------- Auth ----------
class AuthService {
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final res = await ApiService.post('/auth/register', {
      'name': name, 'email': email, 'password': password, 'phone': phone,
    });
    return _decode(res);
  }

  static Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final res = await ApiService.post('/auth/login', {'email': email, 'password': password});
    return _decode(res);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final res = await ApiService.get('/auth/profile', auth: true);
    return _decode(res);
  }
}

// ---------- Menu ----------
class MenuService {
  static Future<List<m.Menu>> getMenus({int? categoryId, String? search, bool availableOnly = false}) async {
    final params = <String, String>{};
    if (categoryId != null) params['categoryId'] = categoryId.toString();
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (availableOnly) params['available'] = 'true';
    final query = params.isEmpty ? '' : '?' + params.entries.map((e) => '${e.key}=${e.value}').join('&');
    final res = await ApiService.get('/menus$query');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.Menu.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<m.Menu> getMenuById(int id) async {
    final res = await ApiService.get('/menus/$id');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return m.Menu.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> createMenu(Map<String, dynamic> data) async {
    final res = await ApiService.post('/menus', data, auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal membuat menu');
  }

  static Future<void> updateMenu(int id, Map<String, dynamic> data) async {
    final res = await ApiService.put('/menus/$id', data, auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal mengupdate menu');
  }

  static Future<void> deleteMenu(int id) async {
    final res = await ApiService.delete('/menus/$id', auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal menghapus menu');
  }

  static Future<List<m.Category>> getCategories() async {
    final res = await ApiService.get('/categories');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.Category.fromJson(e as Map<String, dynamic>)).toList();
  }
}

// ---------- Order ----------
class OrderService {
  static Future<m.Order> createOrder({required List<Map<String, dynamic>> items, required String orderType, String notes = ''}) async {
    final res = await ApiService.post('/orders', {'items': items, 'order_type': orderType, 'notes': notes}, auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return m.Order.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<List<m.Order>> getMyOrders() async {
    final res = await ApiService.get('/orders/history', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<m.Order>> getAllOrders() async {
    final res = await ApiService.get('/orders', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<m.Order> getOrderById(int id) async {
    final res = await ApiService.get('/orders/$id', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return m.Order.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> updateOrderStatus(int id, String status) async {
    final res = await ApiService.put('/orders/$id/status', {'status': status}, auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal update status');
  }
}

// ---------- Payment ----------
class PaymentService {
  static Future<Map<String, dynamic>> createPayment({required int orderId, required String paymentMethod, String? transactionReference}) async {
    final res = await ApiService.post('/payments', {
      'order_id': orderId, 'payment_method': paymentMethod, 'transaction_reference': transactionReference,
    }, auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 300) throw Exception(body['message'] ?? 'Gagal pembayaran');
    return body;
  }

  static Future<List<m.Payment>> getPayments() async {
    final res = await ApiService.get('/payments', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.Payment.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<m.Payment> getPaymentById(int id) async {
    final res = await ApiService.get('/payments/$id', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return m.Payment.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> updatePaymentStatus(int id, String status) async {
    final res = await ApiService.put('/payments/$id/status', {'payment_status': status}, auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal update pembayaran');
  }
}

// ---------- Report ----------
class ReportService {
  static Future<Map<String, dynamic>> getDashboard() async {
    final res = await ApiService.get('/reports/dashboard', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['data'] as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getTransactions() async {
    final res = await ApiService.get('/reports/transactions', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['data'] as List;
  }

  static Future<List<dynamic>> getSales({int days = 7}) async {
    final res = await ApiService.get('/reports/sales?days=$days', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['data'] as List;
  }
}

// ---------- User ----------
class UserService {
  static Future<List<m.User>> getCustomers() async {
    final res = await ApiService.get('/customers', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List;
    return list.map((e) => m.User.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<m.User> getCustomerById(int id) async {
    final res = await ApiService.get('/customers/$id', auth: true);
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return m.User.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> updateCustomer(int id, Map<String, dynamic> data) async {
    final res = await ApiService.put('/customers/$id', data, auth: true);
    if (res.statusCode >= 300) throw Exception((jsonDecode(res.body) as Map)['message'] ?? 'Gagal update pelanggan');
  }

  static Future<Map<String, dynamic>> updateProfile({String? name, String? phone}) async {
    final res = await ApiService.put('/auth/profile', {'name': name, 'phone': phone}, auth: true);
    return _decode(res);
  }
}
