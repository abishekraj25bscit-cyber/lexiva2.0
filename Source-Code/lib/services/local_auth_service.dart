import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Offline-first [AuthService] implementation with persistent session
/// storage and Firebase-style error handling.
class LocalAuthService implements AuthService {
  static const String _sessionKey = 'lexiva_auth_session_v1';
  static const String _usersKey = 'lexiva_auth_users_v1';

  Future<Map<String, Map<String, dynamic>>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
    );
  }

  Future<void> _saveUsers(Map<String, Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<void> _saveSession(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toMap()));
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;

    final map = jsonDecode(raw) as Map<String, dynamic>;
    return AuthUser.fromMap(map);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthException(
        'invalid-input',
        'Please enter both your email and password.',
      );
    }

    final users = await _loadUsers();
    final record = users[normalizedEmail];
    if (record == null) {
      throw const AuthException(
        'user-not-found',
        'No account found for this email address.',
      );
    }
    if (record['password'] != password) {
      throw const AuthException(
        'wrong-password',
        'Incorrect password. Please try again.',
      );
    }

    final user = AuthUser(
      uid: record['uid'] as String,
      name: record['name'] as String,
      email: normalizedEmail,
    );
    await _saveSession(user);
    return user;
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (trimmedName.isEmpty) {
      throw const AuthException(
        'invalid-name',
        'Please enter your full name.',
      );
    }
    if (password.length < 6) {
      throw const AuthException(
        'weak-password',
        'Password must be at least 6 characters long.',
      );
    }

    final users = await _loadUsers();
    if (users.containsKey(normalizedEmail)) {
      throw const AuthException(
        'email-already-in-use',
        'An account already exists with this email address.',
      );
    }

    final uid = 'local_${DateTime.now().microsecondsSinceEpoch}';
    users[normalizedEmail] = {
      'uid': uid,
      'name': trimmedName,
      'email': normalizedEmail,
      'password': password,
    };
    await _saveUsers(users);

    final user = AuthUser(
      uid: uid,
      name: trimmedName,
      email: normalizedEmail,
    );
    await _saveSession(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(normalizedEmail)) {
      throw const AuthException(
        'invalid-email',
        'Please enter a valid email address.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
