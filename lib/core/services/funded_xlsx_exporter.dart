import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/funded_rule.dart';
import 'funded_rules_engine.dart';

/// Generates the WMT-style 4-tab `.xlsx` workbook from a [FundedDashboard] and
/// hands it to the OS share sheet. The app is the source of truth, so this
/// writes *computed values* (styled), not live formulas — the spreadsheet is a
/// mirror/report of what the in-app engine already decided.
class FundedXlsxExporter {
  FundedXlsxExporter._();
  static final FundedXlsxExporter instance = FundedXlsxExporter._();

  // Palette (ARGB, alpha first, no '#') — from the spec.
  static final _navy = ExcelColor.fromHexString('FF0F172A');
  static final _teal = ExcelColor.fromHexString('FF0F766E');
  static final _cardGrey = ExcelColor.fromHexString('FFF8FAFC');
  static final _white = ExcelColor.fromHexString('FFFFFFFF');
  static final _passBg = ExcelColor.fromHexString('FFD1FAE5');
  static final _passFg = ExcelColor.fromHexString('FF047857');
  static final _warnBg = ExcelColor.fromHexString('FFFEE2E2');
  static final _warnFg = ExcelColor.fromHexString('FFB91C1C');
  static final _ink = ExcelColor.fromHexString('FF1A1A1A');

  static final _usdFmt = NumFormat.custom(formatCode: r'$#,##0.00');
  static final _pctFmt = NumFormat.custom(formatCode: '0.0%');
  static final _num2 = NumFormat.custom(formatCode: '#,##0.00');

  final _dateFmt = DateFormat('yyyy-MM-dd');
  final _timeFmt = DateFormat('HH:mm:ss');

  /// Build the workbook bytes only (unit-testable / reusable).
  List<int> buildBytes(FundedDashboard d) {
    final excel = Excel.createExcel();

    _buildDashboard(excel['dashboard_summary'], d);
    _buildRules(excel['rules_settings'], d);
    _buildJournal(excel['journal_log'], d);
    _buildConsistency(excel['consistency_tracker'], d);

    // Remove the auto-created default sheet.
    excel.delete('Sheet1');

    final bytes = excel.save();
    return bytes ?? const [];
  }

