import 'package:flutter/material.dart';

import '../../../models/funded_account.dart';
import '../../../services/funded_account_service.dart';
import '../../../services/funded_rules_engine.dart';
import 'funded_account_detail_page.dart';
import 'funded_account_form_page.dart';
import 'funded_ui.dart';

/// Entry screen for the Funded Traders module: a list of the trader's funded
/// accounts with a live status/health summary for each.
class FundedHomePage extends StatefulWidget {
  const FundedHomePage({super.key});

  @override
  State<FundedHomePage> createState() => _FundedHomePageState();
}

class _FundedHomePageState extends State<FundedHomePage> {
  final _service = FundedAccountService.instance;

  bool _loading = true;
  List<FundedDashboard> _dashboards = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final accounts = await _service.getAccounts();
    final dashboards = <FundedDashboard>[];
    for (final a in accounts) {
      final trades = await _service.getTrades(a.id);
      dashboards.add(_service.buildDashboard(a, trades));
    }
    if (!mounted) return;
    setState(() {
      _dashboards = dashboards;
      _loading = false;
    });
  }

  Future<void> _newAccount() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FundedAccountFormPage()),
    );
    if (ok == true) _load();
  }

  Future<void> _open(FundedAccount account) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FundedAccountDetailPage(account: account),
      ),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Fx.text(isDark);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text('Funded Traders',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newAccount,
        backgroundColor: Fx.accent,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Akun', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _dashboards.isEmpty
                  ? _emptyState(isDark)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      children: [
                        _portfolioBar(isDark),
                        const SizedBox(height: 12),
                        ..._dashboards.map((d) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _accountCard(isDark, d),
                            )),
                      ],
                    ),
            ),
    );
  }

  Widget _portfolioBar(bool isDark) {
    final totalNet =
        _dashboards.fold<double>(0, (s, d) => s + d.netProfit);
    final active =
        _dashboards.where((d) => !d.accountFailed).length;
    final payoutReady = _dashboards.where((d) => d.payoutReady).length;
    return FxCard(
      child: Row(
        children: [
          _stat(isDark, 'Total Net P/L', Fx.usdSigned(totalNet),
              Fx.pnlColor(totalNet)),
          _divider(isDark),
          _stat(isDark, 'Akun Aktif', '$active/${_dashboards.length}',
              Fx.accent),
          _divider(isDark),
          _stat(isDark, 'Siap Payout', '$payoutReady', Fx.success),
        ],
      ),
    );
  }

  Widget _stat(bool isDark, String label, String value, Color color) => Expanded(
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
          ],
        ),
      );

  Widget _divider(bool isDark) => Container(
        width: 1,
        height: 34,
        color: Fx.border(isDark),
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );

  Widget _accountCard(bool isDark, FundedDashboard d) {
    final accent = Fx.accountAccent(d);
    final ddUsage = (d.netProfit < 0)
        ? (d.netProfit / (d.drawdownFloor - d.startingBalance)).clamp(0.0, 1.0)
        : 0.0;
    return FxCard(
      onTap: () => _open(d.account),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(d.account.challenge.firmShort,
                    style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.account.nickname,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: Fx.text(isDark),
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  Text(
                      '${d.account.challenge.displayName} • ${Fx.usd(d.account.challenge.accountSize)}',
                      style: TextStyle(
                          color: Fx.subtext(isDark), fontSize: 11)),
                ],
              ),
            ),
            FxStatusChip(
              label: d.statusLabel,
              color: d.accountFailed
                  ? Fx.danger
                  : (d.payoutReady ? Fx.success : Fx.accent),
            ),
          ]),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saldo',
                      style: TextStyle(
                          color: Fx.subtext(isDark), fontSize: 11)),
                  Text(Fx.usd(d.currentBalance),
                      style: TextStyle(
                          color: Fx.text(isDark),
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ],
              ),
              const Spacer(),
              Text('${Fx.usdSigned(d.netProfit)} (${d.netProfitPct.toStringAsFixed(1)}%)',
                  style: TextStyle(
                      color: Fx.pnlColor(d.netProfit),
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          FxMeter(
              value: ddUsage,
              color: ddUsage >= 0.8 ? Fx.danger : accent),
          const SizedBox(height: 6),
          Row(children: [
            Text('${d.totalTrades} trade • ${d.tradingDays} hari',
                style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
            const Spacer(),
            Text('Drawdown ${(ddUsage * 100).toStringAsFixed(0)}%',
                style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
          ]),
        ],
      ),
    );
  }

  Widget _emptyState(bool isDark) {
    return ListView(
      children: [
        const SizedBox(height: 100),
        Icon(Icons.workspace_premium_rounded,
            size: 72, color: Fx.subtext(isDark)),
        const SizedBox(height: 16),
        Center(
          child: Text('Belum ada akun funded',
              style: TextStyle(
                  color: Fx.text(isDark),
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Tambah akun WMT 510Zero (atau paket lain) untuk mulai melacak konsistensi, batas rugi, dan kesiapan payout.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Fx.subtext(isDark), fontSize: 13),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: ElevatedButton.icon(
            onPressed: _newAccount,
            style: ElevatedButton.styleFrom(
              backgroundColor: Fx.accent,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('Buat Akun Funded',
                style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
