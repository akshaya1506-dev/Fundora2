import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SessionData {
  const SessionData({
    required this.token,
    required this.email,
    required this.phone,
    required this.name,
    required this.expiresAt,
    this.role = 'member',
  });

  final String token;
  final String email;
  final String phone;
  final String name;
  final DateTime expiresAt;
  final String role;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get isAuthorizedFinanceRole =>
      role == 'administrator' || role == 'treasurer';

  Map<String, dynamic> toJson() => {
        'token': token,
        'email': email,
        'phone': phone,
        'name': name,
        'role': role,
        'expires_at': expiresAt.toUtc().toIso8601String(),
      };

  static SessionData? fromJson(Map<String, dynamic> json) {
    final token = json['token'] as String?;
    final email = json['email'] as String?;
    final phone = json['phone'] as String?;
    final name = json['name'] as String?;
    final role = json['role'] as String?;
    final expiresRaw = json['expires_at'] as String?;
    if (token == null ||
        token.isEmpty ||
        email == null ||
        phone == null ||
        expiresRaw == null) {
      return null;
    }

    final expiresAt = DateTime.tryParse(expiresRaw);
    if (expiresAt == null) return null;

    return SessionData(
      token: token,
      email: email,
      phone: phone,
      name: name ?? 'Fundora Member',
      role: role ?? 'member',
      expiresAt: expiresAt.toLocal(),
    );
  }
}

/// Persists authenticated sessions across app restarts using SharedPreferences
/// with automatic expiry enforcement and safe corruption handling.
class SessionStorage {
  SessionStorage({
    this.sessionDuration = const Duration(days: 7),
  });

  static const String storageKey = 'fundora_auth_session_v1';
  final Duration sessionDuration;

  Future<void> saveSession(SessionData session) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = base64Encode(utf8.encode(jsonEncode(session.toJson())));
    await prefs.setString(storageKey, encoded);
  }

  Future<SessionData?> loadValidSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = utf8.decode(base64Decode(raw));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final session = SessionData.fromJson(map);
      if (session == null || session.isExpired) {
        await clearSession();
        return null;
      }
      return session;
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, '');
    await prefs.remove(storageKey);
  }
}
