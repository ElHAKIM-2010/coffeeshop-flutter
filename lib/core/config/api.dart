import 'package:flutter/foundation.dart';

class ApiConfig {
  // Android Emulator ke localhost komputer host
  static const String localBaseUrl = 'http://10.0.2.2:3001/api';
  // Web / device fisik: ganti dengan IP komputer backend
  static const String localWebBaseUrl = 'http://localhost:3001/api';
  // Backend yang di-deploy ke Vercel
  static const String prodBaseUrl = 'https://backend-azure-ten-50.vercel.app/api';

  static const String environment = 'prod'; // 'local' | 'prod'

  static String get baseUrlForPlatform {
    final base = environment == 'prod'
        ? prodBaseUrl
        : (kIsWeb ? localWebBaseUrl : localBaseUrl);
    return base;
  }
}
