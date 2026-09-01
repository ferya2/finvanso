import '../models/funded_account.dart';
import '../models/funded_rule.dart';
import '../models/funded_trade.dart';

/// One calendar day's aggregate for an account.
class DayAggregate {
  final DateTime date;
  final double netPl;
  final int trades;
  const DayAggregate({
    required this.date,
    required this.netPl,
    required this.trades,
  });
}

/// Per-trade behavioral check result (duration + risk sizing).
class TradeCheck {
  final FundedTrade trade;
  final bool durationViolation;
  final bool riskViolation;
  const TradeCheck({
    required this.trade,
    required this.durationViolation,
    required this.riskViolation,
  });

  bool get hasViolation => durationViolation || riskViolation;
}

/// The full computed state of a funded account — the single source of truth
/// that the dashboard UI and the spreadsheet exporter both read from.
class FundedDashboard {
  final FundedAccount account;
  final List<FundedTrade> trades; // active, sorted by entryTime

  final double startingBalance;
  final double currentBalance;
  final double netProfit;
  final double netProfitPct;
  final double todayPnl;

  final double dailyLossFloor; // negative
  final double drawdownFloor; // absolute balance floor
  final double lowestBalance;

  final int totalTrades;
  final int wins;
  final int losses;
  final int breakevens;
  final int openTrades;
  final double winRate; // 0..1
  final double profitFactor;
  final double expectancy;
  final double avgWin;
  final double avgLoss;

  final bool accountFailed;
  final String? failReason;

  // Consistency / payout
  final double bestDayProfit;
  final double bestDayShare; // bestDay / cumulativeProfit
  final double consistencyCap;
  final bool consistencyOk;
  final int tradingDays;
  final bool payoutReady;
  final double profitSplitTrader;
  final double estPayoutTrader;

  final List<RuleEvaluation> ruleEvals;
  final List<TradeCheck> tradeChecks;
  final List<DayAggregate> dayAggregates; // sorted by date asc

  const FundedDashboard({
    required this.account,
    required this.trades,
    required this.startingBalance,
    required this.currentBalance,
    required this.netProfit,
    required this.netProfitPct,
    required this.todayPnl,
    required this.dailyLossFloor,
    required this.drawdownFloor,
    required this.lowestBalance,
    required this.totalTrades,
    required this.wins,
    required this.losses,
    required this.breakevens,
    required this.openTrades,
    required this.winRate,
    required this.profitFactor,
    required this.expectancy,
    required this.avgWin,
    required this.avgLoss,
    required this.accountFailed,
    required this.failReason,
    required this.bestDayProfit,
    required this.bestDayShare,
    required this.consistencyCap,
    required this.consistencyOk,
    required this.tradingDays,
    required this.payoutReady,
    required this.profitSplitTrader,
    required this.estPayoutTrader,
    required this.ruleEvals,
    required this.tradeChecks,
    required this.dayAggregates,
  });

  /// Effective status label, engine breach overrides the stored status.
  String get statusLabel {
    if (accountFailed) return 'Failed';
    switch (account.status) {
      case 'passed':
        return 'Passed';
      case 'payout':
        return 'Payout';
      default:
        return 'Active';
    }
  }
}

/// Evaluates an account + its trades against the account's snapshot rules.
///
/// Rules are dispatched by [FundedRule.evaluatorKey]. Adding a rule that
/// reuses an existing evaluator is pure config; a genuinely new check adds a
/// branch in [_evaluateRule].
class FundedRulesEngine {
  const FundedRulesEngine();

