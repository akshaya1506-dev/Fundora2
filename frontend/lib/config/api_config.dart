import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

enum BackendTarget {
  physicalDevice('Physical Phone (LAN)'),
  androidEmulator('Android Emulator'),
  windowsLocalhost('Windows / Web Localhost');

  const BackendTarget(this.label);
  final String label;
}

/// Centralized API configuration separating Windows/Web localhost,
/// Android emulator (10.0.2.2), and physical Android device LAN IP.
abstract final class ApiConfig {
  static const String lanHost = String.fromEnvironment(
    'FUNDORA_API_HOST',
    defaultValue: '10.220.44.7',
  );

  static const int port = int.fromEnvironment(
    'FUNDORA_API_PORT',
    defaultValue: 8080,
  );

  static const String _envBaseUrl = String.fromEnvironment(
    'FUNDORA_API_URL',
    defaultValue: '',
  );

  static const String _envTarget = String.fromEnvironment(
    'FUNDORA_TARGET',
    defaultValue: 'device',
  );

  static String get windowsLocalhostUrl => 'http://127.0.0.1:$port';
  static String get androidEmulatorUrl => 'http://10.0.2.2:$port';
  static String get androidPhysicalUrl => 'http://$lanHost:$port';

  static String? _runtimeOverrideUrl;

  static void setRuntimeBaseUrl(String? url) {
    final trimmed = url?.trim() ?? '';
    _runtimeOverrideUrl = trimmed.isEmpty ? null : trimmed;
  }

  static void selectTarget(BackendTarget target) {
    _runtimeOverrideUrl = switch (target) {
      BackendTarget.physicalDevice => androidPhysicalUrl,
      BackendTarget.androidEmulator => androidEmulatorUrl,
      BackendTarget.windowsLocalhost => windowsLocalhostUrl,
    };
  }

  static String get baseUrl {
    if (_runtimeOverrideUrl != null) return _runtimeOverrideUrl!;
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return windowsLocalhostUrl;
    if (!kIsWeb && Platform.isWindows) return windowsLocalhostUrl;
    if (_envTarget == 'emulator') return androidEmulatorUrl;
    return androidPhysicalUrl;
  }

  static BackendTarget get activeTarget {
    final current = baseUrl;
    if (current == androidEmulatorUrl) return BackendTarget.androidEmulator;
    if (current == windowsLocalhostUrl) return BackendTarget.windowsLocalhost;
    return BackendTarget.physicalDevice;
  }
}
