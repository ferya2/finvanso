import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show sqfliteFfiInit, databaseFactoryFfi;

/// SQLite storage for the app's records, used as a lightweight document store:
/// every row is `id + data(JSON) + updated_at + deleted`. This keeps the
/// existing model `toJson`/`fromJson` as the source of truth while giving us
/// indexable `updated_at`/`deleted` columns for sync and backup/restore.
///
/// Settings (theme, sheet-sync config, quick-block, etc.) stay in
/// SharedPreferences — they are small and device-specific, not user data.
class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const tradingJournals = 'trading_journals';
  static const fundedAccounts = 'funded_accounts';
  static const fundedTrades = 'funded_trades';

  /// Tables carried by backup/restore, in dependency order (accounts first).
  static const backupTables = [tradingJournals, fundedAccounts, fundedTrades];

  static const _dbName = 'finvanso.db';
  static const _dbVersion = 1;
  static const _migratedFlag = 'sqlite_migrated_v1';

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    _db = await _open();
    await _migrateFromPrefs(_db!);
    return _db!;
  }

  Future<Database> _open() async {
    // Desktop needs the FFI factory; mobile uses the native one.
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dir = await databaseFactory.getDatabasesPath();
    final path = p.join(dir, _dbName);
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tradingJournals (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        updated_at INTEGER,
        deleted INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute('''
      CREATE TABLE $fundedAccounts (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        updated_at INTEGER,
        deleted INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute('''
      CREATE TABLE $fundedTrades (
        id TEXT PRIMARY KEY,
        account_id TEXT,
        data TEXT NOT NULL,
        updated_at INTEGER,
        deleted INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute(
        'CREATE INDEX idx_trades_account ON $fundedTrades(account_id)');
  }

  /// One-time import of any pre-existing SharedPreferences JSON so users don't
  /// lose data when upgrading to the SQLite build. The old prefs keys are left
  /// in place as a safety copy; a flag prevents re-importing.
  Future<void> _migrateFromPrefs(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_migratedFlag) == true) return;

    Future<void> importKey(String key, String table,
        {bool withAccount = false}) async {
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return;
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        final batch = db.batch();
        for (final item in list.whereType<Map>()) {
          final m = item.cast<String, dynamic>();
          batch.insert(
            table,
            _rowFor(m, withAccount: withAccount),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      } catch (_) {
        // Corrupt legacy blob — skip rather than block startup.
      }
    }

    await importKey('trading_journals', tradingJournals);
    await importKey('funded_accounts', fundedAccounts);
    await importKey('funded_trades', fundedTrades, withAccount: true);
    await prefs.setBool(_migratedFlag, true);
  }

  Map<String, Object?> _rowFor(Map<String, dynamic> data,
      {bool withAccount = false}) {
    final updatedAt =
        DateTime.tryParse(data['updatedAt']?.toString() ?? '')
                ?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch;
    final row = <String, Object?>{
      'id': data['id'].toString(),
      'data': jsonEncode(data),
      'updated_at': updatedAt,
      'deleted': (data['deleted'] == true || data['deleted'] == 'true') ? 1 : 0,
    };
    if (withAccount) row['account_id'] = data['accountId']?.toString();
    return row;
  }

  // ---- Generic doc-store ops --------------------------------------------

  /// Insert or replace one record. [data] is the model's full `toJson()`.
  Future<void> upsert(String table, Map<String, dynamic> data,
      {String? accountId}) async {
    final db = await _database;
    final withAccount = table == fundedTrades;
    final row = _rowFor(data, withAccount: withAccount);
    if (withAccount && accountId != null) row['account_id'] = accountId;
    await db.insert(table, row,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// All rows (including tombstones) as decoded JSON maps.
  Future<List<Map<String, dynamic>>> readAll(String table) async {
    final db = await _database;
    final rows = await db.query(table);
    return rows.map(_decode).toList();
  }

  Future<Map<String, dynamic>?> readById(String table, String id) async {
    final db = await _database;
    final rows =
        await db.query(table, where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return _decode(rows.first);
  }

  Future<List<Map<String, dynamic>>> readByAccount(
      String table, String accountId) async {
    final db = await _database;
    final rows = await db
        .query(table, where: 'account_id = ?', whereArgs: [accountId]);
    return rows.map(_decode).toList();
  }

  Future<void> hardDelete(String table, String id) async {
    final db = await _database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, dynamic> _decode(Map<String, Object?> row) =>
      (jsonDecode(row['data'] as String) as Map).cast<String, dynamic>();

  // ---- Backup / restore --------------------------------------------------

  /// Snapshot every backup table (including tombstones) as `table -> rows`.
  Future<Map<String, List<Map<String, dynamic>>>> dumpAll() async {
    final out = <String, List<Map<String, dynamic>>>{};
    for (final t in backupTables) {
      out[t] = await readAll(t);
    }
    return out;
  }

  /// Merge a dumped snapshot into the local DB (last-write-wins by updatedAt).
  /// Returns the number of rows written per table.
  Future<Map<String, int>> restoreMerge(
      Map<String, List<Map<String, dynamic>>> snapshot) async {
    final db = await _database;
    final written = <String, int>{};
    for (final table in backupTables) {
      final rows = snapshot[table];
      if (rows == null) continue;
      var count = 0;
      final existing = <String, int>{};
      for (final r in await db.query(table, columns: ['id', 'updated_at'])) {
        existing[r['id'] as String] = (r['updated_at'] as int?) ?? 0;
      }
      final batch = db.batch();
      for (final data in rows) {
        final id = data['id'].toString();
        final incoming =
            DateTime.tryParse(data['updatedAt']?.toString() ?? '')
                    ?.millisecondsSinceEpoch ??
                0;
        final local = existing[id];
        if (local == null || incoming >= local) {
          batch.insert(table, _rowFor(data, withAccount: table == fundedTrades),
              conflictAlgorithm: ConflictAlgorithm.replace);
          count++;
        }
      }
      await batch.commit(noResult: true);
      written[table] = count;
    }
    return written;
  }

  /// Test helper — close the cached handle.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
