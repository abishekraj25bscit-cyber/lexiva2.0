import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';

/// Contract for push (FCM) and in-app notification handling.
abstract interface class NotificationService {
  Future<void> initialize();

  Future<List<AppNotification>> getHistory();

  Future<void> addNotification({
    required String title,
    required String body,
    String type = 'general',
  });

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead();

  Future<void> clearAll();
}

/// Offline-first [NotificationService] backed by [SharedPreferences].
///
/// Swap or wrap with `FirebaseMessaging` once FCM credentials are added.
class LocalNotificationService implements NotificationService {
  static const String _storageKey = 'lexiva_notifications_v1';

  @override
  Future<void> initialize() async {
    final existing = await _readAll();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    await _writeAll([
      AppNotification(
        id: 'welcome_1',
        title: 'Welcome to LEXIVA',
        body: 'Your workspace is set up and ready to use.',
        type: 'system',
        createdAt: now,
        isRead: false,
      ),
      AppNotification(
        id: 'theme_1',
        title: 'Theme Synced',
        body: 'Light and dark Material 3 palettes are active.',
        type: 'update',
        createdAt: now.subtract(const Duration(minutes: 10)),
        isRead: false,
      ),
    ]);
  }

  Future<List<AppNotification>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (e) => AppNotification.fromMap(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<void> _writeAll(List<AppNotification> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(items.map((n) => n.toMap()).toList()),
    );
  }

  @override
  Future<List<AppNotification>> getHistory() async {
    final items = await _readAll();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  Future<void> addNotification({
    required String title,
    required String body,
    String type = 'general',
  }) async {
    final items = await _readAll();
    items.insert(
      0,
      AppNotification(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        type: type,
        createdAt: DateTime.now(),
        isRead: false,
      ),
    );
    await _writeAll(items);
  }

  @override
  Future<void> markAsRead(String id) async {
    final items = await _readAll();
    final updated = items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    await _writeAll(updated);
  }

  @override
  Future<void> markAllAsRead() async {
    final items = await _readAll();
    await _writeAll(items.map((n) => n.copyWith(isRead: true)).toList());
  }

  @override
  Future<void> clearAll() async {
    await _writeAll([]);
  }
}
