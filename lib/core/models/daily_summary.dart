import 'trading_journal.dart';

class DailySummary {
  final DateTime date; // normalized to day (00:00)
  final List<TradingJournal> entries;
  final double dailyTarget;
  final double maxDailyLoss;

  const DailySummary({
    required this.date,
    required this.entries,
    required this.dailyTarget,
    required this.maxDailyLoss,
  });

  int get entryCount => entries.length;

  int get wins => entries.where((e) => e.status == 'win').length;
  int get losses => entries.where((e) => e.status == 'loss').length;
  int get breakeven => entries.where((e) => e.status == 'breakeven').length;
  int get closedCount => wins + losses + breakeven;

  /// Win rate over closed trades (0–100).
  double get winRate => closedCount == 0 ? 0 : (wins / closedCount) * 100;

  /// Sum of realized P/L (account currency), sign normalized by trade status
  /// so losses subtract and wins add. Trades without a value count as 0.
  double get profitHarian =>
      entries.fold(0.0, (sum, e) => sum + e.signedProfitLoss);

  /// Largest floating drawdown reported across the day's trades.
  double get floatingMax => entries.fold(
        0.0,
        (max, e) => (e.floatingMax ?? 0) > max ? (e.floatingMax ?? 0) : max,
      );

  bool get targetHit => profitHarian >= dailyTarget && dailyTarget > 0;

  bool get maxLossExceeded =>
      maxDailyLoss > 0 && profitHarian <= -maxDailyLoss;

  /// Group a flat list of journals into per-day summaries, newest day first.
  static List<DailySummary> groupByDay(
    List<TradingJournal> journals, {
    required double dailyTarget,
    required double maxDailyLoss,
  }) {
    final map = <String, List<TradingJournal>>{};
    for (final j in journals) {
      final key =
          '${j.entryDate.year}-${j.entryDate.month}-${j.entryDate.day}';
      map.putIfAbsent(key, () => []).add(j);
    }

    final summaries = map.entries.map((e) {
      final first = e.value.first.entryDate;
      return DailySummary(
        date: DateTime(first.year, first.month, first.day),
        entries: e.value..sort((a, b) => b.entryDate.compareTo(a.entryDate)),
        dailyTarget: dailyTarget,
        maxDailyLoss: maxDailyLoss,
      );
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return summaries;
  }
}