  FundedDashboard evaluate(FundedAccount account, List<FundedTrade> allTrades) {
    final trades = allTrades
        .where((t) => !t.deleted && t.accountId == account.id)
        .toList()
      ..sort((a, b) => a.entryTime.compareTo(b.entryTime));

    final closed = trades.where((t) => !t.isOpen).toList();
    final start = account.startingBalance;

    // Balance & running lowest (realized equity).
    final ordered = [...trades]
      ..sort((a, b) => (a.closeTime ?? a.entryTime)
          .compareTo(b.closeTime ?? b.entryTime));
    double running = start;
    double lowest = start;
    for (final t in ordered) {
      running += t.netPl;
      if (running < lowest) lowest = running;
    }
    final currentBalance = start + trades.fold<double>(0, (s, t) => s + t.netPl);
    final netProfit = currentBalance - start;
    final netProfitPct = start == 0 ? 0.0 : (netProfit / start) * 100;

    // Day aggregates.
    final byDay = <DateTime, List<FundedTrade>>{};
    for (final t in trades) {
      byDay.putIfAbsent(t.tradeDate, () => []).add(t);
    }
    final dayAggregates = byDay.entries
        .map((e) => DayAggregate(
              date: e.key,
              netPl: e.value.fold<double>(0, (s, t) => s + t.netPl),
              trades: e.value.length,
            ))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayPnl = dayAggregates
        .where((d) => d.date == today)
        .fold<double>(0, (s, d) => s + d.netPl);

    double worstDay = 0;
    double bestDayProfit = 0;
    for (final d in dayAggregates) {
      if (d.netPl < worstDay) worstDay = d.netPl;
      if (d.netPl > bestDayProfit) bestDayProfit = d.netPl;
    }

    // Rule thresholds.
    final ch = account.challenge;
    final dailyFloor = ch.dailyLossLimit ?? -(start * 0.05);
    final overallLoss = ch.overallMaxLoss ?? -(start * 0.10);
    final drawdownFloor = start + overallLoss;
    final cap = ch.consistencyCap ?? 0.20;

    // Win/loss stats.
    int wins = 0, losses = 0, be = 0;
    double sumWins = 0, sumLosses = 0;
    for (final t in closed) {
      if (t.netPl > 0) {
        wins++;
        sumWins += t.netPl;
      } else if (t.netPl < 0) {
        losses++;
        sumLosses += t.netPl; // negative
      } else {
        be++;
      }
    }
    final decisive = wins + losses;
    final winRate = decisive == 0 ? 0.0 : wins / decisive;
    final profitFactor =
        sumLosses == 0 ? (sumWins > 0 ? double.infinity : 0.0) : sumWins / sumLosses.abs();
    final expectancy = closed.isEmpty ? 0.0 : netProfit / closed.length;
    final avgWin = wins == 0 ? 0.0 : sumWins / wins;
    final avgLoss = losses == 0 ? 0.0 : sumLosses / losses;

    // Failure detection.
    final dailyBreached = worstDay <= dailyFloor && dailyFloor < 0;
    final drawdownBreached = lowest <= drawdownFloor + 0.0001;
    final accountFailed = dailyBreached || drawdownBreached;
    String? failReason;
    if (drawdownBreached) {
      failReason =
          'Overall Max Loss tersentuh — saldo terendah menyentuh lantai drawdown.';
    } else if (dailyBreached) {
      failReason = 'Daily Loss Limit terlewati pada salah satu hari trading.';
    }

    // Consistency / payout.
    final cumulative = netProfit;
    final bestDayShare =
        cumulative > 0 ? (bestDayProfit / cumulative) : 0.0;
    final consistencyOk = cumulative > 0 && bestDayShare <= cap;
    final tradingDays = dayAggregates.length;
    final payoutReady = !accountFailed && cumulative > 0 && bestDayShare <= cap;
    final split = ch.profitSplitTrader;
    final estPayout = cumulative > 0 ? cumulative * split : 0.0;

    // Per-trade checks.
    final riskLimit = ch.maxRiskPerTrade;
    final minDur = ch.minTradeDurationSec;
    final tradeChecks = trades.map((t) {
      final durV = !t.isOpen &&
          minDur != null &&
          t.durationSec != null &&
          t.durationSec! < minDur;
      final riskV = riskLimit != null && t.netPl.abs() > riskLimit;
      return TradeCheck(
        trade: t,
        durationViolation: durV,
        riskViolation: riskV,
      );
    }).toList();

    // Rule evaluations (one per challenge rule).
    final ctx = _EvalContext(
      todayPnl: todayPnl,
      worstDay: worstDay,
      dailyFloor: dailyFloor,
      currentDrawdown: netProfit,
      overallLoss: overallLoss,
      lowestBalance: lowest,
      drawdownFloor: drawdownFloor,
      closed: closed,
      cumulativeProfit: cumulative,
      bestDayShare: bestDayShare,
      tradingDays: tradingDays,
    );
    final ruleEvals =
        ch.rules.map((r) => _evaluateRule(r, ctx)).toList();

    return FundedDashboard(
      account: account,
      trades: trades,
      startingBalance: start,
      currentBalance: currentBalance,
      netProfit: netProfit,
      netProfitPct: netProfitPct.toDouble(),
      todayPnl: todayPnl,
      dailyLossFloor: dailyFloor,
      drawdownFloor: drawdownFloor,
      lowestBalance: lowest,
      totalTrades: trades.length,
      wins: wins,
      losses: losses,
      breakevens: be,
      openTrades: trades.where((t) => t.isOpen).length,
      winRate: winRate,
      profitFactor: profitFactor,
      expectancy: expectancy,
      avgWin: avgWin,
      avgLoss: avgLoss,
      accountFailed: accountFailed,
      failReason: failReason,
      bestDayProfit: bestDayProfit,
      bestDayShare: bestDayShare,
      consistencyCap: cap,
      consistencyOk: consistencyOk,
      tradingDays: tradingDays,
      payoutReady: payoutReady,
      profitSplitTrader: split,
      estPayoutTrader: estPayout,
      ruleEvals: ruleEvals,
      tradeChecks: tradeChecks,
      dayAggregates: dayAggregates,
    );
  }

