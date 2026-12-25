import 'package:flutter/foundation.dart';

class AppConfig {
  static String get backendUrl {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8001'; // Different port for Movie List
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:8001';
    }
    if (kIsWeb) {
      return 'http://localhost:8001';
    }
    return 'http://192.168.1.100:8001';
  }
}