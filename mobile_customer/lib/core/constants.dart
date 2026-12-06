import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  static const String appName = 'BengkelGo!';
  static const String appTagline = 'Jasa Bengkel Berjalan & Derek Darurat';

  // Otomatis deteksi host untuk Android Emulator vs Web/Desktop/Device Fisik
  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        // 10.0.2.2 adalah localhost host machine dari Android Emulator
        return 'http://10.0.2.2:5000/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:5000/api/v1';
  }

  // Koordinat default Pamekasan, Jawa Timur
  static const double defaultLat = -7.1592;
  static const double defaultLng = 113.4836;
  static const String defaultAddress = 'Jl. Trunojoyo, Barurambat Kota, Pamekasan, Jawa Timur';
}
