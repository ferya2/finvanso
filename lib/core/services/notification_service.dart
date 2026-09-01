import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _key = 'app_notifications';
  static const _maxItems = 100;

  Future<List<AppNotification>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    final list = raw
        .map((s) => AppNotification.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<int> unreadCount() async {
    final all = await getAll();
    return all.where((n) => !n.read).length;
  }

  Future<void> add(AppNotification notification) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? <String>[];
    raw.insert(0, jsonEncode(notification.toJson()));
    if (raw.length > _maxItems) {
      raw.removeRange(_maxItems, raw.length);
    }
    await prefs.setStringList(_key, raw);
  }

  Future<void> markRead(String id) async {
    final all = await getAll();
    final updated = all
        .map((n) => n.id == id ? n.copyWith(read: true) : n)
        .toList();
    await _saveAll(updated);
  }

  Future<void> markAllRead() async {
    final all = await getAll();
    await _saveAll(all.map((n) => n.copyWith(read: true)).toList());
  }

  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((n) => n.id == id);
    await _saveAll(all);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> _saveAll(List<AppNotification> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      list.map((n) => jsonEncode(n.toJson())).toList(),
    );
  }
}