  /// Build + save to a temp file + open the OS share sheet.
  Future<String> exportAndShare(FundedDashboard d) async {
    final bytes = buildBytes(d);
    final dir = await getTemporaryDirectory();
    final safeName = d.account.nickname
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final stamp = _dateFmt.format(DateTime.now());
    final ch = d.account.challenge;
    final fileName =
        '${ch.firmShort}_${ch.packageName}_${safeName.isEmpty ? 'akun' : safeName}_$stamp.xlsx';
    final path = '${dir.path}/$fileName';
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        subject: 'Funded Trading Journal — ${ch.displayName}',
        text:
            'Journal & konsistensi ${ch.displayName} (${d.account.nickname}).',
      ),
    );
    return path;
  }

  // ---- Cell helpers ------------------------------------------------------

  void _set(
    Sheet s,
    int row,
    int col,
    CellValue value, {
    CellStyle? style,
  }) {
    final cell =
        s.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
    cell.value = value;
    if (style != null) cell.cellStyle = style;
  }

  CellStyle _headerStyle({ExcelColor? bg}) => CellStyle(
        backgroundColorHex: bg ?? _navy,
        fontColorHex: _white,
        bold: true,
        horizontalAlign: HorizontalAlign.Left,
      );

  CellStyle _titleStyle() => CellStyle(
        fontColorHex: _teal,
        bold: true,
        fontSize: 14,
      );

  CellStyle _labelStyle() => CellStyle(
        backgroundColorHex: _cardGrey,
        fontColorHex: _ink,
        bold: true,
      );

  CellStyle _valueStyle({NumFormat? fmt}) => CellStyle(
        fontColorHex: _ink,
        numberFormat: fmt ?? NumFormat.standard_0,
      );

  CellStyle _statusStyle(RuleStatus status) {
    final ok = status == RuleStatus.pass || status == RuleStatus.info;
    return CellStyle(
      backgroundColorHex: ok ? _passBg : _warnBg,
      fontColorHex: ok ? _passFg : _warnFg,
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
    );
  }

  TextCellValue _t(String v) => TextCellValue(v);
  DoubleCellValue _d(double v) => DoubleCellValue(v);
  IntCellValue _i(int v) => IntCellValue(v);

  // ---- Tab 1: dashboard_summary -----------------------------------------

  void _buildDashboard(Sheet s, FundedDashboard d) {
    s.setColumnWidth(0, 28);
    s.setColumnWidth(1, 22);
    final ch = d.account.challenge;
    var r = 0;

    _set(s, r, 0, _t('${ch.displayName} — Dashboard'), style: _titleStyle());
    r += 2;

    _kv(s, r++, 'Akun', _t(d.account.nickname));
    _kv(s, r++, 'Prop Firm', _t('${ch.firm} (${ch.firmShort})'));
    _kv(s, r++, 'Paket', _t('${ch.packageName} — ${ch.model}'));
    _kv(s, r++, 'Account Size', _d(ch.accountSize), fmt: _usdFmt);
    _kv(s, r++, 'Mulai', _t(_dateFmt.format(d.account.startDate)));
    _kvStatus(s, r++, 'Status', d.statusLabel,
        d.accountFailed ? RuleStatus.breached : RuleStatus.pass);
    r++;

    _sectionHeader(s, r++, 'Ringkasan Performa');
    _kv(s, r++, 'Saldo Berjalan', _d(d.currentBalance), fmt: _usdFmt);
    _kv(s, r++, 'Net P/L', _d(d.netProfit), fmt: _usdFmt);
    _kv(s, r++, 'Net P/L %', _d(d.netProfitPct / 100), fmt: _pctFmt);
    _kv(s, r++, 'Win Rate', _d(d.winRate), fmt: _pctFmt);
    _kv(s, r++, 'Total Trade', _i(d.totalTrades));
    _kv(s, r++, 'Win / Loss / BE',
        _t('${d.wins} / ${d.losses} / ${d.breakevens}'));
    _kv(s, r++, 'Profit Factor',
        _t(d.profitFactor.isFinite ? d.profitFactor.toStringAsFixed(2) : '∞'));
    _kv(s, r++, 'Hari Trading', _i(d.tradingDays));
    r++;

    _sectionHeader(s, r++, 'Batas Risiko');
    _kv(s, r++, 'Daily Loss Floor', _d(d.dailyLossFloor), fmt: _usdFmt);
    _kv(s, r++, 'P/L Hari Ini', _d(d.todayPnl), fmt: _usdFmt);
    _kv(s, r++, 'Drawdown Floor', _d(d.drawdownFloor), fmt: _usdFmt);
    _kv(s, r++, 'Saldo Terendah', _d(d.lowestBalance), fmt: _usdFmt);
    r++;

    _sectionHeader(s, r++, 'Payout Estimator');
    _kv(s, r++, 'Best Day Share', _d(d.bestDayShare), fmt: _pctFmt);
    _kv(s, r++, 'Consistency Cap', _d(d.consistencyCap), fmt: _pctFmt);
    _kvStatus(
        s,
        r++,
        'Consistency',
        d.consistencyOk ? 'ELIGIBLE (≤20%)' : 'NON-ELIGIBLE (>20%)',
        d.consistencyOk ? RuleStatus.pass : RuleStatus.warning);
    _kvStatus(s, r++, 'Payout Readiness',
        d.payoutReady ? 'READY FOR PAYOUT' : 'PENDING CONSISTENCY',
        d.payoutReady ? RuleStatus.pass : RuleStatus.warning);
    _kv(s, r++, 'Profit Split Trader', _d(d.profitSplitTrader), fmt: _pctFmt);
    _kv(s, r++, 'Est. Payout (Trader)', _d(d.estPayoutTrader), fmt: _usdFmt);
  }

  void _kv(Sheet s, int r, String label, CellValue value, {NumFormat? fmt}) {
    _set(s, r, 0, _t(label), style: _labelStyle());
    _set(s, r, 1, value, style: _valueStyle(fmt: fmt));
  }

  void _kvStatus(Sheet s, int r, String label, String value, RuleStatus st) {
    _set(s, r, 0, _t(label), style: _labelStyle());
    _set(s, r, 1, _t(value), style: _statusStyle(st));
  }

  void _sectionHeader(Sheet s, int r, String title) {
    _set(s, r, 0, _t(title), style: _headerStyle(bg: _teal));
    _set(s, r, 1, _t(''), style: _headerStyle(bg: _teal));
  }

  // ---- Tab 2: rules_settings --------------------------------------------

  void _buildRules(Sheet s, FundedDashboard d) {
    const widths = [24.0, 26.0, 12.0, 12.0, 14.0, 8.0, 16.0, 44.0];
    for (var c = 0; c < widths.length; c++) {
      s.setColumnWidth(c, widths[c]);
    }
    final headers = [
      'rule_id',
      'label',
      'type',
      'scope',
      'threshold',
      'unit',
      'status',
      'detail'
    ];
    for (var c = 0; c < headers.length; c++) {
      _set(s, 0, c, _t(headers[c]), style: _headerStyle());
    }
    var r = 1;
    for (final e in d.ruleEvals) {
      final rule = e.rule;
      _set(s, r, 0, _t(rule.id), style: _valueStyle());
      _set(s, r, 1, _t(rule.label), style: _valueStyle());
      _set(s, r, 2, _t(rule.type.label), style: _valueStyle());
      _set(s, r, 3, _t(rule.scope.key), style: _valueStyle());
      _set(s, r, 4, _d(rule.threshold ?? 0),
          style: _valueStyle(fmt: rule.unit == 'pct' ? _pctFmt : _num2));
      _set(s, r, 5, _t(rule.unit), style: _valueStyle());
      _set(s, r, 6, _t(_statusLabel(e.status)), style: _statusStyle(e.status));
      _set(s, r, 7, _t(e.detail), style: _valueStyle());
      r++;
    }
  }

  // ---- Tab 3: journal_log -----------------------------------------------

  void _buildJournal(Sheet s, FundedDashboard d) {
    final headers = [
      'trade_id',
      'week_period',
      'trade_date',
      'entry_time',
      'close_time',
      'duration_sec',
      'symbol',
      'order_type',
      'lot_size',
      'entry_price',
      'sl_price',
      'tp_price',
      'net_pl',
      'current_balance',
      'rule_duration_check',
      'rule_risk_check',
      'trade_notes',
    ];
    for (var c = 0; c < headers.length; c++) {
      _set(s, 0, c, _t(headers[c]), style: _headerStyle());
    }

    // Oldest → newest so running balance reads naturally.
    final trades = [...d.trades]
      ..sort((a, b) => a.entryTime.compareTo(b.entryTime));
    final checkById = {for (final c in d.tradeChecks) c.trade.id: c};
    final minDur = d.account.challenge.minTradeDurationSec;
    final riskLimit = d.account.challenge.maxRiskPerTrade;

    var running = d.startingBalance;
    var r = 1;
    for (var idx = 0; idx < trades.length; idx++) {
      final t = trades[idx];
      running += t.netPl;
      final chk = checkById[t.id];

      _set(s, r, 0, _i(idx + 1), style: _valueStyle());
      _set(s, r, 1, _t(_weekPeriod(d.account.startDate, t.tradeDate)),
          style: _valueStyle());
      _set(s, r, 2, _t(_dateFmt.format(t.entryTime)), style: _valueStyle());
      _set(s, r, 3, _t(_timeFmt.format(t.entryTime)), style: _valueStyle());
      _set(s, r, 4, _t(t.closeTime == null ? '-' : _timeFmt.format(t.closeTime!)),
          style: _valueStyle());
      _set(s, r, 5, t.durationSec == null ? _t('-') : _i(t.durationSec!),
          style: _valueStyle());
      _set(s, r, 6, _t(t.symbol.toUpperCase()), style: _valueStyle());
      _set(s, r, 7, _t(t.orderType.toUpperCase()), style: _valueStyle());
      _set(s, r, 8, _d(t.lotSize), style: _valueStyle(fmt: _num2));
      _set(s, r, 9, _d(t.entryPrice), style: _valueStyle(fmt: _num2));
      _set(s, r, 10, t.slPrice == null ? _t('-') : _d(t.slPrice!),
          style: _valueStyle(fmt: _num2));
      _set(s, r, 11, t.tpPrice == null ? _t('-') : _d(t.tpPrice!),
          style: _valueStyle(fmt: _num2));
      _set(s, r, 12, _d(t.netPl), style: _valueStyle(fmt: _usdFmt));
      _set(s, r, 13, _d(running), style: _valueStyle(fmt: _usdFmt));

      final durViol = chk?.durationViolation ?? false;
      final riskViol = chk?.riskViolation ?? false;
      _set(
        s,
        r,
        14,
        _t(t.isOpen
            ? 'OPEN'
            : (durViol ? 'VIOLATION <${minDur?.toInt() ?? 120}s' : 'PASS')),
        style: _statusStyle(durViol ? RuleStatus.warning : RuleStatus.pass),
      );
      _set(
        s,
        r,
        15,
        _t(riskViol
            ? 'VIOLATION >\$${(riskLimit ?? 0).toStringAsFixed(0)}'
            : 'PASS'),
        style: _statusStyle(riskViol ? RuleStatus.warning : RuleStatus.pass),
      );
      _set(s, r, 16, _t(t.notes ?? ''), style: _valueStyle());
      r++;
    }
  }

  // ---- Tab 4: consistency_tracker ---------------------------------------

  void _buildConsistency(Sheet s, FundedDashboard d) {
    final headers = [
      'trade_date',
      'week_period',
      'daily_net_profit',
      'cumulative_profit',
      'best_day_share_pct',
      'daily_consistency_status',
    ];
    for (var c = 0; c < headers.length; c++) {
      _set(s, 0, c, _t(headers[c]), style: _headerStyle());
    }

    var cumulative = 0.0;
    var bestDay = 0.0;
    var r = 1;
    for (final day in d.dayAggregates) {
      cumulative += day.netPl;
      if (day.netPl > bestDay) bestDay = day.netPl;
      final share = cumulative > 0 ? bestDay / cumulative : 0.0;
      final ok = cumulative > 0 && share <= d.consistencyCap;

      _set(s, r, 0, _t(_dateFmt.format(day.date)), style: _valueStyle());
      _set(s, r, 1, _t(_weekPeriod(d.account.startDate, day.date)),
          style: _valueStyle());
      _set(s, r, 2, _d(day.netPl), style: _valueStyle(fmt: _usdFmt));
      _set(s, r, 3, _d(cumulative), style: _valueStyle(fmt: _usdFmt));
      _set(s, r, 4, _d(share), style: _valueStyle(fmt: _pctFmt));
      _set(
        s,
        r,
        5,
        _t(cumulative <= 0
            ? 'N/A'
            : (ok ? 'ELIGIBLE (≤20%)' : 'NON-ELIGIBLE (>20%)')),
        style: _statusStyle(ok ? RuleStatus.pass : RuleStatus.warning),
      );
      r++;
    }

    r++;
    _set(s, r, 0, _t('payout_readiness_status'), style: _labelStyle());
    _set(
      s,
      r,
      1,
      _t(d.payoutReady ? 'READY FOR PAYOUT' : 'PENDING CONSISTENCY'),
      style: _statusStyle(d.payoutReady ? RuleStatus.pass : RuleStatus.warning),
    );
  }

  // ---- misc --------------------------------------------------------------

  String _weekPeriod(DateTime start, DateTime day) {
    final s = DateTime(start.year, start.month, start.day);
    final diff = day.difference(s).inDays;
    final week = (diff < 0 ? 0 : diff ~/ 7) + 1;
    return 'Week $week';
  }

  String _statusLabel(RuleStatus st) {
    switch (st) {
      case RuleStatus.pass:
        return 'PASS';
      case RuleStatus.warning:
        return 'VIOLATION';
      case RuleStatus.breached:
        return 'BREACH';
      case RuleStatus.info:
        return 'INFO';
    }
  }
}
