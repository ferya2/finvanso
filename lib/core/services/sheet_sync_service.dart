import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trading_journal.dart';

class SheetSyncConfig {
  final String webAppUrl;
  final String token;

  const SheetSyncConfig({required this.webAppUrl, required this.token});

  bool get isValid => webAppUrl.trim().isNotEmpty && token.trim().isNotEmpty;
}

class SheetSyncResult {
  final bool ok;
  final String message;
  final List<TradingJournal> remoteEntries;

  const SheetSyncResult({
    required this.ok,
    required this.message,
    this.remoteEntries = const [],
  });
}

/// Two-way sync with a Google Apps Script Web App backed by a Google Sheet.
/// - Push: app writes entries to the sheet (upsert by id).
/// - Pull: app reads all entries from the sheet.
/// Conflict resolution is last-write-wins via [TradingJournal.updatedAt].
class SheetSyncService {
  SheetSyncService._();
  static final SheetSyncService instance = SheetSyncService._();

  static const _urlKey = 'sheet_sync_url';
  static const _tokenKey = 'sheet_sync_token';
  static const _lastSyncKey = 'sheet_sync_last_at';

  Future<SheetSyncConfig?> getConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_urlKey) ?? '';
    final token = prefs.getString(_tokenKey) ?? '';
    if (url.isEmpty || token.isEmpty) return null;
    return SheetSyncConfig(webAppUrl: url, token: token);
  }

  Future<void> saveConfig(SheetSyncConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_urlKey, config.webAppUrl.trim());
    await prefs.setString(_tokenKey, config.token.trim());
  }

  Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_urlKey);
    await prefs.remove(_tokenKey);
    await prefs.remove(_lastSyncKey);
  }

  Future<bool> get isConfigured async => (await getConfig()) != null;

  Future<DateTime?> getLastSyncAt() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_lastSyncKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> _setLastSyncNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Test the connection by performing a ping/get.
  Future<SheetSyncResult> testConnection() async {
    final config = await getConfig();
    if (config == null) {
      return const SheetSyncResult(ok: false, message: 'Belum dikonfigurasi.');
    }
    return _pull(config);
  }

  /// Pull all entries from the sheet.
  Future<List<TradingJournal>> pull() async {
    final config = await getConfig();
    if (config == null) return const [];
    final result = await _pull(config);
    return result.remoteEntries;
  }

  Future<SheetSyncResult> _pull(SheetSyncConfig config) async {
    try {
      final uri = Uri.parse(config.webAppUrl).replace(
        queryParameters: {'token': config.token},
      );
      final resp = await http
          .get(uri)
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode != 200) {
        return SheetSyncResult(
          ok: false,
          message: 'HTTP ${resp.statusCode}. Cek URL Web App.',
        );
      }
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      if (body['error'] != null) {
        return SheetSyncResult(ok: false, message: 'Server: ${body['error']}');
      }
      final list = (body['entries'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TradingJournal.fromJson)
          .toList();
      return SheetSyncResult(
        ok: true,
        message: 'Terhubung. ${list.length} baris di spreadsheet.',
        remoteEntries: list,
      );
    } catch (e) {
      return SheetSyncResult(ok: false, message: _friendlyError(e));
    }
  }

  /// Push (upsert) a list of entries to the sheet.
  Future<SheetSyncResult> push(List<TradingJournal> entries) async {
    final config = await getConfig();
    if (config == null) {
      return const SheetSyncResult(ok: false, message: 'Belum dikonfigurasi.');
    }
    final client = http.Client();
    try {
      final uri = Uri.parse(config.webAppUrl);
      final payload = jsonEncode({
        'token': config.token,
        'action': 'upsert',
        'entries': entries.map((e) => e.toJson()).toList(),
      });

      // Apps Script answers POST with a 302 redirect to googleusercontent.com.
      // Dart's http client does NOT auto-follow redirects for POST, so we
      // follow it manually (the redirect target serves the doPost result).
      final request = http.Request('POST', uri)
        ..followRedirects = false
        ..headers['Content-Type'] = 'text/plain;charset=utf-8'
        ..body = payload;

      var streamed = await client.send(request).timeout(
            const Duration(seconds: 25),
          );
      var resp = await http.Response.fromStream(streamed);

      var redirects = 0;
      while (_isRedirect(resp.statusCode) && redirects < 5) {
        final location = resp.headers['location'];
        if (location == null) break;
        resp = await client
            .get(Uri.parse(location))
            .timeout(const Duration(seconds: 25));
        redirects++;
      }

      if (resp.statusCode != 200) {
        return SheetSyncResult(
          ok: false,
          message: 'HTTP ${resp.statusCode} saat push.',
        );
      }
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      if (body['error'] != null) {
        return SheetSyncResult(ok: false, message: 'Server: ${body['error']}');
      }
      final list = (body['entries'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TradingJournal.fromJson)
          .toList();
      await _setLastSyncNow();
      return SheetSyncResult(ok: true, message: 'Tersinkron.', remoteEntries: list);
    } catch (e) {
      return SheetSyncResult(ok: false, message: _friendlyError(e));
    } finally {
      client.close();
    }
  }

  bool _isRedirect(int code) =>
      code == 301 || code == 302 || code == 303 || code == 307 || code == 308;

  /// Push entries that are likely missing in the sheet without expecting
  /// the merged set back. Used for fire-and-forget on single saves.
  Future<bool> pushQuiet(List<TradingJournal> entries) async {
    final result = await push(entries);
    return result.ok;
  }

  /// Merge two lists by id, keeping the entry with the newest updatedAt.
  List<TradingJournal> mergeByNewest(
    List<TradingJournal> a,
    List<TradingJournal> b,
  ) {
    final map = <String, TradingJournal>{};
    for (final entry in [...a, ...b]) {
      final existing = map[entry.id];
      if (existing == null || entry.updatedAt.isAfter(existing.updatedAt)) {
        map[entry.id] = entry;
      }
    }
    return map.values.toList();
  }

  String _friendlyError(Object e) {
    final s = e.toString();
    if (s.contains('SocketException') || s.contains('Failed host lookup')) {
      return 'Tidak ada koneksi internet.';
    }
    if (s.contains('TimeoutException')) {
      return 'Server tidak merespons (timeout).';
    }
    if (s.contains('FormatException')) {
      return 'Respons server tidak valid. Pastikan Web App di-deploy benar & akses "Anyone".';
    }
    return 'Gagal: $s';
  }
}
