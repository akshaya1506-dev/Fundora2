import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'session_storage.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.token,
    this.session,
  });

  final bool success;
  final String message;
  final String? token;
  final SessionData? session;
}

class AuthService {
  AuthService({
    String? baseUrl,
    http.Client? client,
    SessionStorage? sessionStorage,
  })  : baseUrl = baseUrl ?? _defaultBaseUrl(),
        _client = client ?? http.Client(),
        sessionStorage = sessionStorage ?? SessionStorage();

  final String baseUrl;
  final http.Client _client;
  final SessionStorage sessionStorage;

  static String _defaultBaseUrl() {
    if (kIsWeb) return 'http://127.0.0.1:8080';
    return 'http://10.0.2.2:8080';
  }

  Future<SessionData?> restoreSession() {
    return sessionStorage.loadValidSession();
  }

  Future<void> logout() {
    return sessionStorage.clearSession();
  }

  Future<AuthResult> login({
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final normalizedPhone = phoneNumber.startsWith('+91')
        ? phoneNumber
        : '+91${phoneNumber.replaceAll(RegExp(r'[\s-]'), '')}';

    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim(),
              'phone': normalizedPhone,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 6));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['status'] == 'ok') {
        final token = (data['token'] as String?) ?? '';
        final user = (data['user'] as Map<String, dynamic>?) ?? const {};
        final session = SessionData(
          token: token,
          email: (user['email'] as String?) ?? email.trim(),
          phone: (user['phone'] as String?) ?? normalizedPhone,
          name: (user['name'] as String?) ?? 'Fundora Member',
          role: (user['role'] as String?) ?? 'member',
          expiresAt: DateTime.now().add(sessionStorage.sessionDuration),
        );
        await sessionStorage.saveSession(session);

        return AuthResult(
          success: true,
          message: (data['message'] as String?) ?? 'Login successful',
          token: token,
          session: session,
        );
      }

      return AuthResult(
        success: false,
        message: (data['message'] as String?) ?? 'Invalid credentials',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to reach C++ backend server. Start fundora_server and try again.',
      );
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
    required String communityName,
    required String communityRole,
    String city = '',
  }) async {
    final normalizedPhone = phoneNumber.startsWith('+91')
        ? phoneNumber
        : '+91${phoneNumber.replaceAll(RegExp(r'[\s-]'), '')}';

    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'phone': normalizedPhone,
              'password': password,
              'community_name': communityName.trim(),
              'community_role': communityRole,
              'city': city.trim(),
            }),
          )
          .timeout(const Duration(seconds: 6));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['status'] == 'ok') {
        final token = (data['token'] as String?) ?? '';
        final session = SessionData(
          token: token,
          email: email.trim(),
          phone: normalizedPhone,
          name: name.trim(),
          role: communityRole.toLowerCase(),
          expiresAt: DateTime.now().add(sessionStorage.sessionDuration),
        );
        await sessionStorage.saveSession(session);

        return AuthResult(
          success: true,
          message: (data['message'] as String?) ?? 'Registration successful',
          token: token,
          session: session,
        );
      }

      return AuthResult(
        success: false,
        message: (data['message'] as String?) ?? 'Unable to register account',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to reach C++ backend server. Start fundora_server and try again.',
      );
    }
  }

  Future<AuthResult> forgotPassword({required String identifier}) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/auth/forgot-password'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'identifier': identifier.trim()}),
          )
          .timeout(const Duration(seconds: 6));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['status'] == 'ok') {
        return AuthResult(
          success: true,
          message: (data['message'] as String?) ?? 'Password reset link sent',
        );
      }

      return AuthResult(
        success: false,
        message: (data['message'] as String?) ?? 'Unable to send reset request',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to reach C++ backend server.',
      );
    }
  }

  Future<AuthResult> fetchProtectedFinancialRecords({
    required String token,
  }) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/api/finance/records'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 6));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['status'] == 'ok') {
        return const AuthResult(
          success: true,
          message: 'Protected financial records loaded',
        );
      }

      return AuthResult(
        success: false,
        message: (data['message'] as String?) ?? 'Access denied',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to reach C++ backend server.',
      );
    }
  }
}
