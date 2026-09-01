import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/funded_account.dart';
import '../../../models/funded_rule.dart';
import '../../../models/funded_trade.dart';
import '../../../services/funded_account_service.dart';
import '../../../services/funded_rules_engine.dart';
import '../../../services/funded_xlsx_exporter.dart';
import 'funded_account_form_page.dart';
import 'funded_trade_form_page.dart';
import 'funded_ui.dart';

class FundedAccountDetailPage extends StatefulWidget {
  final FundedAccount account;
  const FundedAccountDetailPage({super.key, required this.account});

  @override
  State<FundedAccountDetailPage> createState() =>
      _FundedAccountDetailPageState();
}

class _FundedAccountDetailPageState extends State<FundedAccountDetailPage> {
  final _service = FundedAccountService.instance;

  late FundedAccount _account;
  FundedDashboard? _dash;
  bool _loading = true;
  bool _exporting = false;
  bool _dirty = false; // whether to signal the home page to refresh

  @override
  void initState() {
    super.initState();
    _account = widget.account;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final acc = await _service.getAccountById(widget.account.id);
    final dash = await _service.getDashboard(widget.account.id);
    if (!mounted) return;
    setState(() {
      if (acc != null) _account = acc;
      _dash = dash;
      _loading = false;
    });
  }

