import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/session_manager.dart';
import '../models/analytics.dart';
import '../models/auth_session.dart';
import '../models/event.dart';
import '../models/notification.dart';
import '../models/registration.dart';
import '../models/user.dart';

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();
  static const String _configuredBaseUrl =
      String.fromEnvironment('API_BASE_URL');

  static String get _baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000/api';
      default:
        return 'http://127.0.0.1:8000/api';
    }
  }

  Future<AuthSessionModel> login(String email, String password) async {
    final response = await _post(
      '/users/login',
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _parseSingle(response, AuthSessionModel.fromJson);
  }

  Future<AuthSessionModel> signup({
    required String fullName,
    required String email,
    required String password,
    required String department,
    required String requestedRole,
  }) async {
    final response = await _post(
      '/users/register',
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
        'department': department,
        'requested_role': requestedRole,
      }),
    );
    return _parseSingle(response, AuthSessionModel.fromJson);
  }

  Future<AuthSessionModel> loginWithGoogle({
    required String idToken,
    required String department,
    required String requestedRole,
  }) async {
    final response = await _post(
      '/auth/google',
      body: jsonEncode({
        'id_token': idToken,
        'department': department,
        'requested_role': requestedRole,
      }),
    );
    return _parseSingle(response, AuthSessionModel.fromJson);
  }

  Future<Map<String, dynamic>> fetchSignupHint() async {
    final response = await http.get(Uri.parse('$_baseUrl/users/signup-hint'));
    return _parseSingle(response, (json) => json);
  }

  Future<UserModel> fetchProfile() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/auth/me'),
      headers: _headers(authenticated: true),
    );
    return _parseSingle(response, UserModel.fromJson);
  }

  Future<List<UserModel>> fetchAdminUsers({
    String? query,
    String? role,
    bool? active,
    bool? pendingApproval,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/users/admin/users').replace(
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
          if (role != null && role.isNotEmpty && role != 'all') 'role': role,
          if (active != null) 'active': '$active',
          if (pendingApproval != null) 'pending_approval': '$pendingApproval',
        },
      ),
      headers: _headers(authenticated: true),
    );
    return _parseList(response, UserModel.fromJson);
  }

  Future<UserModel> updateAdminUser(int userId, Map<String, dynamic> payload) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/users/admin/users/$userId'),
      headers: _headers(authenticated: true),
      body: jsonEncode(payload),
    );
    return _parseSingle(response, UserModel.fromJson);
  }

  Future<UserModel> approveOrganizer(int userId, {String approveAs = 'organizer'}) async {
    final response = await _post(
      '/users/admin/users/$userId/approve-organizer',
      body: jsonEncode({'approve_as': approveAs}),
      authenticated: true,
    );
    return _parseSingle(response, UserModel.fromJson);
  }

  Future<void> deleteAdminUser(int userId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/users/admin/users/$userId'),
      headers: _headers(authenticated: true),
    );
    _ensureOk(response);
  }

  Future<List<EventModel>> fetchEvents() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/events'),
      headers: _headers(authenticated: true),
    );
    return _parseList(response, EventModel.fromJson);
  }

  Future<EventModel> fetchEvent(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/events/$id'),
      headers: _headers(authenticated: true),
    );
    return _parseSingle(response, EventModel.fromJson);
  }

  Future<EventModel> createEvent(Map<String, dynamic> payload) async {
    final response = await _post(
      '/events',
      body: jsonEncode(payload),
      authenticated: true,
    );
    return _parseSingle(response, EventModel.fromJson);
  }

  Future<RegistrationModel> registerToEvent(int userId, int eventId) async {
    final response = await _post(
      '/registrations',
      body: jsonEncode({'user_id': userId, 'event_id': eventId}),
      authenticated: true,
    );
    return _parseSingle(response, RegistrationModel.fromJson);
  }

  Future<List<RegistrationModel>> fetchUserRegistrations(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/registrations/user/$userId'),
      headers: _headers(authenticated: true),
    );
    return _parseList(response, RegistrationModel.fromJson);
  }

  Future<List<RegistrationModel>> fetchEventRegistrations(int eventId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/registrations/event/$eventId'),
      headers: _headers(authenticated: true),
    );
    return _parseList(response, RegistrationModel.fromJson);
  }

  Future<void> cancelRegistration(int registrationId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/registrations/$registrationId/cancel'),
      headers: _headers(authenticated: true),
    );
    _ensureOk(response);
  }

  Future<void> validateAttendance({
    required int registrationId,
    required int userId,
    required int eventId,
  }) async {
    final response = await _post(
      '/attendance/check-in',
      body: jsonEncode({
        'registration_id': registrationId,
        'user_id': userId,
        'event_id': eventId,
        'validation_method': 'manual',
      }),
      authenticated: true,
    );
    _ensureOk(response);
  }

  Future<List<NotificationModel>> fetchNotifications(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notifications/user/$userId'),
      headers: _headers(authenticated: true),
    );
    return _parseList(response, NotificationModel.fromJson);
  }

  Future<void> markNotificationRead(int notificationId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/notifications/$notificationId/read'),
      headers: _headers(authenticated: true),
    );
    _ensureOk(response);
  }

  Future<AnalyticsModel> fetchAnalytics() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/analytics/dashboard'),
      headers: _headers(authenticated: true),
    );
    return _parseSingle(response, AnalyticsModel.fromJson);
  }

  Future<http.Response> _post(
    String path, {
    required String body,
    bool authenticated = false,
  }) {
    return http.post(
      Uri.parse('$_baseUrl$path'),
      headers: _headers(authenticated: authenticated),
      body: body,
    );
  }

  Map<String, String> _headers({bool authenticated = false}) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = SessionManager.instance.accessToken;
    if (authenticated && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  T _parseSingle<T>(http.Response response, T Function(Map<String, dynamic>) parser) {
    _ensureOk(response);
    return parser(jsonDecode(response.body) as Map<String, dynamic>);
  }

  List<T> _parseList<T>(http.Response response, T Function(Map<String, dynamic>) parser) {
    _ensureOk(response);
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((item) => parser(item as Map<String, dynamic>)).toList();
  }

  void _ensureOk(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw Exception(_formatError(response));
  }

  String _formatError(http.Response response) {
    if (response.body.isEmpty) {
      return 'API error ${response.statusCode}: Unknown error';
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail;
        }
      }
    } catch (_) {
      if (kDebugMode) {
        debugPrint('Unable to decode API error: ${response.body}');
      }
    }

    return 'API error ${response.statusCode}: ${response.body}';
  }
}
