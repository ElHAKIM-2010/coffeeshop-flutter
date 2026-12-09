import 'package:flutter/foundation.dart';

class ApiConfig {
  // Android Emulator ke localhost komputer host
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  // Web / device fisik: ganti dengan IP komputer backend, misal 'http://192.168.x.x:3000/api'
  static const String webBaseUrl = 'http://localhost:3000/api';

  static String get baseUrlForPlatform {
    if (kIsWeb) return webBaseUrl;
    return baseUrl;
  }
}
