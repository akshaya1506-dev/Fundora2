import 'package:flutter/foundation.dart';

/// Centralized API configuration for Web and physical Android devices.
abstract final class ApiConfig {
  /// Laptop LAN IPv4 address for physical Android devices on the same Wi-Fi.
  /// Can be overridden at build time via:
  /// `flutter build apk --release --dart-define=FUNDORA_API_HOST=<ip>`
  static const String lanHost = String.fromEnvironment(
    'FUNDORA_API_HOST',
    defaultValue: '10.220.44.7',
  );

  static const int port = int.fromEnvironment(
    'FUNDORA_API_PORT',
    defaultValue: 8080,
  );

  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:$port';
    return 'http://$lanHost:$port';
  }
}
