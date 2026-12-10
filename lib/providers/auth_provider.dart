import 'package:flutter/foundation.dart';
import 'package:coffeeshop_flutter/models/models.dart';
import 'package:coffeeshop_flutter/services/api_service.dart';
import 'package:coffeeshop_flutter/services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  User? _user;
  User? get user => _user;
  String? get role => _user?.role;

  Future<void> initSession() async {
    final logged = await StorageService.isLoggedIn();
    if (logged) {
      final raw = await StorageService.getUser();
      if (raw != null) _user = User.fromJson(raw);
    }
    notifyListeners();
  }

  bool isLoggedIn() {
    return _user != null;
  }

  bool isAdmin() {
    return _user?.role == 'admin';
  }

  bool isCustomer() {
    return _user?.role == 'customer';
  }

  Future<void> login({required String email, required String password}) async {
    _loading = true;
    try {
      final res = await AuthService.login(email: email, password: password);
      if (res['success'] != true) {
        throw Exception(res['message'] ?? 'Login failed');
      }
      final token = res['data']['token'];
      final userData = res['data']['user'];
      await StorageService.saveSession(token: token, user: userData);
      _user = User.fromJson(userData);
      notifyListeners();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _loading = true;
    try {
      await AuthService.register(name: name, email: email, password: password, phone: phone);
      await login(email: email, password: password);
    } finally {
      _loading = false;
    }
  }

  Future<void> logout() async {
    await StorageService.clearSession();
    _user = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final res = await AuthService.getProfile();
    if (res['success'] == true) {
      _user = User.fromJson(res['data']);
      await StorageService.saveSession(token: await StorageService.getToken() ?? '', user: res['data']);
      notifyListeners();
    }
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    _loading = true;
    try {
      await UserService.updateProfile(name: name, phone: phone);
      await refreshProfile();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
