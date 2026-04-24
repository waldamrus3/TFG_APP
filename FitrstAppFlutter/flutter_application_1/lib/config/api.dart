import 'package:flutter/foundation.dart';
import 'dart:io';

class ApiConfig {
  static const String _overrideBaseUrl = String.fromEnvironment("API_BASE_URL");

  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) {
      return _overrideBaseUrl;
    }

    if (kIsWeb) {
      return "http://localhost:8000";
    }

    if (Platform.isAndroid) {
      return "http://10.0.2.2:8000";
    }

    return "http://localhost:8000";
  }
}
