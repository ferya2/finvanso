import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../models/funded_account.dart';
import '../../../models/funded_trade.dart';
import '../../../services/funded_account_service.dart';
import 'funded_ui.dart';

/// Add or edit a single funded trade.
class FundedTradeFormPage extends StatefulWidget {
  final FundedAccount account;
  final FundedTrade? existing;
  const FundedTradeFormPage({
    super.key,
    required this.account,
    this.existing,
  });

  @override
  State<FundedTradeFormPage> createState() => _FundedTradeFormPageState();
}

class _FundedTradeFormPageState extends State<FundedTradeFormPage> {
  final _service = FundedAccountService.instance;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _symbol;
  late final TextEditingController _lot;
  late final TextEditingController _entry;
  late final TextEditingController _sl;
  late final TextEditingController _tp;
  late final TextEditingController _netPl;
  late final TextEditingController _notes;

  String _orderType = 'BUY';
  late DateTime _entryDateTime;
  DateTime? _closeDateTime;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _symbol = TextEditingController(text: e?.symbol ?? '');
    _lot = TextEditingController(text: e != null ? _trim(e.lotSize) : '');
    _entry = TextEditingController(text: e != null ? _trim(e.entryPrice) : '');
    _sl = TextEditingController(text: e?.slPrice != null ? _trim(e!.slPrice!) : '');
    _tp = TextEditingController(text: e?.tpPrice != null ? _trim(e!.tpPrice!) : '');
    _netPl = TextEditingController(text: e != null ? _trim(e.netPl) : '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _orderType = e?.orderType ?? 'BUY';
    _entryDateTime = e?.entryTime ?? DateTime.now();
    _closeDateTime = e?.closeTime;
  }

