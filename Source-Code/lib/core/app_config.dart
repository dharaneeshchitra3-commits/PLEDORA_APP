import 'package:flutter/material.dart';

abstract final class AppConfig {
  static const String appName = 'PLEDORA';
  static const String tagline = 'Cultural Preservation Pledge';

  /// Public HTTPS API URL used in production builds.
  static const String publicApiBaseUrl = 'https://pledora-api.onrender.com/api';

  /// Localhost API URL used when running the C++ backend on the dev machine.
  static const String localhostApiBaseUrl = 'http://127.0.0.1:8080/api';

  /// Set to true to talk to the local C++ backend; false uses the public API.
  static const bool useLocalBackend = false;

  static String get apiBaseUrl => useLocalBackend ? localhostApiBaseUrl : publicApiBaseUrl;

  static const Duration requestTimeout = Duration(seconds: 8);
}

abstract final class AppColors {
  static const Color cream = Color(0xFFF7EFE2);
  static const Color creamDark = Color(0xFFEFE0C9);
  static const Color terracotta = Color(0xFFC05A3B);
  static const Color terracottaLight = Color(0xFFE48C6A);
  static const Color earthyBrown = Color(0xFF6B4A32);
  static const Color deepMaroon = Color(0xFF5A1E2B);
  static const Color maroonLight = Color(0xFF7E3543);
  static const Color gold = Color(0xFFD4A24C);
  static const Color ink = Color(0xFF3B261C);
  static const Color muted = Color(0xFF8C7462);
}
