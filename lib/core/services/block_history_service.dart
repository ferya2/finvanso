import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class BlockHistoryEntry {
  final List<String> packages;
  final Map<String, String> appNames;
  final DateTime startsAt;
  final DateTime endsAt;

  const BlockHistoryEntry({
    required this.packages,
    required this.appNames,
    required this.startsAt,
    required this.endsAt,
  });

  Duration get duration => endsAt.difference(startsAt);

  String labelFor(String packageName) => appNames[packageName] ?? packageName;

  Map<String, dynamic> toMap() => {
        'packages': packages,
        'appNames': appNames,
        'startsAt': startsAt.millisecondsSinceEpoch,
        'endsAt': endsAt.millisecondsSinceEpoch,
      };

  factory BlockHistoryEntry.fromMap(Map<String, dynamic> map) {
    return BlockHistoryEntry(
      packages: List<String>.from(map['packages'] as List),
      appNames: Map<String, String>.from(map['appNames'] as Map),
      startsAt: DateTime.fromMillisecondsSinceEpoch(map['startsAt'] as int),
      endsAt: DateTime.fromMillisecondsSinceEpoch(map['endsAt'] as int),
    );
  }
}

class BlockHistoryService {
  BlockHistoryService._();
  static final BlockHistoryService instance = BlockHistoryService._();

  static const _key = 'quick_block_history';
  static const _maxEntries = 50;

  Future<List<BlockHistoryEntry>> getEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    return raw
        .map((s) => BlockHistoryEntry.fromMap(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> addEntry(BlockHistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? <String>[];
    raw.insert(0, jsonEncode(entry.toMap()));
    if (raw.length > _maxEntries) {
      raw.removeRange(_maxEntries, raw.length);
    }
    await prefs.setStringList(_key, raw);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
