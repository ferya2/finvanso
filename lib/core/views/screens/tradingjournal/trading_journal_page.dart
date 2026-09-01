import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/daily_summary.dart';
import '../../../models/trading_journal.dart';
import '../../../services/sheet_sync_service.dart';
import '../../../services/trading_journal_service.dart';
import '../../../services/trading_settings_service.dart';
import 'add_trading_journal_page.dart';
import 'sheet_sync_settings_page.dart';
import 'trading_calendar_page.dart';
import 'trading_journal_detail_page.dart';

class TradingJournalPage extends StatefulWidget {
  const TradingJournalPage({super.key});

  @override
  State<TradingJournalPage> createState() => _TradingJournalPageState();
}

class _TradingJournalPageState extends State<TradingJournalPage> {
  final TradingJournalService _journalService = TradingJournalService();
  final TradingSettingsService _settingsService = TradingSettingsService.instance;
  final SheetSyncService _sync = SheetSyncService.instance;

  List<TradingJournal> _journals = [];
  Map<String, dynamic> _stats = {};
  DailySummary? _todaySummary;
  bool _isLoading = true;
  bool _syncing = false;
  String _selectedFilter = 'Semua';

  final List<String> _filters = ['Semua', 'Open', 'Win', 'Loss'];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// On open: pull from spreadsheet first (if configured), then show data.
  Future<void> _bootstrap() async {
    if (await _sync.isConfigured) {
      setState(() => _syncing = true);
      await _journalService.fullSync();
      if (!mounted) return;
      setState(() => _syncing = false);
    }
    await _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final settings = await _settingsService.get();
      final journals = await _journalService.getJournals();
      final stats = await _journalService.getStatistics();
      if (mounted) {
        setState(() {
          _journals = journals;
          _stats = stats;
          _todaySummary = _computeTodaySummary(journals, settings);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  DailySummary? _computeTodaySummary(
      List<TradingJournal> journals, TradingSettings settings) {
    final now = DateTime.now();
    final todays = journals.where((j) =>
        j.entryDate.year == now.year &&
        j.entryDate.month == now.month &&
        j.entryDate.day == now.day).toList();
    if (todays.isEmpty) return null;
    return DailySummary(
      date: DateTime(now.year, now.month, now.day),
      entries: todays,
      dailyTarget: settings.dailyTarget,
      maxDailyLoss: settings.maxDailyLoss,
    );
  }

  Future<void> _syncNow() async {
    if (!await _sync.isConfigured) {
      if (!mounted) return;
      _openSyncSettings();
      return;
    }
    setState(() => _syncing = true);
    final result = await _journalService.fullSync();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.ok ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      ),
    );
    await _loadData();
  }

  Future<void> _openSyncSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SheetSyncSettingsPage()),
    );
    if (mounted) _loadData();
  }

  String _formatRp(double value) {
    final fmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return fmt.format(value);
  }

  List<TradingJournal> get _filteredJournals {
    switch (_selectedFilter) {
      case 'Open':
        return _journals.where((j) => j.status == 'open').toList();
      case 'Win':
        return _journals.where((j) => j.status == 'win').toList();
      case 'Loss':
        return _journals.where((j) => j.status == 'loss').toList();
      default:
        return _journals;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Jurnal Trading',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month_rounded, color: subtextColor),
            tooltip: 'Kalender P/L',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TradingCalendarPage()),
              );
              if (mounted) _loadData();
            },
          ),
          IconButton(
            icon: _syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF6366F1),
                    ),
                  )
                : Icon(Icons.sync_rounded, color: subtextColor),
            tooltip: 'Sinkron spreadsheet',
            onPressed: _syncing ? null : _syncNow,
          ),
          IconButton(
            icon: Icon(Icons.cloud_outlined, color: subtextColor),
            tooltip: 'Pengaturan sinkronisasi',
            onPressed: _openSyncSettings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTradingJournalPage()),
          );
          if (result == true) {
            _loadData();
          }
        },
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: const Color(0xFF6366F1),
              child: CustomScrollView(
                slivers: [
                  // Today's Daily Summary
                  if (_todaySummary != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: _buildDailySummaryCard(
                            _todaySummary!, isDark, textColor, subtextColor, cardColor),
                      ),
                    ),

                  // Statistics Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildStatsCard(isDark, textColor, subtextColor, cardColor),
                    ),
                  ),

                  // Filter Chips
                  SliverToBoxAdapter(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        itemBuilder: (context, index) {
                          final filter = _filters[index];
                          final isSelected = filter == _selectedFilter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedFilter = filter),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF6366F1)
                                      : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.grey[700]),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // Journal List
                  _filteredJournals.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.book_outlined, color: subtextColor, size: 64),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum ada jurnal trading',
                                  style: TextStyle(color: subtextColor, fontSize: 16),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap + untuk menambah jurnal baru',
                                  style: TextStyle(color: subtextColor?.withValues(alpha: 0.7), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final journal = _filteredJournals[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildJournalCard(journal, isDark, textColor, subtextColor, cardColor),
                                );
                              },
                              childCount: _filteredJournals.length,
                            ),
                          ),
                        ),

                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }

  Widget _buildDailySummaryCard(
    DailySummary summary,
    bool isDark,
    Color textColor,
    Color? subtextColor,
    Color cardColor,
  ) {
    final profit = summary.profitHarian;
    final profitColor =
        profit > 0 ? const Color(0xFF10B981) : (profit < 0 ? const Color(0xFFEF4444) : textColor);
    final progress = summary.dailyTarget > 0
        ? (profit / summary.dailyTarget).clamp(-1.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: summary.maxLossExceeded
              ? const Color(0xFFEF4444).withValues(alpha: 0.5)
              : (summary.targetHit
                  ? const Color(0xFF10B981).withValues(alpha: 0.5)
                  : Colors.transparent),
          width: 1.5,
        ),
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
              Icon(Icons.today_rounded, color: const Color(0xFF6366F1), size: 20),
              const SizedBox(width: 8),
              Text(
                'Ringkasan Hari Ini',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (summary.targetHit)
                _pill('Target Hit', const Color(0xFF10B981))
              else if (summary.maxLossExceeded)
                _pill('Max Loss!', const Color(0xFFEF4444)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _formatRp(profit),
            style: TextStyle(
              color: profitColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Profit Harian • target ${_formatRp(summary.dailyTarget)}',
            style: TextStyle(color: subtextColor, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress < 0 ? 0 : progress,
              minHeight: 8,
              backgroundColor:
                  (isDark ? Colors.grey[800] : Colors.grey[200]),
              valueColor: AlwaysStoppedAnimation(
                summary.maxLossExceeded
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _summaryMetric(
                    'Entry', '${summary.entryCount}', textColor, subtextColor),
              ),
              Expanded(
                child: _summaryMetric('Win Rate',
                    '${summary.winRate.toStringAsFixed(0)}%', textColor, subtextColor),
              ),
              Expanded(
                child: _summaryMetric(
                    'W/L/BE',
                    '${summary.wins}/${summary.losses}/${summary.breakeven}',
                    textColor,
                    subtextColor),
              ),
              Expanded(
                child: _summaryMetric(
                    'Floating',
                    summary.floatingMax > 0 ? _formatRp(summary.floatingMax) : '-',
                    textColor,
                    subtextColor),
              ),
            ],
          ),
          if (summary.maxLossExceeded) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Color(0xFFEF4444), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Batas rugi harian tercapai. Pertimbangkan stop trading hari ini.',
                      style: TextStyle(
                          color: const Color(0xFFEF4444), fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _summaryMetric(
      String label, String value, Color textColor, Color? subtextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: subtextColor, fontSize: 11)),
      ],
    );
  }

  Widget _buildStatsCard(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    final winRate = _stats['winRate'] ?? 0.0;
    final totalR = _stats['totalR'] ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistik Trading',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_stats['totalTrades'] ?? 0} trades',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem('Win Rate', '${winRate.toStringAsFixed(1)}%',
                    winRate >= 50 ? Colors.greenAccent : Colors.redAccent),
              ),
              Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.2)),
              Expanded(
                child: _buildStatItem('Wins', '${_stats['wins'] ?? 0}', Colors.greenAccent),
              ),
              Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.2)),
              Expanded(
                child: _buildStatItem('Losses', '${_stats['losses'] ?? 0}', Colors.redAccent),
              ),
              Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.2)),
              Expanded(
                child: _buildStatItem(
                    'Total R', '${totalR >= 0 ? '+' : ''}${totalR.toStringAsFixed(2)}R',
                    totalR >= 0 ? Colors.greenAccent : Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildJournalCard(
    TradingJournal journal,
    bool isDark,
    Color textColor,
    Color? subtextColor,
    Color cardColor,
  ) {
    Color statusColor;
    IconData statusIcon;
    switch (journal.status) {
      case 'win':
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.trending_up_rounded;
        break;
      case 'loss':
        statusColor = const Color(0xFFEF4444);
        statusIcon = Icons.trending_down_rounded;
        break;
      case 'breakeven':
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.trending_flat_rounded;
        break;
      default:
        statusColor = const Color(0xFF6366F1);
        statusIcon = Icons.access_time_rounded;
    }

    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TradingJournalDetailPage(journal: journal)),
        );
        if (result == true) {
          _loadData();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: journal.status == 'open'
              ? Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3), width: 1)
              : null,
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
          children: [
            Row(
              children: [
                // Pair & Type
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 22),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: journal.tradeType == 'buy'
                              ? const Color(0xFF10B981).withValues(alpha: 0.2)
                              : const Color(0xFFEF4444).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          journal.tradeTypeLabel,
                          style: TextStyle(
                            color: journal.tradeType == 'buy' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            journal.pair,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              journal.statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(journal.entryDate),
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'RR 1:${journal.riskRewardRatio.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (journal.profitLossR != null)
                      Text(
                        '${journal.profitLossR! >= 0 ? '+' : ''}${journal.profitLossR!.toStringAsFixed(2)}R',
                        style: TextStyle(
                          color: journal.profitLossR! >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Price Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildPriceItem('Entry', journal.entryPrice.toString(), subtextColor!),
                  ),
                  Container(width: 1, height: 30, color: subtextColor.withValues(alpha: 0.2)),
                  Expanded(
                    child: _buildPriceItem('SL', journal.stopLoss.toString(), const Color(0xFFEF4444)),
                  ),
                  Container(width: 1, height: 30, color: subtextColor.withValues(alpha: 0.2)),
                  Expanded(
                    child: _buildPriceItem('TP', journal.takeProfit.toString(), const Color(0xFF10B981)),
                  ),
                  if (journal.exitPrice != null) ...[
                    Container(width: 1, height: 30, color: subtextColor.withValues(alpha: 0.2)),
                    Expanded(
                      child: _buildPriceItem('Exit', journal.exitPrice.toString(), const Color(0xFF6366F1)),
                    ),
                  ],
                ],
              ),
            ),
            if (journal.strategy != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.psychology_rounded, size: 14, color: subtextColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      journal.strategy!,
                      style: TextStyle(color: subtextColor, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPriceItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.7),
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
