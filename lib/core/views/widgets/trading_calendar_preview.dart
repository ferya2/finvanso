import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/trading_journal.dart';

/// Compact current-month P/L calendar preview for the homepage.
class TradingCalendarPreview extends StatelessWidget {
  final List<TradingJournal> journals;
  final VoidCallback onViewAll;

  const TradingCalendarPreview({
    super.key,
    required this.journals,
    required this.onViewAll,
  });

  static const _primary = Color(0xFF6366F1);
  static const _green = Color(0xFF10B981);
  static const _red = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

    final now = DateTime.now();
    final month = DateTime(now.year, now.month, 1);

    // Aggregate P/L per day of the current month.
    final profitByDay = <int, double>{};
    for (final j in journals) {
      if (j.entryDate.year == month.year && j.entryDate.month == month.month) {
        profitByDay.update(
          j.entryDate.day,
          (v) => v + j.signedProfitLoss,
          ifAbsent: () => j.signedProfitLoss,
        );
      }
    }
    final monthTotal = profitByDay.values.fold<double>(0, (s, v) => s + v);

    return GestureDetector(
      onTap: onViewAll,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded,
                    color: _primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Kalender P/L',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Lihat Semua',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _primary, size: 18),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(month),
                  style: TextStyle(color: subtext, fontSize: 12),
                ),
                const Spacer(),
                Text(
                  _fullRp(monthTotal),
                  style: TextStyle(
                    color: monthTotal > 0
                        ? _green
                        : (monthTotal < 0 ? _red : textColor),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildWeekdayHeader(subtext),
            const SizedBox(height: 6),
            _buildMiniGrid(month, profitByDay, isDark, textColor, subtext, now),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayHeader(Color? subtext) {
    const days = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    return Row(
      children: List.generate(days.length, (i) {
        final isWeekend = i >= 5; // Sab, Min
        return Expanded(
          child: Center(
            child: Text(days[i],
                style: TextStyle(
                    color: isWeekend ? Colors.grey : subtext, fontSize: 10)),
          ),
        );
      }),
    );
  }

  Widget _buildMiniGrid(
    DateTime month,
    Map<int, double> profitByDay,
    bool isDark,
    Color textColor,
    Color? subtext,
    DateTime today,
  ) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = month.weekday - 1; // Mon=1
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rows, (row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: List.generate(7, (col) {
              final cellIndex = row * 7 + col;
              final dayNum = cellIndex - leadingEmpty + 1;
              if (dayNum < 1 || dayNum > daysInMonth) {
                return const Expanded(child: SizedBox(height: 30));
              }
              final pl = profitByDay[dayNum];
              final hasTrades = pl != null;
              final isToday = today.year == month.year &&
                  today.month == month.month &&
                  today.day == dayNum;
              final weekday = DateTime(month.year, month.month, dayNum).weekday;
              final isWeekend = weekday == DateTime.saturday ||
                  weekday == DateTime.sunday;

              Color bg;
              Color fg;
              if (!hasTrades) {
                bg = isWeekend
                    ? Colors.grey.withValues(alpha: isDark ? 0.12 : 0.15)
                    : Colors.transparent;
                fg = isWeekend ? Colors.grey : (subtext ?? Colors.grey);
              } else if (pl > 0) {
                bg = _green.withValues(alpha: isDark ? 0.22 : 0.15);
                fg = _green;
              } else if (pl < 0) {
                bg = _red.withValues(alpha: isDark ? 0.22 : 0.15);
                fg = _red;
              } else {
                bg = const Color(0xFFF59E0B).withValues(alpha: 0.15);
                fg = const Color(0xFFF59E0B);
              }

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    height: 30,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday
                          ? Border.all(color: _primary, width: 1.5)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        color: hasTrades ? fg : textColor,
                        fontSize: 11,
                        fontWeight:
                            (hasTrades || isToday) ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  String _fullRp(double v) => NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp',
        decimalDigits: 0,
      ).format(v);
}
