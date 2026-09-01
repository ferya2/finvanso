import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/economic_event.dart';

class EconomicCalendarService {
  // Using FXStreet Economic Calendar API (free, no auth required)
  // Alternative: Investing.com calendar widget data
  static const String _baseUrl = 'https://nfs.faireconomy.media/ff_calendar_thisweek.json';

  static const String _cacheDataKey = 'econ_calendar_cache';
  static const String _cacheDateKey = 'econ_calendar_cache_date';

  /// Returns economic events, cached per calendar day to avoid hitting the
  /// API rate limit. Within the same day the cache is reused; the data is only
  /// re-fetched after the day changes (when the app is next opened) or when
  /// [forceRefresh] is true.
  Future<List<EconomicEvent>> getEconomicEvents({bool forceRefresh = false}) async {
    final todayKey = _todayKey();

    if (!forceRefresh) {
      final cached = await _readCache(expectedDateKey: todayKey);
      if (cached != null) return cached;
    }

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        final events = data.map((json) => _parseForexFactoryEvent(json)).toList();

        // Sort by date
        events.sort((a, b) => a.date.compareTo(b.date));

        // Filter to show upcoming events (today and future)
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        final upcoming = events.where((event) {
          final eventDate = DateTime(event.date.year, event.date.month, event.date.day);
          return eventDate.isAfter(today.subtract(const Duration(days: 1)));
        }).toList();

        await _writeCache(upcoming, todayKey);
        return upcoming;
      }
      // On non-200, fall back to any cache (even stale) before dummy data.
      return await _readCache() ?? _getDummyEvents();
    } catch (_) {
      return await _readCache() ?? _getDummyEvents();
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  /// Reads cached events. If [expectedDateKey] is given, only returns the cache
  /// when it was stored on that day (otherwise returns null = needs refresh).
  Future<List<EconomicEvent>?> _readCache({String? expectedDateKey}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedDate = prefs.getString(_cacheDateKey);
      final storedData = prefs.getString(_cacheDataKey);
      if (storedData == null || storedDate == null) return null;
      if (expectedDateKey != null && storedDate != expectedDateKey) return null;
      final List<dynamic> list = json.decode(storedData);
      return list
          .map((e) => EconomicEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCache(List<EconomicEvent> events, String dateKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(events.map((e) => e.toJson()).toList());
      await prefs.setString(_cacheDataKey, encoded);
      await prefs.setString(_cacheDateKey, dateKey);
    } catch (_) {
      // ignore cache write errors
    }
  }

  EconomicEvent _parseForexFactoryEvent(Map<String, dynamic> json) {
    String impact = 'low';
    final impactValue = json['impact'];
    if (impactValue == 'High') {
      impact = 'high';
    } else if (impactValue == 'Medium') {
      impact = 'medium';
    } else if (impactValue == 'Low') {
      impact = 'low';
    }

    // Parse date from format "01-02-2026"
    DateTime eventDate = DateTime.now();
    if (json['date'] != null) {
      try {
        final parts = json['date'].toString().split('-');
        if (parts.length == 3) {
          eventDate = DateTime(
            int.parse(parts[2]), // year
            int.parse(parts[0]), // month
            int.parse(parts[1]), // day
          );
        }
      } catch (_) {}
    }

    return EconomicEvent(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? 'Unknown Event',
      country: json['country'] ?? 'Unknown',
      countryCode: _getCountryCode(json['country'] ?? ''),
      date: eventDate,
      impact: impact,
      actual: json['actual']?.toString(),
      forecast: json['forecast']?.toString(),
      previous: json['previous']?.toString(),
      category: _getCategoryFromTitle(json['title'] ?? ''),
    );
  }

  String _getCountryCode(String country) {
    final codes = {
      'USD': 'US',
      'EUR': 'EU',
      'GBP': 'GB',
      'JPY': 'JP',
      'AUD': 'AU',
      'CAD': 'CA',
      'CHF': 'CH',
      'CNY': 'CN',
      'NZD': 'NZ',
      'INR': 'IN',
      'IDR': 'ID',
    };
    return codes[country] ?? 'XX';
  }

  String _getCategoryFromTitle(String title) {
    final titleLower = title.toLowerCase();
    if (titleLower.contains('gdp') || titleLower.contains('pdb')) {
      return 'GDP';
    } else if (titleLower.contains('employment') || titleLower.contains('jobs') || titleLower.contains('payroll')) {
      return 'Employment';
    } else if (titleLower.contains('inflation') || titleLower.contains('cpi') || titleLower.contains('ppi')) {
      return 'Inflation';
    } else if (titleLower.contains('rate') || titleLower.contains('fomc') || titleLower.contains('boe') || titleLower.contains('ecb')) {
      return 'Interest Rate';
    } else if (titleLower.contains('retail') || titleLower.contains('sales')) {
      return 'Retail';
    } else if (titleLower.contains('manufacturing') || titleLower.contains('pmi')) {
      return 'Manufacturing';
    } else if (titleLower.contains('trade') || titleLower.contains('balance')) {
      return 'Trade';
    }
    return 'Economic';
  }

  List<EconomicEvent> _getDummyEvents() {
    final now = DateTime.now();
    return [
      EconomicEvent(
        id: '1',
        title: 'Non-Farm Payrolls',
        country: 'USD',
        countryCode: 'US',
        date: now.add(const Duration(days: 1)),
        impact: 'high',
        actual: null,
        forecast: '180K',
        previous: '175K',
        category: 'Employment',
      ),
      EconomicEvent(
        id: '2',
        title: 'ECB Interest Rate Decision',
        country: 'EUR',
        countryCode: 'EU',
        date: now.add(const Duration(days: 2)),
        impact: 'high',
        actual: null,
        forecast: '4.25%',
        previous: '4.25%',
        category: 'Interest Rate',
      ),
      EconomicEvent(
        id: '3',
        title: 'GDP Growth Rate QoQ',
        country: 'GBP',
        countryCode: 'GB',
        date: now.add(const Duration(days: 3)),
        impact: 'high',
        actual: null,
        forecast: '0.3%',
        previous: '0.1%',
        category: 'GDP',
      ),
      EconomicEvent(
        id: '4',
        title: 'Consumer Price Index YoY',
        country: 'JPY',
        countryCode: 'JP',
        date: now,
        impact: 'medium',
        actual: '2.8%',
        forecast: '2.7%',
        previous: '2.6%',
        category: 'Inflation',
      ),
      EconomicEvent(
        id: '5',
        title: 'Retail Sales MoM',
        country: 'AUD',
        countryCode: 'AU',
        date: now.add(const Duration(days: 1)),
        impact: 'medium',
        actual: null,
        forecast: '0.4%',
        previous: '0.3%',
        category: 'Retail',
      ),
      EconomicEvent(
        id: '6',
        title: 'BI Interest Rate Decision',
        country: 'IDR',
        countryCode: 'ID',
        date: now.add(const Duration(days: 4)),
        impact: 'high',
        actual: null,
        forecast: '6.00%',
        previous: '6.00%',
        category: 'Interest Rate',
      ),
      EconomicEvent(
        id: '7',
        title: 'Manufacturing PMI',
        country: 'CNY',
        countryCode: 'CN',
        date: now.add(const Duration(days: 2)),
        impact: 'medium',
        actual: null,
        forecast: '50.5',
        previous: '50.3',
        category: 'Manufacturing',
      ),
      EconomicEvent(
        id: '8',
        title: 'Trade Balance',
        country: 'CAD',
        countryCode: 'CA',
        date: now.add(const Duration(days: 5)),
        impact: 'low',
        actual: null,
        forecast: '-2.5B',
        previous: '-3.1B',
        category: 'Trade',
      ),
    ];
  }
}
