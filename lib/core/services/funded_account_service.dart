import '../models/funded_account.dart';
import '../models/funded_trade.dart';
import 'funded_rules_engine.dart';
import 'local_database.dart';

/// Persistence for the Funded Traders module, backed by SQLite
/// ([LocalDatabase]). Accounts and trades keep soft-delete tombstones +
/// updatedAt so backup/restore and a future cloud sync can reconcile by
/// last-write-wins. Public API is unchanged.
class FundedAccountService {
  FundedAccountService._();
  static final FundedAccountService instance = FundedAccountService._();

  static const _accounts = LocalDatabase.fundedAccounts;
  static const _trades = LocalDatabase.fundedTrades;

  final LocalDatabase _db = LocalDatabase.instance;
  final FundedRulesEngine _engine = const FundedRulesEngine();

  // ---- Accounts ----------------------------------------------------------

  /// Active (non-deleted) accounts, newest start date first.
  Future<List<FundedAccount>> getAccounts() async {
    final rows = await _db.readAll(_accounts);
    final active = rows
        .map(FundedAccount.fromJson)
        .where((a) => !a.deleted)
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return active;
  }

  Future<FundedAccount?> getAccountById(String id) async {
    final map = await _db.readById(_accounts, id);
    if (map == null) return null;
    final a = FundedAccount.fromJson(map);
    return a.deleted ? null : a;
  }

  Future<void> saveAccount(FundedAccount account) async {
    final stamped = account.copyWith(updatedAt: DateTime.now());
    await _db.upsert(_accounts, stamped.toJson());
  }

  /// Soft-delete the account and all of its trades.
  Future<void> deleteAccount(String id) async {
    final accMap = await _db.readById(_accounts, id);
    if (accMap != null) {
      final acc = FundedAccount.fromJson(accMap)
          .copyWith(deleted: true, updatedAt: DateTime.now());
      await _db.upsert(_accounts, acc.toJson());
    }
    final tradeRows = await _db.readByAccount(_trades, id);
    for (final row in tradeRows) {
      final t = FundedTrade.fromJson(row);
      if (t.deleted) continue;
      final tombstone = t.copyWith(deleted: true, updatedAt: DateTime.now());
      await _db.upsert(_trades, tombstone.toJson(), accountId: t.accountId);
    }
  }

  // ---- Trades ------------------------------------------------------------

  /// Active trades for an account, newest entry first.
  Future<List<FundedTrade>> getTrades(String accountId) async {
    final rows = await _db.readByAccount(_trades, accountId);
    final active = rows
        .map(FundedTrade.fromJson)
        .where((t) => !t.deleted)
        .toList()
      ..sort((a, b) => b.entryTime.compareTo(a.entryTime));
    return active;
  }

  Future<FundedTrade?> getTradeById(String id) async {
    final map = await _db.readById(_trades, id);
    if (map == null) return null;
    final t = FundedTrade.fromJson(map);
    return t.deleted ? null : t;
  }

  Future<void> saveTrade(FundedTrade trade) async {
    final stamped = trade.copyWith(updatedAt: DateTime.now());
    await _db.upsert(_trades, stamped.toJson(), accountId: stamped.accountId);
  }

  Future<void> deleteTrade(String id) async {
    final map = await _db.readById(_trades, id);
    if (map == null) return;
    final t = FundedTrade.fromJson(map)
        .copyWith(deleted: true, updatedAt: DateTime.now());
    await _db.upsert(_trades, t.toJson(), accountId: t.accountId);
  }

  // ---- Dashboard ---------------------------------------------------------

  /// Load an account + its trades and run the rules engine.
  Future<FundedDashboard?> getDashboard(String accountId) async {
    final account = await getAccountById(accountId);
    if (account == null) return null;
    final trades = await getTrades(accountId);
    return _engine.evaluate(account, trades);
  }

  FundedDashboard buildDashboard(
          FundedAccount account, List<FundedTrade> trades) =>
      _engine.evaluate(account, trades);
}
