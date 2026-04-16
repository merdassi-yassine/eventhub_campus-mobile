import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_session.dart';
import '../models/user.dart';

class SessionManager {
  SessionManager._();

  static final SessionManager instance = SessionManager._();
  final ValueNotifier<UserModel?> currentUser = ValueNotifier<UserModel?>(null);
  SharedPreferences? _preferences;
  String? _accessToken;

  bool get isOrganizer {
    return currentUser.value?.isOrganizer ?? false;
  }

  bool get isAdmin => currentUser.value?.isAdmin ?? false;
  String? get accessToken => _accessToken;

  Future<void> initialize() async {
    _preferences ??= await SharedPreferences.getInstance();
    final rawSession = _preferences?.getString('eventhub_session');
    if (rawSession == null || rawSession.isEmpty) {
      return;
    }

    try {
      final decoded = jsonDecode(rawSession) as Map<String, dynamic>;
      final session = AuthSessionModel.fromJson(decoded);
      _accessToken = session.accessToken;
      currentUser.value = session.user;
    } catch (_) {
      await _preferences?.remove('eventhub_session');
      _accessToken = null;
      currentUser.value = null;
    }
  }

  Future<void> login(AuthSessionModel session) async {
    _preferences ??= await SharedPreferences.getInstance();
    _accessToken = session.accessToken;
    currentUser.value = session.user;
    await _preferences?.setString('eventhub_session', jsonEncode(session.toJson()));
  }

  Future<void> logout() async {
    _preferences ??= await SharedPreferences.getInstance();
    _accessToken = null;
    currentUser.value = null;
    await _preferences?.remove('eventhub_session');
  }
}