  String _trim(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    for (final c in [_symbol, _lot, _entry, _sl, _tp, _netPl, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(TextEditingController c) {
    final s = c.text.trim().replaceAll(',', '.');
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  int? get _previewDuration =>
      _closeDateTime?.difference(_entryDateTime).inSeconds;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_closeDateTime != null && _closeDateTime!.isBefore(_entryDateTime)) {
      _snack('Waktu close tidak boleh sebelum waktu entry.');
      return;
    }
    setState(() => _saving = true);
    final e = widget.existing;
    final trade = FundedTrade(
      id: e?.id ?? 'ft_${DateTime.now().microsecondsSinceEpoch}',
      accountId: widget.account.id,
      entryTime: _entryDateTime,
      closeTime: _closeDateTime,
      symbol: _symbol.text.trim().toUpperCase(),
      orderType: _orderType,
      lotSize: _num(_lot) ?? 0,
      entryPrice: _num(_entry) ?? 0,
      slPrice: _num(_sl),
      tpPrice: _num(_tp),
      netPl: _num(_netPl) ?? 0,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      deleted: e?.deleted ?? false,
    );
    await _service.saveTrade(trade);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m), backgroundColor: Fx.danger));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Fx.text(isDark);
    final ch = widget.account.challenge;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_isEdit ? 'Edit Trade' : 'Tambah Trade',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _buyerSellToggle(isDark),
            const SizedBox(height: 16),
            _field(_symbol, 'Symbol', hint: 'XAUUSD',
                isDark: isDark, required: true,
                capital: true),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _field(_lot, 'Lot Size', hint: '0.10',
                      isDark: isDark, number: true, required: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _field(_netPl, 'Net P/L (${ch.currency})',
                      hint: '30.00', isDark: isDark, number: true, signed: true)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _field(_entry, 'Entry Price', hint: '2500.00',
                      isDark: isDark, number: true, required: true)),
              const SizedBox(width: 12),
              Expanded(
                  child: _field(_sl, 'Stop Loss', hint: '2497.00',
                      isDark: isDark, number: true)),
            ]),
            const SizedBox(height: 12),
            _field(_tp, 'Take Profit', hint: '2503.00',
                isDark: isDark, number: true),
            const SizedBox(height: 16),
            _dateTimeTile(isDark, 'Waktu Entry', _entryDateTime, (dt) {
              setState(() => _entryDateTime = dt);
            }),
            const SizedBox(height: 12),
            _closeTile(isDark),
            const SizedBox(height: 16),
            _rulePreview(isDark, ch.minTradeDurationSec?.toInt() ?? 120,
                ch.maxRiskPerTrade ?? 0),
            const SizedBox(height: 16),
            _field(_notes, 'Catatan', hint: 'Clean momentum entry',
                isDark: isDark, lines: 3),
            const SizedBox(height: 24),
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
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Trade',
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

  Widget _buyerSellToggle(bool isDark) {
    Widget opt(String v, Color c, IconData icon) {
      final selected = _orderType == v;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _orderType = v),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: selected ? c.withValues(alpha: 0.15) : Fx.subCard(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: selected ? c : Colors.transparent, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: selected ? c : Fx.subtext(isDark), size: 20),
                const SizedBox(width: 8),
                Text(v,
                    style: TextStyle(
                        color: selected ? c : Fx.subtext(isDark),
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
    }

    return Row(children: [
      opt('BUY', Fx.success, Icons.trending_up_rounded),
      const SizedBox(width: 12),
      opt('SELL', Fx.danger, Icons.trending_down_rounded),
    ]);
  }

  Widget _field(
    TextEditingController c,
    String label, {
    required bool isDark,
    String? hint,
    bool number = false,
    bool signed = false,
    bool required = false,
    bool capital = false,
    int lines = 1,
  }) {
    final textColor = Fx.text(isDark);
    return TextFormField(
      controller: c,
      keyboardType: number
          ? TextInputType.numberWithOptions(decimal: true, signed: signed)
          : TextInputType.text,
      textCapitalization:
          capital ? TextCapitalization.characters : TextCapitalization.none,
      inputFormatters: number
          ? [
              FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9.,' + (signed ? '-' : '') + r']'))
            ]
          : null,
      maxLines: lines,
      style: TextStyle(color: textColor),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null
          : null,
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

  Widget _dateTimeTile(
      bool isDark, String label, DateTime value, ValueChanged<DateTime> onPick) {
    return GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (d == null || !mounted) return;
        final t = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(value),
        );
        if (!mounted) return;
        final tod = t ?? TimeOfDay.fromDateTime(value);
        onPick(DateTime(d.year, d.month, d.day, tod.hour, tod.minute));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Fx.subCard(isDark),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(Icons.schedule_rounded, color: Fx.subtext(isDark), size: 20),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Fx.subtext(isDark))),
          const Spacer(),
          Text(DateFormat('dd MMM yyyy • HH:mm').format(value),
              style: TextStyle(
                  color: Fx.text(isDark), fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _closeTile(bool isDark) {
    if (_closeDateTime == null) {
      return GestureDetector(
        onTap: () => setState(() => _closeDateTime =
            _entryDateTime.add(const Duration(minutes: 5))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Fx.subCard(isDark),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Fx.border(isDark)),
          ),
          child: Row(children: [
            Icon(Icons.add_circle_outline_rounded,
                color: Fx.subtext(isDark), size: 20),
            const SizedBox(width: 12),
            Text('Tandai posisi ditutup (isi waktu close)',
                style: TextStyle(color: Fx.subtext(isDark))),
          ]),
        ),
      );
    }
    return Row(children: [
      Expanded(
        child: _dateTimeTile(isDark, 'Waktu Close', _closeDateTime!, (dt) {
          setState(() => _closeDateTime = dt);
        }),
      ),
      IconButton(
        onPressed: () => setState(() => _closeDateTime = null),
        icon: const Icon(Icons.close_rounded),
        color: Fx.subtext(isDark),
        tooltip: 'Jadikan open lagi',
      ),
    ]);
  }

  Widget _rulePreview(bool isDark, int minDur, double riskLimit) {
    final dur = _previewDuration;
    final durOk = dur == null || dur >= minDur;
    final risk = (_num(_netPl) ?? 0).abs();
    final riskOk = riskLimit == 0 || risk <= riskLimit;

    Widget chip(String label, bool ok, String detail) {
      final c = ok ? Fx.success : Fx.warning;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(ok ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                    color: c, size: 16),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                        color: c, fontWeight: FontWeight.bold, fontSize: 12)),
              ]),
              const SizedBox(height: 4),
              Text(detail,
                  style: TextStyle(color: Fx.subtext(isDark), fontSize: 11)),
            ],
          ),
        ),
      );
    }

    return Row(children: [
      chip(
          'Durasi',
          durOk,
          dur == null
              ? 'Masih open'
              : '${dur}s (min ${minDur}s)'),
      const SizedBox(width: 12),
      chip('Risiko', riskOk,
          risk == 0 ? 'Belum diisi' : '${Fx.usd(risk)} (max ${Fx.usd(riskLimit)})'),
    ]);
  }
}
