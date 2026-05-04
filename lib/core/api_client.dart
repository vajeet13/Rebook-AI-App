import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

String _trimTrailingSlash(String s) =>
    s.endsWith('/') ? s.substring(0, s.length - 1) : s;

typedef AccessTokenGetter = String? Function();
typedef UnauthorizedCallback = Future<void> Function();

/// Thin HTTP helper: JSON, Bearer token, unwrap `{ success, data }` envelopes.
class ApiClient {
  ApiClient({
    required this.accessTokenGetter,
    this.onUnauthorized,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final AccessTokenGetter accessTokenGetter;
  /// May be reassigned once [AuthController] is constructed so the callback can reference `this`.
  UnauthorizedCallback? onUnauthorized;
  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? query]) {
    final baseUri = Uri.parse(_trimTrailingSlash(apiBaseUrl));
    final suffix = path.startsWith('/') ? path.substring(1) : path;
    var resolved = baseUri.resolve('api/$suffix');
    if (query != null && query.isNotEmpty) {
      resolved = resolved.replace(queryParameters: query);
    }
    return resolved;
  }

  Map<String, String> _headers(bool jsonBody) {
    final h = <String, String>{
      if (jsonBody) 'Content-Type': 'application/json',
    };
    final t = accessTokenGetter();
    if (t != null && t.isNotEmpty) {
      h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    return jsonDecode(body);
  }

  Future<dynamic> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      await onUnauthorized?.call();
    }
    final dynamic jsonBody = response.body.isNotEmpty ? _decode(response.body) : null;
    if (response.statusCode >= 400) {
      final msg = _extractErrorMessage(jsonBody) ?? 'HTTP ${response.statusCode}';
      throw ApiException(msg, response.statusCode);
    }
    if (jsonBody is Map<String, dynamic>) {
      if (jsonBody['success'] == false) {
        final msg =
            jsonBody['error']?.toString() ?? jsonBody['message']?.toString() ?? 'Request failed';
        throw ApiException(msg, response.statusCode);
      }
      if (jsonBody.containsKey('data')) {
        return jsonBody['data'];
      }
      return jsonBody;
    }
    return jsonBody;
  }

  String? _extractErrorMessage(dynamic jsonBody) {
    if (jsonBody is Map<String, dynamic>) {
      return jsonBody['error']?.toString() ??
          jsonBody['message']?.toString() ??
          (jsonBody['data'] is Map ? (jsonBody['data'] as Map)['message']?.toString() : null);
    }
    return null;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool auth = false,
  }) async {
    final norm = path.startsWith('/') ? path.substring(1) : path;
    final uri = _uri(norm, query);
    final response = await _client.get(uri, headers: _headers(false));
    return _handleResponse(response);
  }

  Future<dynamic> post(String path, {Object? body, bool auth = false}) async {
    final norm = path.startsWith('/') ? path.substring(1) : path;
    final uri = _uri(norm);
    final response = await _client.post(
      uri,
      headers: _headers(body != null),
      body: body == null ? null : jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> patch(String path, {Map<String, dynamic>? body, bool auth = false}) async {
    final norm = path.startsWith('/') ? path.substring(1) : path;
    final uri = _uri(norm);
    final response = await _client.patch(
      uri,
      headers: _headers(body != null),
      body: body == null ? null : jsonEncode(body),
    );
    return _handleResponse(response);
  }

  void close() => _client.close();
}
