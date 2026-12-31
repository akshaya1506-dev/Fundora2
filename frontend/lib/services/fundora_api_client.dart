import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../config/api_config.dart';

/// Unified REST API client for the Fundora C++ backend with local SQLite cache.
class FundoraApiClient {
  FundoraApiClient({
    String? baseUrl,
    http.Client? client,
  })  : _explicitBaseUrl = baseUrl,
        _client = client ?? http.Client();

  static final FundoraApiClient instance = FundoraApiClient();

  final String? _explicitBaseUrl;
  final http.Client _client;
  Database? _localDb;

  String get baseUrl => _explicitBaseUrl ?? ApiConfig.baseUrl;

  /// Initializes local SQLite database on mobile/desktop platforms.
  Future<Database?> getLocalDb() async {
    if (kIsWeb) return null;
    if (_localDb != null) return _localDb;
    try {
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, 'fundora_local.db');
      _localDb = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE IF NOT EXISTS api_cache (cache_key TEXT PRIMARY KEY, payload TEXT NOT NULL);',
          );
        },
      );
      return _localDb;
    } catch (_) {
      return null;
    }
  }

  Future<void> _cachePayload(String key, Map<String, dynamic> payload) async {
    final db = await getLocalDb();
    if (db == null) return;
    await db.insert(
      'api_cache',
      {'cache_key': key, 'payload': jsonEncode(payload)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> _readCachedPayload(String key) async {
    final db = await getLocalDb();
    if (db == null) return null;
    final rows = await db.query(
      'api_cache',
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final raw = rows.first['payload'] as String?;
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>?> getList(
    String path,
    String listKey,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl$path'),
            headers: const {'Connection': 'close'},
          )
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        await _cachePayload(path, data);
        final rawList = data[listKey] as List<dynamic>?;
        return rawList?.cast<Map<String, dynamic>>();
      }
    } catch (_) {
      final cached = await _readCachedPayload(path);
      final rawList = cached?[listKey] as List<dynamic>?;
      return rawList?.cast<Map<String, dynamic>>();
    }
    return null;
  }

  Future<bool> postJson(
    String path,
    Map<String, dynamic> body, {
    String? bearerToken,
  }) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Connection': 'close',
        if (bearerToken != null && bearerToken.isNotEmpty)
          'Authorization': 'Bearer $bearerToken',
      };
      final response = await _client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 6));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
