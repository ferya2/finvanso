import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/daily_summary.dart';
import '../../../models/economic_event.dart';
import '../../../models/trading_journal.dart';
import '../../../services/auth_service.dart';
import '../../../services/economic_calendar_service.dart';
import '../../../services/sheet_sync_service.dart';
import '../../../services/trading_journal_service.dart';
import '../../../services/trading_settings_service.dart';
import '../../../services/notification_service.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/trading_calendar_preview.dart';
import '../economiccalendar/economic_calendar_page.dart';
import '../economiccalendar/economic_event_detail_page.dart';
import '../funded/funded_home_page.dart';
import '../notifications/notification_list_page.dart';
import '../tradingjournal/trading_calendar_page.dart';
import '../tradingjournal/trading_journal_page.dart';
import '../tradingjournal/trading_journal_detail_page.dart';
import 'monthly_budget_page.dart';
import 'financial_planning_detail_page.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  bool _isBalanceVisible = true;

  // Economic Calendar
  final EconomicCalendarService _calendarService = EconomicCalendarService();
  List<EconomicEvent> _economicEvents = [];
  bool _isLoadingEvents = true;

  // Trading Journal
  final AuthService _auth = AuthService.instance;
  final TradingJournalService _journalService = TradingJournalService();
  final TradingSettingsService _settingsService = TradingSettingsService.instance;
  final SheetSyncService _sync = SheetSyncService.instance;
  List<TradingJournal> _tradingJournals = [];
  Map<String, dynamic> _journalStats = {};
  DailySummary? _todaySummary;
  bool _isLoadingJournals = true;
  int _unreadNotif = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Create staggered animations for 8 sections
    _fadeAnimations = List.generate(8, (index) {
      final start = index * 0.1;
      final end = start + 0.4;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOut),
        ),
      );
    });

    _slideAnimations = List.generate(8, (index) {
      final start = index * 0.1;
      final end = start + 0.4;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
        ),
      );
    });

    _animationController.forward();
    _loadEconomicEvents();
    _loadTradingJournals();
    _loadUnreadNotif();
  }

  Future<void> _loadUnreadNotif() async {
    final count = await NotificationService.instance.unreadCount();
    if (!mounted) return;
    setState(() => _unreadNotif = count);
  }

  Future<void> _loadTradingJournals() async {
    // Keep the notification badge in sync (e.g. after adding a journal).
    _loadUnreadNotif();

    // 1. Show local data immediately so the homepage is never blank when
    //    data exists, even if the network/sync is slow or fails.
    await _refreshFromLocal();

    // 2. Then sync with the spreadsheet in the background and refresh again.
    try {
      if (await _sync.isConfigured) {
        await _journalService.fullSync();
        await _refreshFromLocal();
      }
    } catch (_) {
      // Ignore sync errors; local data is already shown.
    }
  }

  Future<void> _refreshFromLocal() async {
    try {
      final settings = await _settingsService.get();
      final journals = await _journalService.getJournals();
      final stats = await _journalService.getStatistics();
      if (mounted) {
        setState(() {
          _tradingJournals = journals;
          _journalStats = stats;
          _todaySummary = _computeTodaySummary(journals, settings);
          _isLoadingJournals = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingJournals = false);
      }
    }
  }

  DailySummary? _computeTodaySummary(
      List<TradingJournal> journals, TradingSettings settings) {
    final now = DateTime.now();
    final todays = journals
        .where((j) =>
            j.entryDate.year == now.year &&
            j.entryDate.month == now.month &&
            j.entryDate.day == now.day)
        .toList();
    if (todays.isEmpty) return null;
    return DailySummary(
      date: DateTime(now.year, now.month, now.day),
      entries: todays,
      dailyTarget: settings.dailyTarget,
      maxDailyLoss: settings.maxDailyLoss,
    );
  }

  String _formatRp(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  Future<void> _loadEconomicEvents() async {
    try {
      final events = await _calendarService.getEconomicEvents();
      if (mounted) {
        setState(() {
          _economicEvents = events;
          _isLoadingEvents = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingEvents = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildFundedTradersCard(
      bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FundedHomePage()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F766E), Color(0xFF0EA5A4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F766E).withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Funded Traders',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('BARU',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lacak konsistensi, batas rugi & payout akun prop firm (WMT 510Zero, dll).',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, _) {
        final t = _fadeAnimations[index].value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: _slideAnimations[index].value * 30, // px slide-up
            child: Transform.scale(
              scale: 0.96 + 0.04 * t, // subtle scale-in
              child: child,
            ),
          ),
        );
      },
    );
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
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF6366F1),
          onRefresh: () async {
            await _loadTradingJournals();
            await _loadEconomicEvents();
          },
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildAnimatedSection(0, _buildHeader(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 20),
                _buildAnimatedSection(1, _buildTradingSummaryCard(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 16),
                _buildAnimatedSection(2, _isLoadingJournals
                    ? _buildCalendarShimmer(isDark)
                    : TradingCalendarPreview(
                        journals: _tradingJournals,
                        onViewAll: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const TradingCalendarPage()),
                          );
                          if (mounted) _loadTradingJournals();
                        },
                      )),
                const SizedBox(height: 24),
                _buildAnimatedSection(6, _buildFundedTradersCard(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 24),
                _buildAnimatedSection(4, _buildEconomicCalendarSection(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 24),
                _buildAnimatedSection(5, _buildTradingJournalSection(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 32),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildTradingSummaryCard(
      bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    final winRate = (_journalStats['winRate'] ?? 0.0) as double;
    final totalTrades = (_journalStats['totalTrades'] ?? 0) as int;
    final wins = (_journalStats['wins'] ?? 0) as int;
    final losses = (_journalStats['losses'] ?? 0) as int;
    final totalR = (_journalStats['totalR'] ?? 0.0) as double;
    final today = _todaySummary;

    if (_isLoadingJournals) {
      return _buildSummaryShimmer(isDark, cardColor);
    }

    return Column(
      children: [
        // Hero — overall performance
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // Decorative translucent circles for depth
                Positioned(
                  top: -30,
                  right: -20,
                  child: _decorCircle(110, 0.12),
                ),
                Positioned(
                  bottom: -40,
                  left: -25,
                  child: _decorCircle(120, 0.08),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.insights_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'Ringkasan Trading',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$totalTrades trades',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _summaryHeroStat(
                        'Win Rate', '${winRate.toStringAsFixed(0)}%'),
                  ),
                  _heroDivider(),
                  Expanded(
                    child: _summaryHeroStat('Win', '$wins'),
                  ),
                  _heroDivider(),
                  Expanded(
                    child: _summaryHeroStat('Loss', '$losses'),
                  ),
                  _heroDivider(),
                  Expanded(
                    child: _summaryHeroStat(
                      'Total R',
                      '${totalR >= 0 ? '+' : ''}${totalR.toStringAsFixed(1)}R',
                    ),
                  ),
                ],
              ),
            ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Today's progress (or empty prompt)
        if (today != null)
          _buildTodayProgress(today, isDark, textColor, subtextColor, cardColor)
        else
          _buildNoTradesToday(isDark, textColor, subtextColor, cardColor),
      ],
    );
  }

  Widget _decorCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildSummaryShimmer(bool isDark, Color cardColor) {
    return Shimmer(
      isDark: isDark,
      child: Column(
        children: const [
          ShimmerBox(height: 120, radius: 24, width: double.infinity),
          SizedBox(height: 12),
          ShimmerBox(height: 90, radius: 20, width: double.infinity),
        ],
      ),
    );
  }

  Widget _buildCalendarShimmer(bool isDark) {
    return Shimmer(
      isDark: isDark,
      child: const ShimmerBox(
        height: 230,
        radius: 20,
        width: double.infinity,
      ),
    );
  }

  Widget _summaryHeroStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _heroDivider() =>
      Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.2));

  Widget _buildTodayProgress(DailySummary today, bool isDark, Color textColor,
      Color? subtextColor, Color cardColor) {
    final profit = today.profitHarian;
    final profitColor = profit > 0
        ? const Color(0xFF10B981)
        : (profit < 0 ? const Color(0xFFEF4444) : textColor);
    final progress = today.dailyTarget > 0
        ? (profit / today.dailyTarget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: today.maxLossExceeded
              ? const Color(0xFFEF4444).withValues(alpha: 0.5)
              : (today.targetHit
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
              Text(
                'Hari Ini',
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (today.targetHit)
                _summaryPill('Target Hit', const Color(0xFF10B981))
              else if (today.maxLossExceeded)
                _summaryPill('Max Loss!', const Color(0xFFEF4444))
              else
                Text('${today.entryCount} entry',
                    style: TextStyle(color: subtextColor, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _formatRp(profit),
            style: TextStyle(
              color: profitColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'dari target ${_formatRp(today.dailyTarget)}',
            style: TextStyle(color: subtextColor, fontSize: 12),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(
                today.maxLossExceeded
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoTradesToday(
      bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TradingJournalPage()),
        );
        if (result == true) _loadTradingJournals();
      },
      child: Container(
        width: double.infinity,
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_chart_rounded,
                  color: Color(0xFF6366F1), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Belum ada trade hari ini',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap untuk catat jurnal trading',
                    style: TextStyle(color: subtextColor, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: subtextColor, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _summaryPill(String text, Color color) {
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

  ({String text, IconData icon}) _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return (text: 'Selamat Pagi', icon: Icons.wb_sunny_rounded);
    if (h < 15) return (text: 'Selamat Siang', icon: Icons.wb_sunny_outlined);
    if (h < 18) return (text: 'Selamat Sore', icon: Icons.wb_twilight_rounded);
    return (text: 'Selamat Malam', icon: Icons.nightlight_round);
  }

  Widget _buildHeader(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    final greeting = _greeting();
    final dateStr = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(greeting.icon, color: const Color(0xFFF59E0B), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    greeting.text,
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '${_auth.displayLabel} 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (!_auth.isLoggedIn) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Tamu',
                        style: TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                dateStr,
                style: TextStyle(color: subtextColor, fontSize: 12),
              ),
            ],
          ),
        ),
        _buildNotifBell(isDark, textColor, cardColor),
        const SizedBox(width: 12),
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _auth.displayLabel[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotifBell(bool isDark, Color textColor, Color cardColor) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationListPage()),
        );
        if (mounted) _loadUnreadNotif();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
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
            child: Icon(Icons.notifications_outlined, color: textColor, size: 24),
          ),
          if (_unreadNotif > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _unreadNotif > 9 ? '9+' : '$_unreadNotif',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ignore: unused_element  (disembunyikan sementara dari homepage)
  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Saldo',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isBalanceVisible = !_isBalanceVisible;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isBalanceVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isBalanceVisible ? 'Sembunyikan' : 'Tampilkan',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              _isBalanceVisible ? 'Rp 12.450.000' : '••••••••',
              key: ValueKey<bool>(_isBalanceVisible),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildBalanceItem(
                icon: Icons.arrow_downward_rounded,
                label: 'Pemasukan',
                amount: _isBalanceVisible ? '+Rp 5.200.000' : '••••••',
                color: const Color(0xFF10B981),
              ),
              const SizedBox(width: 16),
              _buildBalanceItem(
                icon: Icons.arrow_upward_rounded,
                label: 'Pengeluaran',
                amount: _isBalanceVisible ? '-Rp 2.150.000' : '••••••',
                color: const Color(0xFFEF4444),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem({
    required IconData icon,
    required String label,
    required String amount,
    required Color color,
  }) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                Text(
                  amount,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element  (disembunyikan sementara dari homepage)
  Widget _buildBudgetSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Budget Bulanan',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MonthlyBudgetPage()),
                );
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildBudgetItem(
          icon: Icons.restaurant_rounded,
          title: 'Makanan & Minuman',
          spent: 850000,
          budget: 1500000,
          color: const Color(0xFFFF9500),
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
        ),
        const SizedBox(height: 12),
        _buildBudgetItem(
          icon: Icons.directions_car_rounded,
          title: 'Transportasi',
          spent: 400000,
          budget: 500000,
          color: const Color(0xFF34C759),
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
        ),
        const SizedBox(height: 12),
        _buildBudgetItem(
          icon: Icons.shopping_bag_rounded,
          title: 'Belanja',
          spent: 1200000,
          budget: 1000000,
          color: const Color(0xFFEF4444),
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
        ),
      ],
    );
  }

  void _showBudgetDetail(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final isOverBudget = spent > budget;
    final remaining = budget - spent;

    // Dummy transaction history based on category
    final List<Map<String, dynamic>> transactions = _getTransactionsForCategory(title);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: subtextColor?.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bulan ini',
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, color: subtextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Budget Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Terpakai', 'Rp ${_formatNumber(spent.toInt())}', color, textColor),
                        Container(width: 1, height: 40, color: subtextColor?.withValues(alpha: 0.2)),
                        _buildSummaryItem('Budget', 'Rp ${_formatNumber(budget.toInt())}', const Color(0xFF6366F1), textColor),
                        Container(width: 1, height: 40, color: subtextColor?.withValues(alpha: 0.2)),
                        _buildSummaryItem(
                          'Sisa',
                          '${remaining < 0 ? "-" : ""}Rp ${_formatNumber(remaining.abs().toInt())}',
                          isOverBudget ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                          textColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Transaction List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(tx['icon'] as IconData, color: color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx['name'] as String,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tx['date'] as String,
                                style: TextStyle(
                                  color: subtextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '-Rp ${_formatNumber(tx['amount'] as int)}',
                          style: const TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color, Color textColor) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getTransactionsForCategory(String category) {
    if (category.contains('Makanan')) {
      return [
        {'name': 'Starbucks Coffee', 'date': '1 Jan 2026, 09:30', 'amount': 75000, 'icon': Icons.coffee_rounded},
        {'name': 'GoFood - Ayam Geprek', 'date': '31 Des 2025, 12:15', 'amount': 45000, 'icon': Icons.restaurant_rounded},
        {'name': 'KFC Indonesia', 'date': '30 Des 2025, 19:45', 'amount': 125000, 'icon': Icons.fastfood_rounded},
        {'name': 'Indomaret Snack', 'date': '29 Des 2025, 16:20', 'amount': 35000, 'icon': Icons.local_grocery_store_rounded},
        {'name': 'GrabFood - Sate Padang', 'date': '28 Des 2025, 13:00', 'amount': 55000, 'icon': Icons.restaurant_rounded},
        {'name': 'McDonalds', 'date': '27 Des 2025, 20:30', 'amount': 89000, 'icon': Icons.fastfood_rounded},
        {'name': 'Kopi Kenangan', 'date': '26 Des 2025, 10:15', 'amount': 32000, 'icon': Icons.coffee_rounded},
        {'name': 'Warteg Bu Siti', 'date': '25 Des 2025, 12:30', 'amount': 25000, 'icon': Icons.restaurant_rounded},
      ];
    } else if (category.contains('Transportasi')) {
      return [
        {'name': 'Pertamina Shell', 'date': '1 Jan 2026, 07:00', 'amount': 150000, 'icon': Icons.local_gas_station_rounded},
        {'name': 'Gojek - Ride', 'date': '30 Des 2025, 08:30', 'amount': 25000, 'icon': Icons.motorcycle_rounded},
        {'name': 'Grab - Car', 'date': '28 Des 2025, 18:45', 'amount': 75000, 'icon': Icons.directions_car_rounded},
        {'name': 'Tol Jagorawi', 'date': '27 Des 2025, 06:15', 'amount': 35000, 'icon': Icons.toll_rounded},
        {'name': 'Parkir Mall', 'date': '26 Des 2025, 14:00', 'amount': 15000, 'icon': Icons.local_parking_rounded},
        {'name': 'Gojek - Ride', 'date': '25 Des 2025, 09:00', 'amount': 28000, 'icon': Icons.motorcycle_rounded},
      ];
    } else {
      return [
        {'name': 'Tokopedia - Elektronik', 'date': '1 Jan 2026, 14:20', 'amount': 450000, 'icon': Icons.shopping_cart_rounded},
        {'name': 'Shopee - Fashion', 'date': '30 Des 2025, 11:30', 'amount': 285000, 'icon': Icons.shopping_bag_rounded},
        {'name': 'Uniqlo', 'date': '28 Des 2025, 15:45', 'amount': 399000, 'icon': Icons.checkroom_rounded},
        {'name': 'Lazada - Aksesoris', 'date': '26 Des 2025, 20:00', 'amount': 125000, 'icon': Icons.shopping_cart_rounded},
        {'name': 'Miniso', 'date': '24 Des 2025, 16:30', 'amount': 89000, 'icon': Icons.store_rounded},
      ];
    }
  }

  Widget _buildBudgetItem({
    required IconData icon,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final progress = (spent / budget).clamp(0.0, 1.0);
    final isOverBudget = spent > budget;

    return GestureDetector(
      onTap: () => _showBudgetDetail(
        context,
        icon: icon,
        title: title,
        spent: spent,
        budget: budget,
        color: color,
        isDark: isDark,
        textColor: textColor,
        subtextColor: subtextColor,
        cardColor: cardColor,
      ),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isOverBudget
            ? Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3), width: 1)
            : null,
        boxShadow: isDark ? null : [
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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rp ${_formatNumber(spent.toInt())} / Rp ${_formatNumber(budget.toInt())}',
                      style: TextStyle(
                        color: subtextColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (isOverBudget)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Over',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                isOverBudget ? const Color(0xFFEF4444) : color,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
      ),
    );
  }

  // ignore: unused_element  (disembunyikan sementara dari homepage)
  Widget _buildPlanningSection(bool isDark, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Perencanaan Keuangan',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.add,
                color: Color(0xFF6366F1),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildPlanningCard(
                title: 'Dana Darurat',
                target: 50000000,
                current: 32500000,
                icon: Icons.shield_rounded,
                gradient: const [Color(0xFF10B981), Color(0xFF059669)],
              ),
              const SizedBox(width: 12),
              _buildPlanningCard(
                title: 'Liburan Bali',
                target: 15000000,
                current: 8750000,
                icon: Icons.flight_rounded,
                gradient: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              ),
              const SizedBox(width: 12),
              _buildPlanningCard(
                title: 'iPhone Baru',
                target: 20000000,
                current: 5000000,
                icon: Icons.phone_iphone_rounded,
                gradient: const [Color(0xFFF59E0B), Color(0xFFD97706)],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanningCard({
    required String title,
    required double target,
    required double current,
    required IconData icon,
    required List<Color> gradient,
  }) {
    final progress = (current / target * 100).toInt();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FinancialPlanningDetailPage(
              title: title,
              target: target,
              current: current,
              icon: icon,
              gradient: gradient,
            ),
          ),
        );
      },
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              'Rp ${_formatNumber(current.toInt())}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: current / target,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$progress%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEconomicCalendarSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kalender Ekonomi',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EconomicCalendarPage()),
                );
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoadingEvents)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isDark ? null : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: const Color(0xFF6366F1),
                strokeWidth: 2,
              ),
            ),
          )
        else if (_economicEvents.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                'Tidak ada event ekonomi',
                style: TextStyle(color: subtextColor),
              ),
            ),
          )
        else
          ...(_economicEvents.take(3).map((event) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEconomicEventCard(
              event: event,
              isDark: isDark,
              textColor: textColor,
              subtextColor: subtextColor,
              cardColor: cardColor,
            ),
          ))),
      ],
    );
  }

  Widget _buildEconomicEventCard({
    required EconomicEvent event,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    Color impactColor;
    switch (event.impact.toLowerCase()) {
      case 'high':
        impactColor = const Color(0xFFEF4444);
        break;
      case 'medium':
        impactColor = const Color(0xFFF59E0B);
        break;
      default:
        impactColor = const Color(0xFF10B981);
    }

    final dateFormat = DateFormat('dd MMM, HH:mm');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EconomicEventDetailPage(event: event)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: impactColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  event.countryFlag,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        event.country,
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: subtextColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dateFormat.format(event.date),
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: impactColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                event.impactLevel,
                style: TextStyle(
                  color: impactColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTradingJournalSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jurnal Trading',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TradingJournalPage()),
                );
                if (result == true) {
                  _loadTradingJournals();
                }
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoadingJournals)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isDark ? null : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6366F1),
                strokeWidth: 2,
              ),
            ),
          )
        else if (_tradingJournals.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.book_outlined, color: subtextColor, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada jurnal trading',
                    style: TextStyle(color: subtextColor),
                  ),
                ],
              ),
            ),
          )
        else
          ...(_tradingJournals.take(3).map((journal) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildTradingJournalCard(
              journal: journal,
              isDark: isDark,
              textColor: textColor,
              subtextColor: subtextColor,
              cardColor: cardColor,
            ),
          ))),
      ],
    );
  }

  Widget _buildTradingJournalCard({
    required TradingJournal journal,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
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

    final dateFormat = DateFormat('dd MMM, HH:mm');

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TradingJournalDetailPage(journal: journal)),
        );
        if (result == true) {
          _loadTradingJournals();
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
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(statusIcon, color: statusColor, size: 20),
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: journal.tradeType == 'buy'
                          ? const Color(0xFF10B981).withValues(alpha: 0.2)
                          : const Color(0xFFEF4444).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      journal.tradeTypeLabel,
                      style: TextStyle(
                        color: journal.tradeType == 'buy' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        fontSize: 8,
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
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          journal.statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (journal.profitLossR != null)
                  Text(
                    '${journal.profitLossR! >= 0 ? '+' : ''}${journal.profitLossR!.toStringAsFixed(2)}R',
                    style: TextStyle(
                      color: journal.profitLossR! >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const Text(
                    'Open',
                    style: TextStyle(
                      color: Color(0xFF6366F1),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element  (disembunyikan sementara dari homepage)
  Widget _buildTipsSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tips Keuangan',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTipsCard(
          title: 'Aturan 50/30/20',
          subtitle: 'Strategi mengelola gaji bulanan dengan efektif',
          author: 'Dr. Elizabeth Warren',
          authorRole: 'Ekonom Harvard',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
        ),
        const SizedBox(height: 12),
        _buildTipsCard(
          title: 'Investasi untuk Pemula',
          subtitle: 'Langkah awal memulai investasi dengan aman',
          author: 'Robert Kiyosaki',
          authorRole: 'Financial Educator',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
        ),
      ],
    );
  }

  void _showTipsDetail(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String author,
    required String authorRole,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final tipsContent = _getTipsContent(title);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: subtextColor?.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.lightbulb_outline_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: const Color(0xFF6366F1),
                                    child: Text(
                                      author[0],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          author,
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          authorRole,
                                          style: TextStyle(
                                            color: subtextColor,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, color: subtextColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Read time & category
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_rounded, color: Color(0xFF6366F1), size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${tipsContent['readTime']} menit baca',
                                style: const TextStyle(
                                  color: Color(0xFF6366F1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tipsContent['category'] as String,
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Article content
                    Text(
                      tipsContent['intro'] as String,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Key points
                    ...List.generate(
                      (tipsContent['points'] as List).length,
                      (index) {
                        final point = (tipsContent['points'] as List)[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      point['title'] as String,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      point['desc'] as String,
                                      style: TextStyle(
                                        color: subtextColor,
                                        fontSize: 13,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tipsContent['conclusion'] as String,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        height: 1.6,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Terapkan Sekarang',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getTipsContent(String title) {
    if (title.contains('50/30/20')) {
      return {
        'readTime': 5,
        'category': 'Budgeting',
        'intro': 'Aturan 50/30/20 adalah strategi pengelolaan keuangan yang sederhana namun efektif. Metode ini membagi pendapatan bersih Anda menjadi tiga kategori utama untuk memastikan keseimbangan antara kebutuhan, keinginan, dan tabungan.',
        'points': [
          {
            'title': '50% untuk Kebutuhan',
            'desc': 'Alokasikan setengah dari pendapatan untuk kebutuhan pokok seperti sewa/cicilan rumah, makanan, transportasi, utilitas, dan asuransi kesehatan.',
          },
          {
            'title': '30% untuk Keinginan',
            'desc': 'Gunakan 30% untuk hal-hal yang Anda inginkan tapi tidak esensial: hiburan, makan di luar, hobi, langganan streaming, dan liburan.',
          },
          {
            'title': '20% untuk Tabungan & Investasi',
            'desc': 'Sisihkan 20% untuk dana darurat, tabungan pensiun, investasi, dan pelunasan hutang. Ini adalah fondasi kebebasan finansial Anda.',
          },
        ],
        'conclusion': '"Kunci keberhasilan aturan ini adalah konsistensi. Mulailah dari yang kecil dan tingkatkan seiring waktu." - Dr. Elizabeth Warren',
      };
    } else {
      return {
        'readTime': 7,
        'category': 'Investasi',
        'intro': 'Memulai investasi bisa terasa menakutkan, tapi dengan langkah yang tepat, siapa pun bisa menjadi investor yang sukses. Berikut panduan lengkap untuk pemula yang ingin memulai perjalanan investasi mereka.',
        'points': [
          {
            'title': 'Bangun Dana Darurat Dulu',
            'desc': 'Sebelum berinvestasi, pastikan Anda memiliki dana darurat 3-6 bulan pengeluaran. Ini melindungi investasi Anda dari pencairan prematur.',
          },
          {
            'title': 'Mulai dari Instrumen Rendah Risiko',
            'desc': 'Reksa dana pasar uang atau deposito bisa jadi langkah awal. Pahami produknya sebelum beranjak ke instrumen berisiko lebih tinggi seperti saham.',
          },
          {
            'title': 'Diversifikasi Portfolio',
            'desc': 'Jangan taruh semua telur dalam satu keranjang. Sebarkan investasi ke berbagai instrumen untuk mengurangi risiko.',
          },
          {
            'title': 'Investasi Rutin (Dollar Cost Averaging)',
            'desc': 'Investasikan jumlah tetap secara berkala, terlepas dari kondisi pasar. Ini mengurangi risiko timing yang salah.',
          },
        ],
        'conclusion': '"Investasi terbaik adalah investasi pada diri sendiri. Kedua terbaik adalah memulai sedini mungkin." - Robert Kiyosaki',
      };
    }
  }

  Widget _buildTipsCard({
    required String title,
    required String subtitle,
    required String author,
    required String authorRole,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    return GestureDetector(
      onTap: () => _showTipsDetail(
        context,
        title: title,
        subtitle: subtitle,
        author: author,
        authorRole: authorRole,
        isDark: isDark,
        textColor: textColor,
        subtextColor: subtextColor,
        cardColor: cardColor,
      ),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subtextColor,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      color: subtextColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '$author · $authorRole',
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: subtextColor,
            size: 16,
          ),
        ],
      ),
      ),
    );
  }

  // ignore: unused_element  (disembunyikan sementara dari homepage)
  Widget _buildRecentExpenses(bool isDark, Color textColor, Color? subtextColor, Color cardColor, Color iconBgColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pengeluaran Terakhir',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildExpenseItem(
          icon: Icons.coffee_rounded,
          title: 'Starbucks',
          category: 'Makanan & Minuman',
          amount: -75000,
          date: 'Hari ini, 09:30',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
          iconBgColor: iconBgColor,
        ),
        const SizedBox(height: 12),
        _buildExpenseItem(
          icon: Icons.local_gas_station_rounded,
          title: 'Pertamina',
          category: 'Transportasi',
          amount: -150000,
          date: 'Kemarin, 18:45',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
          iconBgColor: iconBgColor,
        ),
        const SizedBox(height: 12),
        _buildExpenseItem(
          icon: Icons.shopping_cart_rounded,
          title: 'Tokopedia',
          category: 'Belanja',
          amount: -450000,
          date: 'Kemarin, 14:20',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
          iconBgColor: iconBgColor,
        ),
        const SizedBox(height: 12),
        _buildExpenseItem(
          icon: Icons.electric_bolt_rounded,
          title: 'PLN',
          category: 'Tagihan',
          amount: -325000,
          date: '28 Des 2025',
          isDark: isDark,
          textColor: textColor,
          subtextColor: subtextColor,
          cardColor: cardColor,
          iconBgColor: iconBgColor,
        ),
      ],
    );
  }

  Widget _buildExpenseItem({
    required IconData icon,
    required String title,
    required String category,
    required double amount,
    required String date,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
    required Color iconBgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: isDark ? Colors.white70 : Colors.grey[700], size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$category · $date',
                  style: TextStyle(
                    color: subtextColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rp ${_formatNumber(amount.abs().toInt())}',
            style: const TextStyle(
              color: Color(0xFFEF4444),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
