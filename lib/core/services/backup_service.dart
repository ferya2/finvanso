import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'local_database.dart';

/// Counts of records touched by a backup/restore.
class BackupSummary {
  final int journals;
  final int accounts;
  final int trades;
  const BackupSummary({
    this.journals = 0,
    this.accounts = 0,
    this.trades = 0,
  });
  int get total => journals + accounts + trades;
}

/// Metadata about a stored cloud backup (shown before restore).
class BackupMeta {
  final DateTime? createdAt;
  final int itemCount;
  final String? device;
  const BackupMeta({this.createdAt, this.itemCount = 0, this.device});
}

/// Abstraction over "where the backup blob lives in the cloud". Implemented
/// with Firestore (`backups/{uid}`, one gzipped blob per user) once the
/// Firebase config is in place — the app never talks to a server directly.
abstract class CloudBackupStore {
  Future<void> upload(String uid, Uint8List blob, {BackupMeta? meta});
  Future<Uint8List?> download(String uid);
  Future<BackupMeta?> metadata(String uid);
}

/// Serializes the whole local database into a compact, portable blob and back.
/// The blob is Firebase-agnostic: today it can be written to a file; once a
/// [CloudBackupStore] is attached it also syncs to the logged-in user's cloud
/// slot, scoped by their auth UID.
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  final LocalDatabase _db = LocalDatabase.instance;

  static const _magic = 'finvanso-backup';
  static const _version = 1;

  /// Attached later, after Firebase is configured.
  CloudBackupStore? cloud;

  bool get isCloudReady => cloud != null;

  // ---- Local serialization (works today, no Firebase) --------------------

  /// Gzipped JSON snapshot of every backup table (including tombstones).
  Future<Uint8List> exportBlob() async {
    final dump = await _db.dumpAll();
    final payload = {
      'magic': _magic,
      'version': _version,
      'createdAt': DateTime.now().toIso8601String(),
      'tables': dump,
    };
    final gz = gzip.encode(utf8.encode(jsonEncode(payload)));
    return Uint8List.fromList(gz);
  }

  /// Parse + merge a gzipped blob into the local DB (last-write-wins).
  Future<BackupSummary> importBlob(Uint8List bytes) async {
    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(utf8.decode(gzip.decode(bytes)))
          as Map<String, dynamic>;
    } catch (_) {
      throw const FormatException('File backup rusak atau bukan format finvanso.');
    }
    if (payload['magic'] != _magic) {
      throw const FormatException('Bukan file backup finvanso.');
    }
    final rawTables =
        (payload['tables'] as Map? ?? const {}).cast<String, dynamic>();
    final snapshot = <String, List<Map<String, dynamic>>>{};
    for (final t in LocalDatabase.backupTables) {
      snapshot[t] = (rawTables[t] as List? ?? const [])
          .whereType<Map>()
          .map((m) => m.cast<String, dynamic>())
          .toList();
    }
    final written = await _db.restoreMerge(snapshot);
    return BackupSummary(
      journals: written[LocalDatabase.tradingJournals] ?? 0,
      accounts: written[LocalDatabase.fundedAccounts] ?? 0,
      trades: written[LocalDatabase.fundedTrades] ?? 0,
    );
  }

  /// Count of active records in the local DB (for "X item akan di-backup").
  Future<BackupSummary> localSummary() async {
    final dump = await _db.dumpAll();
    int active(String t) =>
        dump[t]!.where((m) => m['deleted'] != true).length;
    return BackupSummary(
      journals: active(LocalDatabase.tradingJournals),
      accounts: active(LocalDatabase.fundedAccounts),
      trades: active(LocalDatabase.fundedTrades),
    );
  }

  // ---- Cloud (needs an attached CloudBackupStore) ------------------------

  Future<void> backupToCloud(String uid) async {
    final store = _requireCloud();
    final blob = await exportBlob();
    final s = await localSummary();
    await store.upload(uid, blob,
        meta: BackupMeta(createdAt: DateTime.now(), itemCount: s.total));
  }

  /// Returns null when the user has no cloud backup yet.
  Future<BackupSummary?> restoreFromCloud(String uid) async {
    final store = _requireCloud();
    final blob = await store.download(uid);
    if (blob == null) return null;
    return importBlob(blob);
  }

  Future<BackupMeta?> cloudBackupInfo(String uid) =>
      _requireCloud().metadata(uid);

  CloudBackupStore _requireCloud() {
    final store = cloud;
    if (store == null) {
      throw StateError(
          'Cloud backup belum aktif — Firebase belum dikonfigurasi.');
    }
    return store;
  }
}