  RuleEvaluation _evaluateRule(FundedRule r, _EvalContext c) {
    switch (r.evaluatorKey) {
      case 'perDayLoss':
        return _perDayLoss(r, c);
      case 'staticDrawdown':
        return _staticDrawdown(r, c);
      case 'maxRiskPerTrade':
        return _maxRisk(r, c);
      case 'minTradeDuration':
        return _minDuration(r, c);
      case 'bestDayConsistency':
        return _consistency(r, c);
      case 'minTradingDays':
        return _minTradingDays(r, c);
      default:
        return RuleEvaluation(
          rule: r,
          status: RuleStatus.info,
          detail: 'Evaluator "${r.evaluatorKey}" belum didukung.',
        );
    }
  }

  RuleEvaluation _perDayLoss(FundedRule r, _EvalContext c) {
    final limit = c.dailyFloor; // negative
    final breached = c.worstDay <= limit && limit < 0;
    final todayUsage =
        (c.todayPnl < 0 && limit < 0) ? (c.todayPnl / limit).clamp(0.0, 1.0) : 0.0;
    RuleStatus status;
    if (breached) {
      status = RuleStatus.breached;
    } else if (todayUsage >= 0.8) {
      status = RuleStatus.warning;
    } else {
      status = RuleStatus.pass;
    }
    final detail = breached
        ? 'Pernah terlewati (hari terburuk ${_usd(c.worstDay)} dari batas ${_usd(limit)}).'
        : 'Hari ini ${_usd(c.todayPnl)} dari batas ${_usd(limit)}.';
    return RuleEvaluation(
      rule: r,
      status: status,
      detail: detail,
      currentValue: c.todayPnl,
      limitValue: limit,
      progress: todayUsage,
    );
  }

  RuleEvaluation _staticDrawdown(FundedRule r, _EvalContext c) {
    final limit = c.overallLoss; // negative
    final breached = c.lowestBalance <= c.drawdownFloor + 0.0001;
    final usage = (c.currentDrawdown < 0 && limit < 0)
        ? (c.currentDrawdown / limit).clamp(0.0, 1.0)
        : 0.0;
    RuleStatus status;
    if (breached) {
      status = RuleStatus.breached;
    } else if (usage >= 0.8) {
      status = RuleStatus.warning;
    } else {
      status = RuleStatus.pass;
    }
    final detail = breached
        ? 'Lantai drawdown ${_usd(c.drawdownFloor)} tersentuh.'
        : 'Drawdown ${_usd(c.currentDrawdown)} dari batas ${_usd(limit)} (lantai ${_usd(c.drawdownFloor)}).';
    return RuleEvaluation(
      rule: r,
      status: status,
      detail: detail,
      currentValue: c.currentDrawdown,
      limitValue: limit,
      progress: usage,
    );
  }

