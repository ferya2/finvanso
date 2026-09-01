import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/trading_journal.dart';
import '../../../services/trading_journal_service.dart';
import 'trading_journal_detail_page.dart';

class TradingCalendarPage extends StatefulWidget {
  const TradingCalendarPage({super.key});

  @override
  State<TradingCalendarPage> createState() => _TradingCalendarPageState();
}

class _TradingCalendarPageState extends State<TradingCalendarPage> {
  static const _primary = Color(0xFF6366F1);
  static const _green = Color(0xFF10B981);
  static const _red = Color(0xFFEF4444);

  final TradingJournalService _service = TradingJournalService();

  List<TradingJournal> _journals = [];
  bool _loading = true;
  late DateTime _month; // first day of the displayed month

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
    _load();
  }

  Future<void> _load() async {
    final journals = await _service.getJournals();
    if (!mounted) return;
    setState(() {
      _journals = journals;
      _loading = false;
    });
  }

  /// Map dayOfMonth -> total P/L for the displayed month.
  Map<int, double> get _profitByDay {
    final map = <int, double>{};
    for (final j in _journals) {
      if (j.entryDate.year == _month.year &&
          j.entryDate.month == _month.month) {
        map.update(
          j.entryDate.day,
          (v) => v + j.signedProfitLoss,
          ifAbsent: () => j.signedProfitLoss,
        );
      }
    }
    return map;
  }

  Map<int, int> get _tradeCountByDay {
    final map = <int, int>{};
    for (final j in _journals) {
      if (j.entryDate.year == _month.year &&
          j.entryDate.month == _month.month) {
        map.update(j.entryDate.day, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    return map;
  }

  void _prevMonth() =>
      setState(() => _month = DateTime(_month.year, _month.month - 1, 1));
  void _nextMonth() =>
      setState(() => _month = DateTime(_month.year, _month.month + 1, 1));

  String _compactRp(double v) {
    final neg = v < 0;
    final a = v.abs();
    String s;
    if (a >= 1000000) {
      s = '${(a / 1000000).toStringAsFixed(a % 1000000 == 0 ? 0 : 1)}jt';
    } else if (a >= 1000) {
      s = '${(a / 1000).toStringAsFixed(0)}rb';
    } else {
      s = a.toStringAsFixed(0);
    }
    return neg ? '-$s' : '+$s';
  }

  String _fullRp(double v) => NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp',
        decimalDigits: 0,
      ).format(v);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Kalender P/L',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMonthHeader(textColor, cardColor, subtext),
                  const SizedBox(height: 16),
                  _buildMonthlySummary(cardColor, textColor, subtext),
                  const SizedBox(height: 16),
                  _buildWeekdayHeader(subtext),
                  const SizedBox(height: 8),
                  _buildGrid(isDark, textColor, subtext),
                  const SizedBox(height: 16),
                  _buildLegend(subtext),
                ],
              ),
            ),
    );
  }

  Widget _buildMonthHeader(Color textColor, Color cardColor, Color? subtext) {
    final label = DateFormat('MMMM yyyy').format(_month);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _navButton(Icons.chevron_left_rounded, _prevMonth, cardColor, textColor),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        _navButton(Icons.chevron_right_rounded, _nextMonth, cardColor, textColor),
      ],
    );
  }

  Widget _navButton(
      IconData icon, VoidCallback onTap, Color cardColor, Color textColor) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: textColor),
        ),
      ),
    );
  }

  Widget _buildMonthlySummary(Color cardColor, Color textColor, Color? subtext) {
    final profits = _profitByDay;
    double total = 0;
    int winDays = 0;
    int lossDays = 0;
    for (final v in profits.values) {
      total += v;
      if (v > 0) winDays++;
      if (v < 0) lossDays++;
    }
    final totalColor = total > 0 ? _green : (total < 0 ? _red : textColor);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Bulan Ini',
                    style: TextStyle(color: subtext, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  _fullRp(total),
                  style: TextStyle(
                    color: totalColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _summaryChip('$winDays', 'Hari Profit', _green),
          const SizedBox(width: 10),
          _summaryChip('$lossDays', 'Hari Loss', _red),
        ],
      ),
    );
  }

  Widget _summaryChip(String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 10)),
      ],
    );
  }

  Widget _buildWeekdayHeader(Color? subtext) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Row(
      children: List.generate(days.length, (i) {
        final isWeekend = i >= 5; // Sab, Min
        return Expanded(
          child: Center(
            child: Text(
              days[i],
              style: TextStyle(
                color: isWeekend ? Colors.grey : subtext,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGrid(bool isDark, Color textColor, Color? subtext) {
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = _month.weekday; // Mon=1..Sun=7
    final leadingEmpty = firstWeekday - 1;
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final profits = _profitByDay;
    final counts = _tradeCountByDay;
    final today = DateTime.now();

    return Column(
      children: List.generate(rows, (row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: List.generate(7, (col) {
              final cellIndex = row * 7 + col;
              final dayNum = cellIndex - leadingEmpty + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const Expanded(child: SizedBox(height: 56));
              }
              final pl = profits[dayNum];
              final count = counts[dayNum] ?? 0;
              final isToday = today.year == _month.year &&
                  today.month == _month.month &&
                  today.day == dayNum;
              final weekday =
                  DateTime(_month.year, _month.month, dayNum).weekday;
              final isWeekend = weekday == DateTime.saturday ||
                  weekday == DateTime.sunday;
              return Expanded(
                child: _buildDayCell(
                  dayNum: dayNum,
                  pl: pl,
                  count: count,
                  isToday: isToday,
                  isWeekend: isWeekend,
                  isDark: isDark,
                  textColor: textColor,
                  subtext: subtext,
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDayCell({
    required int dayNum,
    required double? pl,
    required int count,
    required bool isToday,
    required bool isWeekend,
    required bool isDark,
    required Color textColor,
    required Color? subtext,
  }) {
    final hasTrades = count > 0;
    final profit = pl ?? 0;
    Color bgColor;
    Color fgColor;
    if (!hasTrades) {
      // Weekend (libur) gets a gray tint; weekdays stay plain.
      bgColor = isWeekend
          ? (isDark ? Colors.grey.withValues(alpha: 0.12)
              : Colors.grey.withValues(alpha: 0.15))
          : (isDark ? const Color(0xFF1A1A1A) : Colors.white);
      fgColor = isWeekend
          ? Colors.grey
          : (subtext ?? Colors.grey);
    } else if (profit > 0) {
      bgColor = _green.withValues(alpha: isDark ? 0.18 : 0.12);
      fgColor = _green;
    } else if (profit < 0) {
      bgColor = _red.withValues(alpha: isDark ? 0.18 : 0.12);
      fgColor = _red;
    } else {
      bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.12);
      fgColor = const Color(0xFFF59E0B);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GestureDetector(
        onTap: hasTrades ? () => _showDayTrades(dayNum) : null,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: _primary, width: 1.5)
                : (hasTrades
                    ? Border.all(color: fgColor.withValues(alpha: 0.3))
                    : null),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNum',
                style: TextStyle(
                  color: hasTrades ? fgColor : textColor,
                  fontSize: 12,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              if (hasTrades) ...[
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _compactRp(profit),
                    style: TextStyle(
                      color: fgColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(Color? subtext) {
    Widget dot(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: subtext, fontSize: 11)),
          ],
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        dot(_green, 'Profit'),
        const SizedBox(width: 16),
        dot(_red, 'Loss'),
        const SizedBox(width: 16),
        dot(const Color(0xFFF59E0B), 'BE / 0'),
      ],
    );
  }

  void _showDayTrades(int dayNum) {
    final date = DateTime(_month.year, _month.month, dayNum);
    final dayTrades = _journals
        .where((j) =>
            j.entryDate.year == date.year &&
            j.entryDate.month == date.month &&
            j.entryDate.day == date.day)
        .toList();
    final total =
        dayTrades.fold<double>(0, (s, j) => s + j.signedProfitLoss);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  DateFormat('EEEE, d MMM yyyy').format(date),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  _fullRp(total),
                  style: TextStyle(
                    color: total > 0 ? _green : (total < 0 ? _red : textColor),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...dayTrades.map((j) => _buildTradeRow(j, textColor, subtext)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTradeRow(TradingJournal j, Color textColor, Color? subtext) {
    final pl = j.signedProfitLoss;
    final plColor = pl > 0 ? _green : (pl < 0 ? _red : textColor);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TradingJournalDetailPage(journal: j),
          ),
        ).then((_) => _load());
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: j.tradeType == 'buy'
                    ? _green.withValues(alpha: 0.15)
                    : _red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                j.tradeTypeLabel,
                style: TextStyle(
                  color: j.tradeType == 'buy' ? _green : _red,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(j.pair,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  Text(
                    '${DateFormat('HH:mm').format(j.entryDate)} • ${j.statusLabel}',
                    style: TextStyle(color: subtext, fontSize: 11),
                  ),
                ],
              ),
            ),
            Text(
              pl != 0 ? _fullRp(pl) : '-',
              style: TextStyle(
                color: plColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
