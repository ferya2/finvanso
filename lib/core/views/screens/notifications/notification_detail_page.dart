import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/app_notification.dart';
import '../../../models/trading_journal.dart';
import '../../../services/trading_journal_service.dart';
import '../tradingjournal/trading_journal_detail_page.dart';

class NotificationDetailPage extends StatefulWidget {
  final AppNotification notification;

  const NotificationDetailPage({super.key, required this.notification});

  @override
  State<NotificationDetailPage> createState() => _NotificationDetailPageState();
}

class _NotificationDetailPageState extends State<NotificationDetailPage> {
  static const _primary = Color(0xFF6366F1);
  static const _green = Color(0xFF10B981);
  static const _red = Color(0xFFEF4444);

  final TradingJournalService _journalService = TradingJournalService();
  TradingJournal? _journal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadJournal();
  }

  Future<void> _loadJournal() async {
    final relatedId = widget.notification.relatedId;
    if (relatedId == null) {
      setState(() => _loading = false);
      return;
    }
    final journal = await _journalService.getById(relatedId);
    if (!mounted) return;
    setState(() {
      _journal = journal;
      _loading = false;
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'win':
        return _green;
      case 'loss':
        return _red;
      case 'breakeven':
        return const Color(0xFFF59E0B);
      default:
        return _primary;
    }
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
    final n = widget.notification;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Detail Notifikasi',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNotifCard(n, cardColor, textColor, subtext),
            const SizedBox(height: 20),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: _primary),
                ),
              )
            else if (_journal != null)
              _buildJournalSummary(_journal!, cardColor, textColor, subtext)
            else
              _buildJournalMissing(cardColor, textColor, subtext),
          ],
        ),
      ),
    );
  }

  Widget _buildNotifCard(
      AppNotification n, Color cardColor, Color textColor, Color? subtext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.note_add_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  n.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            n.body,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            DateFormat('EEEE, d MMM yyyy • HH:mm').format(n.createdAt),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalSummary(
      TradingJournal j, Color cardColor, Color textColor, Color? subtext) {
    final statusColor = _statusColor(j.status);
    final pl = j.profitLoss == null ? null : j.signedProfitLoss;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Jurnal',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: j.tradeType == 'buy'
                      ? _green.withValues(alpha: 0.15)
                      : _red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  j.tradeTypeLabel,
                  style: TextStyle(
                    color: j.tradeType == 'buy' ? _green : _red,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                j.pair,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  j.statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _row('Entry', j.entryPrice.toString(), textColor, subtext),
          _row('Stop Loss', j.stopLoss.toString(), textColor, subtext),
          _row('Take Profit', j.takeProfit.toString(), textColor, subtext),
          _row('Lot Size', j.lotSize.toString(), textColor, subtext),
          _row('Risk:Reward', '1:${j.riskRewardRatio.toStringAsFixed(1)}',
              textColor, subtext),
          if (pl != null)
            _row('Profit/Loss', _fullRp(pl), textColor, subtext,
                valueColor: pl > 0 ? _green : (pl < 0 ? _red : textColor)),
          _row('Tanggal', DateFormat('d MMM yyyy, HH:mm').format(j.entryDate),
              textColor, subtext),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TradingJournalDetailPage(journal: j),
                  ),
                );
              },
              icon: const Icon(Icons.open_in_new_rounded,
                  color: Colors.white, size: 18),
              label: const Text('Buka Detail Lengkap',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, Color textColor, Color? subtext,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: subtext, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalMissing(
      Color cardColor, Color textColor, Color? subtext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: subtext, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Jurnal terkait sudah tidak tersedia (mungkin telah dihapus).',
              style: TextStyle(color: subtext, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
