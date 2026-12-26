import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Base URL. Android emulator reaches the host via 10.0.2.2,
/// everything else via localhost. Override with --dart-define=API_BASE=...
const apiBase =
    String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:8000');

class Api {
  String? token;

  static final Api instance = Api._();
  Api._();

  Future<void> restoreToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String value) async {
    token = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', value);
  }

  Future<void> clearToken() async {
    token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Token $token',
      };

  Future<dynamic> _send(http.Request req) async {
    req.headers.addAll(_headers);
    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw ApiError(
        res.statusCode,
        _messageOf(decoded is Map<String, dynamic>
            ? decoded
            : <String, dynamic>{'detail': decoded}),
      );
    }
    return decoded;
  }

  Future<Map<String, dynamic>> get(String path) async {
    final decoded = await _send(http.Request('GET', Uri.parse('$apiBase$path')));
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'detail': decoded};
  }

  /// List endpoints (deals, notifications) return a bare JSON array.
  Future<List<dynamic>> getList(String path) async {
    final decoded = await _send(http.Request('GET', Uri.parse('$apiBase$path')));
    return decoded is List ? decoded : <dynamic>[];
  }

  Future<Map<String, dynamic>> post(String path, [Object? body]) async {
    final req = http.Request('POST', Uri.parse('$apiBase$path'))
      ..body = jsonEncode(body ?? const {});
    final decoded = await _send(req);
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'detail': decoded};
  }

  Future<Map<String, dynamic>> patch(String path, Object body) async {
    final req = http.Request('PATCH', Uri.parse('$apiBase$path'))
      ..body = jsonEncode(body);
    final decoded = await _send(req);
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'detail': decoded};
  }

  String _messageOf(Map<String, dynamic> map) {
    final detail = map['detail'] ?? map['error'];
    if (detail is String) return detail;
    if (detail is List && detail.isNotEmpty) return detail.first.toString();
    for (final key in ['phone', 'password', 'otp', 'code', 'reason']) {
      final v = map[key];
      if (v is String) return v;
      if (v is List && v.isNotEmpty) return v.first.toString();
    }
    return 'Something went wrong. Try again.';
  }
}

class ApiError implements Exception {
  final int status;
  final String message;
  ApiError(this.status, this.message);

  @override
  String toString() => message;
}