  RuleEvaluation _maxRisk(FundedRule r, _EvalContext c) {
    final limit = r.threshold ?? 0;
    final offenders =
        c.closed.where((t) => t.netPl.abs() > limit).length;
    final status = offenders > 0 ? RuleStatus.warning : RuleStatus.pass;
    final detail = offenders > 0
        ? '$offenders trade melampaui risiko ${_usd(limit)} per transaksi.'
        : 'Semua trade dalam batas risiko ${_usd(limit)}.';
    return RuleEvaluation(
      rule: r,
      status: status,
      detail: detail,
      currentValue: offenders.toDouble(),
      limitValue: limit,
    );
  }

  RuleEvaluation _minDuration(FundedRule r, _EvalContext c) {
    final limit = (r.threshold ?? 0).toInt();
    final offenders = c.closed
        .where((t) => t.durationSec != null && t.durationSec! < limit)
        .length;
    final status = offenders > 0 ? RuleStatus.warning : RuleStatus.pass;
    final detail = offenders > 0
        ? '$offenders trade di bawah durasi minimal ${limit}s.'
        : 'Semua trade menahan posisi minimal ${limit}s.';
    return RuleEvaluation(
      rule: r,
      status: status,
      detail: detail,
      currentValue: offenders.toDouble(),
      limitValue: limit.toDouble(),
    );
  }

  RuleEvaluation _consistency(FundedRule r, _EvalContext c) {
    final cap = r.threshold ?? 0.20;
    if (c.cumulativeProfit <= 0) {
      return RuleEvaluation(
        rule: r,
        status: RuleStatus.info,
        detail: 'Belum ada profit untuk dinilai konsistensinya.',
        currentValue: 0,
        limitValue: cap,
        progress: 0,
      );
    }
    final share = c.bestDayShare;
    final ok = share <= cap;
    final detail = ok
        ? 'Hari terbaik ${_pct(share)} dari total profit (≤ ${_pct(cap)}).'
        : 'Hari terbaik ${_pct(share)} melebihi batas ${_pct(cap)} — payout tertahan.';
    return RuleEvaluation(
      rule: r,
      status: ok ? RuleStatus.pass : RuleStatus.warning,
      detail: detail,
      currentValue: share,
      limitValue: cap,
      progress: (share / cap).clamp(0.0, 1.0),
    );
  }

  RuleEvaluation _minTradingDays(FundedRule r, _EvalContext c) {
    final need = (r.threshold ?? 0).toInt();
    final ok = c.tradingDays >= need;
    return RuleEvaluation(
      rule: r,
      status: ok ? RuleStatus.pass : RuleStatus.info,
      detail: ok
          ? 'Sudah ${c.tradingDays} hari trading (min $need).'
          : 'Baru ${c.tradingDays} dari $need hari trading minimal.',
      currentValue: c.tradingDays.toDouble(),
      limitValue: need.toDouble(),
      progress: need == 0 ? 1 : (c.tradingDays / need).clamp(0.0, 1.0),
    );
  }
}

class _EvalContext {
  final double todayPnl;
  final double worstDay;
  final double dailyFloor;
  final double currentDrawdown;
  final double overallLoss;
  final double lowestBalance;
  final double drawdownFloor;
  final List<FundedTrade> closed;
  final double cumulativeProfit;
  final double bestDayShare;
  final int tradingDays;

  const _EvalContext({
    required this.todayPnl,
    required this.worstDay,
    required this.dailyFloor,
    required this.currentDrawdown,
    required this.overallLoss,
    required this.lowestBalance,
    required this.drawdownFloor,
    required this.closed,
    required this.cumulativeProfit,
    required this.bestDayShare,
    required this.tradingDays,
  });
}

String _usd(double v) {
  final sign = v < 0 ? '-' : '';
  return '$sign\$${v.abs().toStringAsFixed(2)}';
}

String _pct(double fraction) => '${(fraction * 100).toStringAsFixed(1)}%';
