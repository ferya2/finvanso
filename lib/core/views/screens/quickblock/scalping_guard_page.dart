import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/tier_plan.dart';
import '../../../services/scaling_plan_service.dart';
import '../../../services/tier_engine.dart';
import 'scaling_plan_edit_page.dart';

/// Scalping Guard dashboard: Vault balance → active tier (target / max loss /
/// lot ×), today's PnL guard with progress toward the target and the loss
/// floor, and the full tier ladder. Auto-lock wiring (Quick Block) reads
/// [ScalingStatus.shouldLock]; here it is surfaced as a banner.
class ScalingGuardPage extends StatefulWidget {
  const ScalingGuardPage({super.key});

  @override
  State<ScalingGuardPage> createState() => _ScalingGuardPageState();
}

class _ScalingGuardPageState extends State<ScalingGuardPage> {
  static const _primary = Color(0xFF6366F1);
  static const _success = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _warning = Color(0xFFF59E0B);

  final _service = ScalingPlanService.instance;

  bool _loading = true;
  ScalingPlan _plan = ScalingPlan.seed();
  ScalingStatus? _status;
  double? _openingBalance;
  bool _brokerSynced = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Fold in the latest MT5 "Saldo" read by the accessibility service (if any).
    final broker = await _service.syncFromBroker();
    final plan = await _service.loadPlan();
    final status = await _service.status();
    final opening = await _service.openingBalance();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _status = status;
      _openingBalance = opening;
      _brokerSynced = broker != null;
      _loading = false;
    });
  }

  // ---- Rupiah formatting (locale-free) ----------------------------------
  String _rp(num v) {
    final s = v.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${v < 0 ? '-' : ''}Rp${buf.toString()}';
  }

  String _rpSigned(num v) => v > 0 ? '+${_rp(v)}' : _rp(v);

  // ---- Email daily PnL report (mailto: — free, no backend) ----------------
  Future<void> _emailReport(ScalingStatus s) async {
    final now = DateTime.now();
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final t = s.activeTier;
    final status = s.targetReached
        ? 'TARGET TERCAPAI — stop trading'
        : (s.lossLimitHit ? 'MAX LOSS KENA — stop trading' : 'Aman');

    final subject = 'Laporan PnL Finvanso — $date';
    final body = [
      'Laporan Scalping Guard — $date',
      '',
      'Saldo Vault : ${_rp(s.balance)}',
      'Tier aktif  : ${t?.label ?? "-"} (${t == null ? "-" : _lot(t.lotMultiplier)} lot)',
      'Net PnL     : ${_rpSigned(s.dailyPnl)}',
      'Target      : ${t == null ? "-" : _rp(t.dailyTarget)} '
          '(${(s.targetProgress * 100).toStringAsFixed(0)}%, sisa ${_rp(s.remainingToTarget)})',
      'Max loss    : ${t == null ? "-" : _rp(t.maxDailyLoss)} '
          '(terpakai ${(s.lossUsed * 100).toStringAsFixed(0)}%, sisa ${_rp(s.remainingLossRoom)})',
      'Status      : $status',
      '',
      '— dikirim dari Finvanso Scalping Guard',
    ].join('\n');

    final uri = Uri(
      scheme: 'mailto',
      query: [
        'subject=${Uri.encodeComponent(subject)}',
        'body=${Uri.encodeComponent(body)}',
      ].join('&'),
    );

    try {
      final ok = await launchUrl(uri);
      if (!ok && mounted) _snack('Tidak ada aplikasi email di perangkat.');
    } catch (_) {
      if (mounted) _snack('Gagal membuka aplikasi email.');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  // ---- Edit dialogs ------------------------------------------------------
  Future<void> _editNumber({
    required String title,
    required String hint,
    required double initial,
    required ValueChanged<double> onSave,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller =
        TextEditingController(text: initial == 0 ? '' : initial.round().toString());
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(title,
            style: TextStyle(color: isDark ? Colors.white : Colors.black)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            prefixText: 'Rp ',
            hintText: hint,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primary),
            onPressed: () {
              final raw = controller.text.replaceAll(RegExp(r'[^0-9-]'), '');
              Navigator.pop(ctx, double.tryParse(raw) ?? initial);
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (value != null) {
      onSave(value);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final status = _status;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text('Scalping Guard',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Edit Rencana Tier',
            icon: Icon(Icons.tune_rounded, color: textColor),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScalingPlanEditPage()),
              );
              _load();
            },
          ),
        ],
      ),
      body: _loading || status == null
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : RefreshIndicator(
              color: _primary,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _vaultCard(isDark, textColor, status),
                  if (status.shouldLock) ...[
                    const SizedBox(height: 16),
                    _lockBanner(status),
                  ],
                  const SizedBox(height: 16),
                  _dailyCard(isDark, textColor, status),
                  const SizedBox(height: 16),
                  _ladderCard(isDark, textColor, status),
                ],
              ),
            ),
    );
  }

  Widget _card(bool isDark, {required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB)),
        ),
        child: child,
      );

  Widget _vaultCard(bool isDark, Color textColor, ScalingStatus s) {
    final sub = isDark ? Colors.grey[500] : Colors.grey[600];
    final tier = s.activeTier;
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('Saldo Vault', style: TextStyle(color: sub, fontSize: 13)),
            const Spacer(),
            if (tier != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${tier.label} • ${_lot(tier.lotMultiplier)} lot',
                    style: const TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11)),
              ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Text(_rp(s.balance),
                style: TextStyle(
                    color: textColor,
                    fontSize: 30,
                    fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(
              onPressed: () => _editNumber(
                title: 'Ubah Saldo Vault',
                hint: 'mis. 1000000',
                initial: s.balance,
                onSave: _service.setVaultBalance,
              ),
              icon: const Icon(Icons.edit_rounded, color: _primary),
            ),
          ]),
          if (tier != null) ...[
            const SizedBox(height: 12),
            _statRow(sub, 'Target harian', _rp(tier.dailyTarget), _success),
            _statRow(sub, 'Max loss harian', _rp(tier.maxDailyLoss), _danger),
          ],
          if (s.nextTier != null) ...[
            const SizedBox(height: 14),
            _meter(isDark, s.progressToNext, _primary),
            const SizedBox(height: 6),
            Text(
              '${_rp(s.amountToNextTier)} lagi menuju ${s.nextTier!.label}',
              style: TextStyle(color: sub, fontSize: 12),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text('Tier tertinggi tercapai 🎯',
                style: TextStyle(color: _success, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _statRow(Color? sub, String label, String value, Color color) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label, style: TextStyle(color: sub, fontSize: 13)),
          const Spacer(),
          Text(value,
              style:
                  TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      );

  Widget _lockBanner(ScalingStatus s) {
    final isTarget = s.lockReason == 'target';
    final color = isTarget ? _success : _danger;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(children: [
        Icon(isTarget ? Icons.verified_rounded : Icons.gpp_bad_rounded,
            color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            isTarget
                ? 'Target harian tercapai — waktunya STOP. Kunci app trading & jangan overtrade.'
                : 'Max loss harian tersentuh — STOP dulu. Cooldown untuk cegah FOMO.',
            style: TextStyle(
                color: color, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ]),
    );
  }

  Widget _dailyCard(bool isDark, Color textColor, ScalingStatus s) {
    final sub = isDark ? Colors.grey[500] : Colors.grey[600];
    final pnlColor = s.dailyPnl > 0
        ? _success
        : (s.dailyPnl < 0 ? _danger : textColor);
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('PnL Hari Ini', style: TextStyle(color: sub, fontSize: 13)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _editNumber(
                title: 'Set PnL Hari Ini',
                hint: 'boleh minus, mis. -150000',
                initial: s.dailyPnl,
                onSave: _service.setDailyPnl,
              ),
              icon: const Icon(Icons.edit_rounded, size: 16, color: _primary),
              label: const Text('Set', style: TextStyle(color: _primary)),
            ),
          ]),
          Text(_rpSigned(s.dailyPnl),
              style: TextStyle(
                  color: pnlColor, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            if (_brokerSynced)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('AUTO MT5',
                    style: TextStyle(
                        color: _success,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
            Expanded(
              child: Text(
                'Saldo awal hari: ${_openingBalance == null ? "—" : _rp(_openingBalance!)}',
                style: TextStyle(color: sub, fontSize: 11),
              ),
            ),
            InkWell(
              onTap: () => _editNumber(
                title: 'Set Saldo Awal Hari',
                hint: 'saldo MT5 di awal sesi',
                initial: _openingBalance ?? s.balance,
                onSave: _service.setOpeningBalance,
              ),
              child: const Text('atur',
                  style: TextStyle(
                      color: _primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 16),
          // Target progress
          Row(children: [
            Text('Progress ke target',
                style: TextStyle(color: sub, fontSize: 12)),
            const Spacer(),
            Text('${(s.targetProgress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    color: _success, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          _meter(isDark, s.targetProgress, _success),
          const SizedBox(height: 4),
          Text('Sisa ke target: ${_rp(s.remainingToTarget)}',
              style: TextStyle(color: sub, fontSize: 11)),
          const SizedBox(height: 16),
          // Loss budget
          Row(children: [
            Text('Budget loss terpakai',
                style: TextStyle(color: sub, fontSize: 12)),
            const Spacer(),
            Text('${(s.lossUsed * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                    color: s.lossUsed >= 0.8 ? _danger : _warning,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          _meter(isDark, s.lossUsed, s.lossUsed >= 0.8 ? _danger : _warning),
          const SizedBox(height: 4),
          Text('Sisa ruang loss: ${_rp(s.remainingLossRoom)}',
              style: TextStyle(color: sub, fontSize: 11)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  await _service.resetDailyPnl();
                  _load();
                },
                child: const Text('Reset PnL'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: () => _emailReport(s),
                icon: const Icon(Icons.email_outlined,
                    size: 16, color: Colors.white),
                label: const Text('Email laporan',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _ladderCard(bool isDark, Color textColor, ScalingStatus s) {
    final sub = isDark ? Colors.grey[500] : Colors.grey[600];
    final tiers = _plan.sorted;
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.stairs_rounded, color: _primary, size: 18),
            const SizedBox(width: 8),
            Text('Tangga Tier',
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
          ]),
          const SizedBox(height: 4),
          ...tiers.map((t) {
            final active = t.id == s.activeTier?.id;
            return Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: active
                    ? _primary.withValues(alpha: 0.12)
                    : (isDark
                        ? const Color(0xFF2A2A2A)
                        : const Color(0xFFF5F5F7)),
                borderRadius: BorderRadius.circular(12),
                border: active
                    ? Border.all(color: _primary.withValues(alpha: 0.5))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(t.label,
                        style: TextStyle(
                            color: active ? _primary : textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('${_lot(t.lotMultiplier)} lot',
                          style: const TextStyle(
                              color: _primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    if (active)
                      const Icon(Icons.play_arrow_rounded,
                          color: _primary, size: 18),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    '${_rp(t.minBalance)} – ${t.maxBalance == null ? "∞" : _rp(t.maxBalance!)}',
                    style: TextStyle(color: sub, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Target ${_rp(t.dailyTarget)} • Max loss ${_rp(t.maxDailyLoss)}',
                    style: TextStyle(color: sub, fontSize: 11),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _meter(bool isDark, double value, Color color) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: 8,
          backgroundColor:
              isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
          valueColor: AlwaysStoppedAnimation(color),
        ),
      );

  String _lot(double m) =>
      m == m.roundToDouble() ? '${m.round()}×' : '${m.toStringAsFixed(1)}×';
}
