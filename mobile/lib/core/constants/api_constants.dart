import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api'; // Android emulator
    }
    return 'http://localhost:8080/api'; // Chrome, Windows
  }
}