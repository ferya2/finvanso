import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../models/funded_account.dart';
import '../../../models/prop_firm.dart';
import '../../../services/funded_account_service.dart';
import 'funded_ui.dart';

/// Create or edit a funded account by picking a firm + package from the
/// catalog. The chosen [PropFirmChallenge] is snapshot into the account.
class FundedAccountFormPage extends StatefulWidget {
  final FundedAccount? existing;
  const FundedAccountFormPage({super.key, this.existing});

  @override
  State<FundedAccountFormPage> createState() => _FundedAccountFormPageState();
}

class _FundedAccountFormPageState extends State<FundedAccountFormPage> {
  final _service = FundedAccountService.instance;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nickname;
  late final TextEditingController _startBalance;

  late String _firm;
  late PropFirmChallenge _challenge;
  late DateTime _startDate;
  String _status = 'active';
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _challenge = e?.challenge ?? PropFirmCatalog.all.first;
    _firm = _challenge.firm;
    _nickname = TextEditingController(text: e?.nickname ?? '');
    _startBalance = TextEditingController(
        text: (e?.startingBalance ?? _challenge.accountSize).toStringAsFixed(0));
    _startDate = e?.startDate ?? DateTime.now();
    _status = e?.status ?? 'active';
  }

  @override
  void dispose() {
    _nickname.dispose();
    _startBalance.dispose();
    super.dispose();
  }

  List<PropFirmChallenge> get _firmChallenges =>
      PropFirmCatalog.byFirm(_firm);

  void _selectFirm(String firm) {
    setState(() {
      _firm = firm;
      _challenge = PropFirmCatalog.byFirm(firm).first;
      _startBalance.text = _challenge.accountSize.toStringAsFixed(0);
    });
  }

  void _selectChallenge(PropFirmChallenge c) {
    setState(() {
      _challenge = c;
      _startBalance.text = c.accountSize.toStringAsFixed(0);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final e = widget.existing;
    final startBal =
        double.tryParse(_startBalance.text.trim()) ?? _challenge.accountSize;
    final account = FundedAccount(
      id: e?.id ?? 'fa_${DateTime.now().microsecondsSinceEpoch}',
      nickname: _nickname.text.trim().isEmpty
          ? _challenge.displayName
          : _nickname.text.trim(),
      challenge: _challenge,
      startingBalance: startBal,
      startDate: _startDate,
      status: _status,
      deleted: e?.deleted ?? false,
    );
    await _service.saveAccount(account);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Fx.text(isDark);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_isEdit ? 'Edit Akun' : 'Akun Funded Baru',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _label('Prop Firm', isDark),
            const SizedBox(height: 8),
            _firmSelector(isDark),
            const SizedBox(height: 20),
            _label('Paket / Ukuran Akun', isDark),
            const SizedBox(height: 8),
            _challengeSelector(isDark),
            const SizedBox(height: 16),
            _rulesSummary(isDark),
            const SizedBox(height: 20),
            _label('Detail Akun', isDark),
            const SizedBox(height: 8),
            _text(_nickname, 'Nama akun', hint: _challenge.displayName,
                isDark: isDark),
            const SizedBox(height: 12),
            _text(_startBalance, 'Starting balance (${_challenge.currency})',
                isDark: isDark, number: true),
            const SizedBox(height: 12),
            _dateTile(isDark),
            if (_isEdit) ...[
              const SizedBox(height: 12),
              _statusSelector(isDark),
            ],
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Fx.accent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Buat Akun',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t, bool isDark) => Text(t,
      style: TextStyle(
          color: Fx.text(isDark), fontWeight: FontWeight.bold, fontSize: 15));

  Widget _firmSelector(bool isDark) {
    final firms = PropFirmCatalog.firms;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: firms.map((f) {
        final selected = f == _firm;
        return GestureDetector(
          onTap: () => _selectFirm(f),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? Fx.accent.withValues(alpha: 0.15)
                  : Fx.subCard(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: selected ? Fx.accent : Colors.transparent,
                  width: 1.5),
            ),
            child: Text(f,
                style: TextStyle(
                    color: selected ? Fx.accent : Fx.subtext(isDark),
                    fontWeight: FontWeight.w600)),
          ),
        );
      }).toList(),
    );
  }

  Widget _challengeSelector(bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _firmChallenges.map((c) {
        final selected = c.id == _challenge.id;
        return GestureDetector(
          onTap: () => _selectChallenge(c),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? Color(c.accentColor).withValues(alpha: 0.15)
                  : Fx.subCard(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: selected ? Color(c.accentColor) : Colors.transparent,
                  width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fx.usd(c.accountSize),
                    style: TextStyle(
                        color: Fx.text(isDark),
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                Text('${c.packageName} • ${c.model}',
                    style:
                        TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _rulesSummary(bool isDark) {
    final c = _challenge;
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(k, style: TextStyle(color: Fx.subtext(isDark), fontSize: 13)),
              Text(v,
                  style: TextStyle(
                      color: Fx.text(isDark),
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return FxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.gavel_rounded, color: Color(c.accentColor), size: 18),
            const SizedBox(width: 8),
            Text('Aturan ${c.displayName}',
                style: TextStyle(
                    color: Fx.text(isDark), fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 10),
          if (c.dailyLossLimit != null)
            row('Daily Loss Limit', Fx.usd(c.dailyLossLimit!)),
          if (c.overallMaxLoss != null)
            row('Overall Max Loss', Fx.usd(c.overallMaxLoss!)),
          if (c.maxRiskPerTrade != null)
            row('Max Risk / Trade', Fx.usd(c.maxRiskPerTrade!)),
          if (c.minTradeDurationSec != null)
            row('Min Trade Duration', '${c.minTradeDurationSec!.toInt()}s'),
          if (c.consistencyCap != null)
            row('Consistency Rule', Fx.pct(c.consistencyCap!)),
          row('Profit Split', '${(c.profitSplitTrader * 100).toInt()}% Trader'),
        ],
      ),
    );
  }

  Widget _text(TextEditingController c, String label,
      {required bool isDark, String? hint, bool number = false}) {
    return TextFormField(
      controller: c,
      keyboardType:
          number ? const TextInputType.numberWithOptions(decimal: true) : null,
      inputFormatters: number
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
          : null,
      style: TextStyle(color: Fx.text(isDark)),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Fx.subtext(isDark)),
        hintStyle: TextStyle(color: Fx.subtext(isDark)?.withValues(alpha: 0.5)),
        filled: true,
        fillColor: Fx.subCard(isDark),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _dateTile(bool isDark) {
    return GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: _startDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (d != null) setState(() => _startDate = d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Fx.subCard(isDark),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(Icons.calendar_today_rounded,
              color: Fx.subtext(isDark), size: 18),
          const SizedBox(width: 12),
          Text('Tanggal Mulai', style: TextStyle(color: Fx.subtext(isDark))),
          const Spacer(),
          Text(DateFormat('dd MMM yyyy').format(_startDate),
              style: TextStyle(
                  color: Fx.text(isDark), fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _statusSelector(bool isDark) {
    const options = {
      'active': 'Active',
      'passed': 'Passed',
      'payout': 'Payout',
      'failed': 'Failed',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Fx.subCard(isDark),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Icon(Icons.flag_rounded, color: Fx.subtext(isDark), size: 18),
        const SizedBox(width: 12),
        Text('Status', style: TextStyle(color: Fx.subtext(isDark))),
        const Spacer(),
        DropdownButton<String>(
          value: _status,
          underline: const SizedBox.shrink(),
          dropdownColor: Fx.card(isDark),
          style: TextStyle(color: Fx.text(isDark)),
          items: options.entries
              .map((e) =>
                  DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) => setState(() => _status = v ?? 'active'),
        ),
      ]),
    );
  }
}