  Future<void> _addTrade({FundedTrade? existing}) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FundedTradeFormPage(account: _account, existing: existing),
      ),
    );
    if (ok == true) {
      _dirty = true;
      await _load();
    }
  }

  Future<void> _editAccount() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FundedAccountFormPage(existing: _account),
      ),
    );
    if (ok == true) {
      _dirty = true;
      await _load();
    }
  }

  Future<void> _deleteAccount() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Fx.card(isDark),
        title: Text('Hapus akun?', style: TextStyle(color: Fx.text(isDark))),
        content: Text(
          'Semua trade pada "${_account.nickname}" juga akan dihapus.',
          style: TextStyle(color: Fx.subtext(isDark)),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Fx.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _service.deleteAccount(_account.id);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _export() async {
    final dash = _dash;
    if (dash == null) return;
    setState(() => _exporting = true);
    try {
      await FundedXlsxExporter.instance.exportAndShare(dash);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal ekspor: $e'), backgroundColor: Fx.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _deleteTrade(FundedTrade t) async {
    await _service.deleteTrade(t.id);
    _dirty = true;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Fx.text(isDark);
    final dash = _dash;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _dirty);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
          title: Text(_account.nickname,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              tooltip: 'Export .xlsx',
              onPressed: (_exporting || dash == null) ? null : _export,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.ios_share_rounded),
            ),
            PopupMenuButton<String>(
              color: Fx.card(isDark),
              icon: Icon(Icons.more_vert_rounded, color: textColor),
              onSelected: (v) {
                if (v == 'edit') _editAccount();
                if (v == 'delete') _deleteAccount();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit akun',
                        style: TextStyle(color: textColor))),
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus akun',
                        style: TextStyle(color: Fx.danger))),
              ],
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _addTrade(),
          backgroundColor: Fx.accent,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('Trade', style: TextStyle(color: Colors.white)),
        ),
        body: _loading || dash == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _headerCard(isDark, dash),
                    if (dash.accountFailed) ...[
                      const SizedBox(height: 12),
                      _failBanner(dash),
                    ],
                    const SizedBox(height: 12),
                    _bufferCard(isDark, dash),
                    const SizedBox(height: 12),
                    _kpiGrid(isDark, dash),
                    const SizedBox(height: 12),
                    _riskCard(isDark, dash),
                    const SizedBox(height: 12),
                    _consistencyCard(isDark, dash),
                    const SizedBox(height: 12),
                    _rulesCard(isDark, dash),
                    const SizedBox(height: 12),
                    _tradesSection(isDark, dash),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _headerCard(bool isDark, FundedDashboard d) {
    final accent = Fx.accountAccent(d);
    return FxCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(d.account.challenge.displayName,
                  style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
            const Spacer(),
            FxStatusChip(
              label: d.statusLabel,
              color: d.accountFailed ? Fx.danger : Fx.success,
              icon: d.accountFailed
                  ? Icons.cancel_rounded
                  : Icons.verified_rounded,
            ),
          ]),
          const SizedBox(height: 16),
          Text('Saldo Berjalan',
              style: TextStyle(color: Fx.subtext(isDark), fontSize: 13)),
          const SizedBox(height: 4),
          Text(Fx.usd(d.currentBalance),
              style: TextStyle(
                  color: Fx.text(isDark),
                  fontSize: 30,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(children: [
            Icon(
                d.netProfit >= 0
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: Fx.pnlColor(d.netProfit),
                size: 16),
            const SizedBox(width: 4),
            Text('${Fx.usdSigned(d.netProfit)} (${d.netProfitPct.toStringAsFixed(2)}%)',
                style: TextStyle(
                    color: Fx.pnlColor(d.netProfit),
                    fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('dari ${Fx.usd(d.startingBalance)}',
                style: TextStyle(color: Fx.subtext(isDark), fontSize: 12)),
          ]),
        ],
      ),
    );
  }

  Widget _failBanner(FundedDashboard d) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Fx.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Fx.danger.withValues(alpha: 0.4)),
      ),
      child: Row(children: [
        const Icon(Icons.gpp_bad_rounded, color: Fx.danger),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            d.failReason ?? 'Akun melanggar batas fatal.',
            style: const TextStyle(
                color: Fx.danger, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ]),
    );
  }

  Widget _kpiGrid(bool isDark, FundedDashboard d) {
    final items = [
      _Kpi('Win Rate', Fx.pct(d.winRate, digits: 0), Icons.percent_rounded,
          Fx.accent),
      _Kpi('Trade', '${d.totalTrades}', Icons.candlestick_chart_rounded,
          Fx.accent2),
      _Kpi(
          'Profit Factor',
          d.profitFactor.isFinite ? d.profitFactor.toStringAsFixed(2) : '∞',
          Icons.balance_rounded,
          Fx.teal),
      _Kpi('Hari Trading', '${d.tradingDays}', Icons.event_rounded,
          Fx.warning),
    ];
    return Row(
      children: items
          .map((k) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _kpiTile(isDark, k),
                ),
              ))
          .toList(),
    );
  }

  Widget _kpiTile(bool isDark, _Kpi k) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Fx.card(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Fx.border(isDark)),
      ),
      child: Column(children: [
        Icon(k.icon, color: k.color, size: 20),
        const SizedBox(height: 8),
        Text(k.value,
            style: TextStyle(
                color: Fx.text(isDark),
                fontWeight: FontWeight.bold,
                fontSize: 15)),
        const SizedBox(height: 2),
        Text(k.label,
            textAlign: TextAlign.center,
            style: TextStyle(color: Fx.subtext(isDark), fontSize: 10)),
      ]),
    );
  }

  /// Glanceable "how much room is left" panel: remaining daily-loss budget and
  /// remaining drawdown buffer in absolute money, answering "berapa lagi boleh
  /// rugi sebelum akun hangus".
  Widget _bufferCard(bool isDark, FundedDashboard d) {
    final double dailyLimit = d.dailyLossFloor.abs();
    final double lossToday = d.todayPnl < 0 ? -d.todayPnl : 0.0;
    final double dailyRoom =
        (dailyLimit - lossToday).clamp(0.0, dailyLimit).toDouble();
    final double dailyUsedPct =
        dailyLimit == 0 ? 0.0 : (lossToday / dailyLimit).clamp(0.0, 1.0).toDouble();

    final double ddTotal = d.startingBalance - d.drawdownFloor; // total allowed
    final double ddRoom =
        (d.currentBalance - d.drawdownFloor).clamp(0.0, double.infinity).toDouble();
    final double ddUsed = ddTotal <= 0
        ? 0.0
        : (d.startingBalance - d.currentBalance).clamp(0.0, ddTotal).toDouble();
    final double ddUsedPct =
        ddTotal <= 0 ? 0.0 : (ddUsed / ddTotal).clamp(0.0, 1.0).toDouble();

    Color roomColor(double usedPct, bool empty) {
      if (empty) return Fx.danger;
      if (usedPct >= 0.8) return Fx.danger;
      if (usedPct >= 0.5) return Fx.warning;
      return Fx.success;
    }

    final dailyColor =
        roomColor(dailyUsedPct, dailyLimit > 0 && dailyRoom <= 0);
    final ddColor = roomColor(ddUsedPct, d.accountFailed && ddRoom <= 0);

    return FxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
              isDark, Icons.health_and_safety_rounded, 'Sisa Ruang Risiko'),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _bufferTile(isDark, 'Sisa Loss Hari Ini', dailyRoom,
                  'budget ${Fx.usd(dailyLimit)}', dailyUsedPct, dailyColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _bufferTile(isDark, 'Sisa Buffer Drawdown', ddRoom,
                  'lantai ${Fx.usd(d.drawdownFloor)}', ddUsedPct, ddColor),
            ),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Fx.subCard(isDark),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(
                  d.accountFailed
                      ? Icons.gpp_bad_rounded
                      : Icons.tips_and_updates_rounded,
                  color: d.accountFailed ? Fx.danger : Fx.accent,
                  size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  d.accountFailed
                      ? 'Akun sudah melanggar batas — ruang risiko habis.'
                      : 'Kamu masih boleh rugi ${Fx.usd(dailyRoom)} lagi hari ini, '
                          'dan ${Fx.usd(ddRoom)} lagi sebelum akun hangus.',
                  style: TextStyle(
                      color: Fx.subtext(isDark), fontSize: 12, height: 1.4),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _bufferTile(bool isDark, String label, double amount, String sub,
      double usedPct, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: Fx.subtext(isDark),
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(Fx.usd(amount),
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FxMeter(value: usedPct, color: color),
          const SizedBox(height: 6),
          Text('${(usedPct * 100).toStringAsFixed(0)}% terpakai • $sub',
              style: TextStyle(color: Fx.subtext(isDark), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _riskCard(bool isDark, FundedDashboard d) {
    // Daily: today's usage of the loss budget.
    final dailyUsage = (d.todayPnl < 0 && d.dailyLossFloor < 0)
        ? (d.todayPnl / d.dailyLossFloor).clamp(0.0, 1.0)
        : 0.0;
    final ddUsage = (d.netProfit < 0)
        ? (d.netProfit / (d.drawdownFloor - d.startingBalance)).clamp(0.0, 1.0)
        : 0.0;

    return FxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(isDark, Icons.shield_rounded, 'Batas Risiko'),
          const SizedBox(height: 14),
          _meterRow(
            isDark,
            'Daily Loss (hari ini)',
            '${Fx.usdSigned(d.todayPnl)} / ${Fx.usd(d.dailyLossFloor)}',
            dailyUsage,
            dailyUsage >= 0.8 ? Fx.danger : Fx.warning,
          ),
          const SizedBox(height: 14),
          _meterRow(
            isDark,
            'Overall Drawdown',
            '${Fx.usd(d.currentBalance)} / lantai ${Fx.usd(d.drawdownFloor)}',
            ddUsage,
            ddUsage >= 0.8 ? Fx.danger : Fx.accent,
          ),
          const SizedBox(height: 10),
          Text('Saldo terendah tercatat: ${Fx.usd(d.lowestBalance)}',
              style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _meterRow(bool isDark, String label, String value, double usage,
      Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(label,
              style: TextStyle(
                  color: Fx.text(isDark),
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('${(usage * 100).toStringAsFixed(0)}%',
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        FxMeter(value: usage, color: color),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
      ],
    );
  }

  Widget _consistencyCard(bool isDark, FundedDashboard d) {
    return FxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(isDark, Icons.insights_rounded, 'Konsistensi & Payout'),
          const SizedBox(height: 14),
          _meterRow(
            isDark,
            'Best Day Share (max ${Fx.pct(d.consistencyCap, digits: 0)})',
            'Hari terbaik ${Fx.usd(d.bestDayProfit)} • share ${Fx.pct(d.bestDayShare)}',
            d.consistencyCap == 0 ? 0 : (d.bestDayShare / d.consistencyCap),
            d.consistencyOk ? Fx.success : Fx.warning,
          ),
          const SizedBox(height: 14),
          Row(children: [
            FxStatusChip(
              label: d.consistencyOk
                  ? 'ELIGIBLE (≤${Fx.pct(d.consistencyCap, digits: 0)})'
                  : 'NON-ELIGIBLE',
              color: d.consistencyOk ? Fx.success : Fx.warning,
            ),
            const SizedBox(width: 8),
            FxStatusChip(
              label: d.payoutReady ? 'READY FOR PAYOUT' : 'PENDING',
              color: d.payoutReady ? Fx.success : Colors.blueGrey,
            ),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Fx.subCard(isDark),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Icon(Icons.savings_rounded, color: Fx.success, size: 20),
              const SizedBox(width: 10),
              Text('Estimasi Payout (${(d.profitSplitTrader * 100).toInt()}%)',
                  style: TextStyle(color: Fx.subtext(isDark), fontSize: 13)),
              const Spacer(),
              Text(Fx.usd(d.estPayoutTrader),
                  style: TextStyle(
                      color: Fx.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _rulesCard(bool isDark, FundedDashboard d) {
    return FxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(isDark, Icons.rule_rounded, 'Status Aturan'),
          const SizedBox(height: 8),
          ...d.ruleEvals.map((e) => _ruleRow(isDark, e)),
        ],
      ),
    );
  }

  Widget _ruleRow(bool isDark, RuleEvaluation e) {
    final color = Fx.statusColor(e.status);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Fx.statusIcon(e.status), color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(e.rule.label,
                        style: TextStyle(
                            color: Fx.text(isDark),
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                  FxStatusChip(
                      label: e.rule.type.label, color: color),
                ]),
                const SizedBox(height: 2),
                Text(e.detail,
                    style:
                        TextStyle(color: Fx.subtext(isDark), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tradesSection(bool isDark, FundedDashboard d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(children: [
            Text('Riwayat Trade',
                style: TextStyle(
                    color: Fx.text(isDark),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const Spacer(),
            Text('${d.trades.length} trade',
                style: TextStyle(color: Fx.subtext(isDark), fontSize: 12)),
          ]),
        ),
        if (d.trades.isEmpty)
          FxCard(
            child: Column(children: [
              Icon(Icons.receipt_long_rounded,
                  color: Fx.subtext(isDark), size: 40),
              const SizedBox(height: 8),
              Text('Belum ada trade. Tap tombol "Trade" untuk mencatat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Fx.subtext(isDark))),
            ]),
          )
        else
          ...d.trades.map((t) => _tradeTile(isDark, d, t)),
      ],
    );
  }

  Widget _tradeTile(bool isDark, FundedDashboard d, FundedTrade t) {
    final check = d.tradeChecks.firstWhere(
      (c) => c.trade.id == t.id,
      orElse: () =>
          TradeCheck(trade: t, durationViolation: false, riskViolation: false),
    );
    final isBuy = t.orderType.toUpperCase() == 'BUY';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FxCard(
        padding: const EdgeInsets.all(14),
        onTap: () => _addTrade(existing: t),
        child: Column(
          children: [
            Row(children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isBuy ? Fx.success : Fx.danger)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(t.orderType.toUpperCase(),
                    style: TextStyle(
                        color: isBuy ? Fx.success : Fx.danger,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(t.symbol.toUpperCase(),
                  style: TextStyle(
                      color: Fx.text(isDark), fontWeight: FontWeight.bold)),
              const Spacer(),
              Text(t.isOpen ? 'OPEN' : Fx.usdSigned(t.netPl),
                  style: TextStyle(
                      color: t.isOpen
                          ? Fx.subtext(isDark)
                          : Fx.pnlColor(t.netPl),
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.schedule_rounded,
                  size: 13, color: Fx.subtext(isDark)),
              const SizedBox(width: 4),
              Text(DateFormat('dd MMM • HH:mm').format(t.entryTime),
                  style:
                      TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
              const SizedBox(width: 10),
              Text(
                  t.durationSec == null
                      ? 'open'
                      : '${t.durationSec}s • ${t.lotSize} lot',
                  style:
                      TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
              const Spacer(),
              if (check.durationViolation)
                _miniFlag('<2min', Fx.warning),
              if (check.riskViolation) ...[
                const SizedBox(width: 4),
                _miniFlag('>risk', Fx.warning),
              ],
              IconButton(
                onPressed: () => _deleteTrade(t),
                icon: Icon(Icons.delete_outline_rounded,
                    size: 18, color: Fx.subtext(isDark)),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.only(left: 8),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _miniFlag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 9, fontWeight: FontWeight.bold)),
      );

  Widget _cardTitle(bool isDark, IconData icon, String title) => Row(
        children: [
          Icon(icon, color: Fx.accent, size: 18),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  color: Fx.text(isDark),
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
        ],
      );
}

class _Kpi {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _Kpi(this.label, this.value, this.icon, this.color);
}
