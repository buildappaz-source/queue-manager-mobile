import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';

class ApiService {
  static const _tokenKey = 'qm_bearer_token';
  static const _storage = FlutterSecureStorage();

  String? _token;
  String baseUrl = 'https://vahidbilet.babin.az';

  Future<void> init() async {
    baseUrl = await AppConfig.getApiBaseUrl();
    _token = await _storage.read(key: _tokenKey);
  }

  String? get token => _token;

  Future<void> updateBaseUrl(String newUrl) async {
    baseUrl = AppConfig.normalizeBaseUrl(newUrl);
    await AppConfig.setApiBaseUrl(baseUrl);
  }

  Future<void> _saveToken(String? nextToken) async {
    _token = nextToken;
    if (nextToken == null || nextToken.isEmpty) {
      await _storage.delete(key: _tokenKey);
    } else {
      await _storage.write(key: _tokenKey, value: nextToken);
    }
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'X-Requested-With': 'QueueManager',
        'X-QM-Scope': 'default',
        if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    late http.Response res;
    final encoded = body != null ? jsonEncode(body) : null;

    switch (method) {
      case 'GET':
        res = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 15));
        break;
      case 'POST':
        res = await http.post(uri, headers: _headers(), body: encoded).timeout(const Duration(seconds: 15));
        break;
      case 'PATCH':
        res = await http.patch(uri, headers: _headers(), body: encoded).timeout(const Duration(seconds: 15));
        break;
      case 'DELETE':
        res = await http.delete(uri, headers: _headers(), body: encoded).timeout(const Duration(seconds: 15));
        break;
      default:
        throw Exception('Unsupported HTTP method: $method');
    }

    final decoded = res.body.isNotEmpty
        ? jsonDecode(res.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(decoded['error']?.toString() ?? 'Request failed (${res.statusCode})');
    }
    return decoded;
  }

  Future<AuthUser?> authStatus() async {
    final data = await _request('GET', '/api/auth/status');
    final u = data['user'];
    return u is Map<String, dynamic> ? AuthUser.fromJson(u) : null;
  }

  Future<AuthUser> login({required String email, required String password}) async {
    final data = await _request('POST', '/api/auth/login', body: {
      'email': email.trim(),
      'password': password,
    });
    if (data['token'] is String) {
      await _saveToken(data['token'] as String);
    }
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AuthUser> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String preferredLang,
  }) async {
    final data = await _request('POST', '/api/auth/register', body: {
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'password': password,
      'preferredLang': preferredLang,
    });
    if (data['token'] is String) {
      await _saveToken(data['token'] as String);
    }
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _request('POST', '/api/auth/logout');
    } finally {
      await _saveToken(null);
    }
  }

  Future<AuthUser> updateProfile(Map<String, dynamic> payload) async {
    final data = await _request('PATCH', '/api/auth/profile', body: payload);
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<BootstrapData> bootstrap() async {
    final data = await _request('GET', '/api/bootstrap');
    return BootstrapData.fromJson(data);
  }

  Future<Company> findCompanyByCode(String code) async {
    final data = await _request('GET', '/api/companies/by-code/${Uri.encodeComponent(code.trim())}');
    return Company.fromJson(data['company'] as Map<String, dynamic>);
  }

  Future<Ticket> issueTicket({
    required String companyId,
    required String branchId,
    required String serviceId,
    String? customerDisplayName,
    String source = 'mobile',
  }) async {
    final data = await _request('POST', '/api/tickets', body: {
      'companyId': companyId,
      'branchId': branchId,
      'serviceId': serviceId,
      if (customerDisplayName != null && customerDisplayName.trim().isNotEmpty)
        'customerDisplayName': customerDisplayName.trim(),
      'source': source,
    });
    return Ticket.fromJson(data['ticket'] as Map<String, dynamic>);
  }

  Future<void> cancelTicket(String ticketId) async {
    await _request('PATCH', '/api/tickets/$ticketId/state', body: {'status': 'cancelled'});
  }

  Future<void> transferTicket(String ticketId, String targetServiceId) async {
    await _request('PATCH', '/api/tickets/$ticketId/transfer', body: {
      'targetServiceId': targetServiceId,
    });
  }

  Future<Reservation> createReservation({
    required String serviceId,
    required String date,
    required String timeSlot,
    required String customerDisplayName,
  }) async {
    final data = await _request('POST', '/api/reservations', body: {
      'serviceId': serviceId,
      'date': date,
      'timeSlot': timeSlot,
      'customerDisplayName': customerDisplayName,
    });
    return Reservation.fromJson(data['reservation'] as Map<String, dynamic>);
  }

  Future<void> cancelReservation(String reservationId) async {
    await _request('PATCH', '/api/reservations/$reservationId', body: {'status': 'cancelled'});
  }

  Future<void> markNotificationRead(String id) async {
    await _request('PATCH', '/api/notifications/$id/read');
  }

  Future<Map<String, dynamic>> registerDeviceToken({
    required String token,
    required String platform,
    String deviceName = '',
  }) =>
      _request('POST', '/api/devices/register', body: {
        'token': token,
        'platform': platform,
        'deviceName': deviceName,
      });

  Future<void> unregisterDeviceToken(String token) async {
    await _request('DELETE', '/api/devices/unregister', body: {'token': token});
  }
}
