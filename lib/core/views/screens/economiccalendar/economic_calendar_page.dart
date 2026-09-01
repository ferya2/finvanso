import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/economic_event.dart';
import '../../../services/economic_calendar_service.dart';
import 'economic_event_detail_page.dart';

class EconomicCalendarPage extends StatefulWidget {
  const EconomicCalendarPage({super.key});

  @override
  State<EconomicCalendarPage> createState() => _EconomicCalendarPageState();
}

class _EconomicCalendarPageState extends State<EconomicCalendarPage> with SingleTickerProviderStateMixin {
  final EconomicCalendarService _calendarService = EconomicCalendarService();
  List<EconomicEvent> _allEvents = [];
  List<EconomicEvent> _filteredEvents = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';
  late TabController _tabController;

  final List<String> _filters = ['Semua', 'Tinggi', 'Sedang', 'Rendah'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1); // Default to Today
    _loadEvents();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final events = await _calendarService.getEconomicEvents();
      if (mounted) {
        setState(() {
          _allEvents = events;
          _applyFilter();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _applyFilter() {
    if (_selectedFilter == 'Semua') {
      _filteredEvents = List.from(_allEvents);
    } else if (_selectedFilter == 'Tinggi') {
      _filteredEvents = _allEvents.where((e) => e.impact.toLowerCase() == 'high').toList();
    } else if (_selectedFilter == 'Sedang') {
      _filteredEvents = _allEvents.where((e) => e.impact.toLowerCase() == 'medium').toList();
    } else {
      _filteredEvents = _allEvents.where((e) => e.impact.toLowerCase() == 'low').toList();
    }
  }

  List<EconomicEvent> _getEventsForTab(int tabIndex) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _filteredEvents.where((event) {
      final eventDate = DateTime(event.date.year, event.date.month, event.date.day);
      switch (tabIndex) {
        case 0: // Yesterday & Before
          return eventDate.isBefore(today);
        case 1: // Today
          return eventDate == today;
        case 2: // Tomorrow & After
          return eventDate.isAfter(today);
        default:
          return true;
      }
    }).toList();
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
          'Kalender Ekonomi',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: subtextColor),
            onPressed: _loadEvents,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Filter chips
              Container(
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
                        onTap: () {
                          setState(() {
                            _selectedFilter = filter;
                            _applyFilter();
                          });
                        },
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
              const SizedBox(height: 12),
              // Tab bar
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF6366F1),
                unselectedLabelColor: subtextColor,
                indicatorColor: const Color(0xFF6366F1),
                indicatorWeight: 3,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                tabs: const [
                  Tab(text: 'Kemarin'),
                  Tab(text: 'Hari Ini'),
                  Tab(text: 'Besok'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildEventList(_getEventsForTab(0), isDark, textColor, subtextColor, cardColor, 'Kemarin'),
                _buildEventList(_getEventsForTab(1), isDark, textColor, subtextColor, cardColor, 'Hari Ini'),
                _buildEventList(_getEventsForTab(2), isDark, textColor, subtextColor, cardColor, 'Besok'),
              ],
            ),
    );
  }

  Widget _buildEventList(
    List<EconomicEvent> events,
    bool isDark,
    Color textColor,
    Color? subtextColor,
    Color cardColor,
    String tabName,
  ) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy_rounded, color: subtextColor, size: 64),
            const SizedBox(height: 16),
            Text(
              'Tidak ada event untuk $tabName',
              style: TextStyle(color: subtextColor, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Coba ubah filter atau periksa tanggal lain',
              style: TextStyle(color: subtextColor?.withValues(alpha: 0.7), fontSize: 13),
            ),
          ],
        ),
      );
    }

    // Group events by date
    final groupedEvents = <String, List<EconomicEvent>>{};
    for (final event in events) {
      final dateKey = _formatDateHeader(event.date);
      groupedEvents.putIfAbsent(dateKey, () => []).add(event);
    }

    return RefreshIndicator(
      onRefresh: _loadEvents,
      color: const Color(0xFF6366F1),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedEvents.length,
        itemBuilder: (context, index) {
          final dateKey = groupedEvents.keys.elementAt(index);
          final dateEvents = groupedEvents[dateKey]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (index != 0) const SizedBox(height: 20),
              // Date header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  dateKey,
                  style: const TextStyle(
                    color: Color(0xFF6366F1),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Events for this date
              ...dateEvents.map((event) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildEventCard(event, isDark, textColor, subtextColor, cardColor),
              )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventCard(
    EconomicEvent event,
    bool isDark,
    Color textColor,
    Color? subtextColor,
    Color cardColor,
  ) {
    Color impactColor;
    IconData impactIcon;
    switch (event.impact.toLowerCase()) {
      case 'high':
        impactColor = const Color(0xFFEF4444);
        impactIcon = Icons.trending_up_rounded;
        break;
      case 'medium':
        impactColor = const Color(0xFFF59E0B);
        impactIcon = Icons.trending_flat_rounded;
        break;
      default:
        impactColor = const Color(0xFF10B981);
        impactIcon = Icons.trending_down_rounded;
    }

    final timeFormat = DateFormat('HH:mm');
    final bool hasActual = event.actual != null && event.actual!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EconomicEventDetailPage(event: event),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: hasActual ? Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3), width: 1) : null,
          boxShadow: isDark ? null : [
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
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: subtextColor),
                          const SizedBox(width: 4),
                          Text(
                            timeFormat.format(event.date),
                            style: TextStyle(color: subtextColor, fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              event.country,
                              style: TextStyle(color: subtextColor, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              event.category,
                              style: const TextStyle(color: Color(0xFF6366F1), fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: impactColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(impactIcon, color: impactColor, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            event.impactLevel,
                            style: TextStyle(
                              color: impactColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasActual) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Released',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Data preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDataPreview('Aktual', event.actual ?? '-', hasActual ? const Color(0xFF10B981) : subtextColor!),
                  ),
                  Container(width: 1, height: 30, color: subtextColor?.withValues(alpha: 0.2)),
                  Expanded(
                    child: _buildDataPreview('Prediksi', event.forecast ?? '-', const Color(0xFF6366F1)),
                  ),
                  Container(width: 1, height: 30, color: subtextColor?.withValues(alpha: 0.2)),
                  Expanded(
                    child: _buildDataPreview('Sebelumnya', event.previous ?? '-', subtextColor!),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataPreview(String label, String value, Color color) {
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
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);

    if (eventDate == today) {
      return 'Hari Ini';
    } else if (eventDate == today.add(const Duration(days: 1))) {
      return 'Besok';
    } else if (eventDate == today.subtract(const Duration(days: 1))) {
      return 'Kemarin';
    } else {
      return DateFormat('EEEE, dd MMMM yyyy').format(date);
    }
  }
}
