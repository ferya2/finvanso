import '../models/trading_journal.dart';
import 'local_database.dart';
import 'sheet_sync_service.dart';

/// Trading-journal CRUD backed by SQLite ([LocalDatabase]). Public API is
/// unchanged from the previous SharedPreferences implementation, plus the same
/// fire-and-forget Google-Sheet sync on save/delete.
class TradingJournalService {
  static const String _table = LocalDatabase.tradingJournals;

  final SheetSyncService _sync = SheetSyncService.instance;
  final LocalDatabase _db = LocalDatabase.instance;

  /// Read all entries (includes soft-deleted tombstones).
  Future<List<TradingJournal>> _readRaw() async {
    final rows = await _db.readAll(_table);
    return rows.map(TradingJournal.fromJson).toList();
  }

  /// All non-deleted entries, newest first. Empty when nothing is saved.
  Future<List<TradingJournal>> getJournals() async {
    final raw = await _readRaw();
    final active = raw.where((j) => !j.deleted).toList()
      ..sort((a, b) => b.entryDate.compareTo(a.entryDate));
    return active;
  }

  /// Returns a single journal by id (excluding deleted), or null.
  Future<TradingJournal?> getById(String id) async {
    final map = await _db.readById(_table, id);
    if (map == null) return null;
    final j = TradingJournal.fromJson(map);
    return j.deleted ? null : j;
  }

  Future<void> saveJournal(TradingJournal journal) async {
    final stamped = journal.copyWith(updatedAt: DateTime.now());
    await _db.upsert(_table, stamped.toJson());

    // Fire-and-forget push to spreadsheet if sync is configured.
    if (await _sync.isConfigured) {
      _sync.pushQuiet([stamped]);
    }
  }

  Future<void> deleteJournal(String id) async {
    final map = await _db.readById(_table, id);
    if (map == null) return;
    final existing = TradingJournal.fromJson(map);

    if (await _sync.isConfigured) {
      // Keep a tombstone so the delete propagates on the next merge.
      final tombstone =
          existing.copyWith(deleted: true, updatedAt: DateTime.now());
      await _db.upsert(_table, tombstone.toJson());
      _sync.pushQuiet([tombstone]);
    } else {
      // No sync: remove permanently.
      await _db.hardDelete(_table, id);
    }
  }

  /// Two-way sync: pull remote, merge by newest updatedAt, persist, push back.
  Future<SheetSyncResult> fullSync() async {
    if (!await _sync.isConfigured) {
      return const SheetSyncResult(ok: false, message: 'Sync belum diatur.');
    }
    final pullResult = await _sync.testConnection();
    if (!pullResult.ok) return pullResult;

    final localAll = await _readRaw();
    final merged = _sync.mergeByNewest(localAll, pullResult.remoteEntries);

    for (final entry in merged) {
      await _db.upsert(_table, entry.toJson());
    }

    final pushResult = await _sync.push(merged);
    if (!pushResult.ok) {
      return SheetSyncResult(
        ok: true,
        message: 'Pull OK, push gagal: ${pushResult.message}',
      );
    }
    return SheetSyncResult(
      ok: true,
      message:
          'Sinkron selesai (${merged.where((e) => !e.deleted).length} entri).',
    );
  }

  // Statistics
  Future<Map<String, dynamic>> getStatistics() async {
    final journals = await getJournals();
    final closedTrades = journals.where((j) => j.status != 'open').toList();

    if (closedTrades.isEmpty) {
      return {
        'totalTrades': 0,
        'winRate': 0.0,
        'wins': 0,
        'losses': 0,
        'breakeven': 0,
        'avgRR': 0.0,
        'totalR': 0.0,
      };
    }

    final wins = closedTrades.where((j) => j.status == 'win').length;
    final losses = closedTrades.where((j) => j.status == 'loss').length;
    final breakeven = closedTrades.where((j) => j.status == 'breakeven').length;

    double totalR = 0;
    for (final trade in closedTrades) {
      if (trade.profitLossR != null) {
        totalR += trade.profitLossR!;
      }
    }

    final avgRR = journals.map((j) => j.riskRewardRatio).reduce((a, b) => a + b) /
        journals.length;

    return {
      'totalTrades': closedTrades.length,
      'winRate':
          closedTrades.isNotEmpty ? (wins / closedTrades.length) * 100 : 0.0,
      'wins': wins,
      'losses': losses,
      'breakeven': breakeven,
      'avgRR': avgRR,
      'totalR': totalR,
    };
  }

  String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
