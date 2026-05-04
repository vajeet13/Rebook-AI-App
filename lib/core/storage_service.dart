import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists JWTs and serialized user snapshot for cold start routing.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kUserJson = 'user_json';

  String? get accessToken => _prefs.getString(_kAccessToken);
  String? get refreshToken => _prefs.getString(_kRefreshToken);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _prefs.setString(_kAccessToken, accessToken);
    await _prefs.setString(_kRefreshToken, refreshToken);
  }

  Future<void> clearTokens() async {
    await _prefs.remove(_kAccessToken);
    await _prefs.remove(_kRefreshToken);
  }

  Map<String, dynamic>? loadUserSnapshot() {
    final raw = _prefs.getString(_kUserJson);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<void> saveUserSnapshot(Map<String, dynamic> user) async {
    await _prefs.setString(_kUserJson, jsonEncode(user));
  }

  Future<void> clearUserSnapshot() async {
    await _prefs.remove(_kUserJson);
  }

  Future<void> clearSession() async {
    await clearTokens();
    await clearUserSnapshot();
  }
}
