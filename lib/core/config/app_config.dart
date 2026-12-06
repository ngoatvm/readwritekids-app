import 'package:flutter/foundation.dart';

/// Environment configuration for the app.
///
/// The backend URL is resolved at build time via `--dart-define`. Example:
///   flutter run --dart-define=API_BASE_URL=https://api.example.co.za
///
/// Without it, debug builds use the local backend: Android emulators reach the host
/// machine at 10.0.2.2, the iOS simulator and Chrome (flutter run -d chrome) at localhost.
class AppConfig {
  const AppConfig._();

  static const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the backend. No trailing slash; paths already include `/api`.
  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
    return kIsWeb || defaultTargetPlatform == TargetPlatform.iOS
        ? 'http://localhost:8080'
        : 'http://10.0.2.2:8080';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Longest we wait for text-to-speech before moving on, so a missing or
  /// stuck speech engine never blocks a lesson.
  static const Duration speechTimeout = Duration(seconds: 8);
}
