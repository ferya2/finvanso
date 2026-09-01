import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/sheet_sync_service.dart';
import '../../../services/trading_journal_service.dart';
import '../../../services/trading_settings_service.dart';
import '../../../utils/rupiah_input_formatter.dart';

class SheetSyncSettingsPage extends StatefulWidget {
  const SheetSyncSettingsPage({super.key});

  @override
  State<SheetSyncSettingsPage> createState() => _SheetSyncSettingsPageState();
}

class _SheetSyncSettingsPageState extends State<SheetSyncSettingsPage> {
  static const _primary = Color(0xFF6366F1);
  static const _success = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  final _urlController = TextEditingController();
  final _tokenController = TextEditingController();
  final _targetController = TextEditingController();
  final _maxLossController = TextEditingController();
  final _sync = SheetSyncService.instance;
  final _journalService = TradingJournalService();
  final _settingsService = TradingSettingsService.instance;

  bool _loading = true;
  bool _busy = false;
  String? _statusMessage;
  bool? _statusOk;
  DateTime? _lastSyncAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await _sync.getConfig();
    final last = await _sync.getLastSyncAt();
    final settings = await _settingsService.get();
    if (!mounted) return;
    setState(() {
      _urlController.text = config?.webAppUrl ?? '';
      _tokenController.text = config?.token ?? '';
      _targetController.text = formatRupiahPlain(settings.dailyTarget);
      _maxLossController.text = formatRupiahPlain(settings.maxDailyLoss);
      _lastSyncAt = last;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    _targetController.dispose();
    _maxLossController.dispose();
    super.dispose();
  }

  Future<void> _saveTargets() async {
    final target = parseRupiah(_targetController.text);
    final maxLoss = parseRupiah(_maxLossController.text);
    if (target == null || maxLoss == null) {
      _setStatus(false, 'Target & Max Loss harus berupa angka.');
      return;
    }
    await _settingsService.save(
      TradingSettings(dailyTarget: target, maxDailyLoss: maxLoss),
    );
    if (!mounted) return;
    _setStatus(true, 'Target harian tersimpan.');
  }

  Future<void> _save() async {
    final url = _urlController.text.trim();
    final token = _tokenController.text.trim();
    if (url.isEmpty || token.isEmpty) {
      _setStatus(false, 'URL dan Token wajib diisi.');
      return;
    }
    if (!url.startsWith('https://script.google.com/')) {
      _setStatus(false,
          'URL harus dari Google Apps Script (https://script.google.com/...).');
      return;
    }
    await _sync.saveConfig(SheetSyncConfig(webAppUrl: url, token: token));
    if (!mounted) return;
    _setStatus(true, 'Konfigurasi tersimpan.');
  }

  Future<void> _test() async {
    await _save();
    if (_statusOk != true) return;
    setState(() => _busy = true);
    final result = await _sync.testConnection();
    if (!mounted) return;
    setState(() => _busy = false);
    _setStatus(result.ok, result.message);
  }

  Future<void> _syncNow() async {
    await _save();
    if (_statusOk != true) return;
    setState(() => _busy = true);
    final result = await _journalService.fullSync();
    final last = await _sync.getLastSyncAt();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _lastSyncAt = last;
    });
    _setStatus(result.ok, result.message);
  }

  Future<void> _disconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Putuskan Sinkronisasi?'),
        content: const Text(
          'Konfigurasi spreadsheet akan dihapus dari aplikasi. '
          'Data jurnal di aplikasi & spreadsheet tetap aman.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Putuskan', style: TextStyle(color: _danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _sync.clearConfig();
    if (!mounted) return;
    setState(() {
      _urlController.clear();
      _tokenController.clear();
      _lastSyncAt = null;
    });
    _setStatus(true, 'Sinkronisasi diputuskan.');
  }

  void _setStatus(bool ok, String message) {
    setState(() {
      _statusOk = ok;
      _statusMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];
    final inputBg = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Sinkronisasi Spreadsheet',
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
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroCard(cardColor, textColor, subtext),
                  const SizedBox(height: 20),
                  _buildLabel('URL Web App', textColor),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _urlController,
                    hint: 'https://script.google.com/macros/s/.../exec',
                    inputBg: inputBg,
                    textColor: textColor,
                    subtext: subtext,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Token Rahasia', textColor),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _tokenController,
                    hint: 'Token yang sama dengan di Apps Script',
                    inputBg: inputBg,
                    textColor: textColor,
                    subtext: subtext,
                  ),
                  const SizedBox(height: 20),
                  if (_statusMessage != null)
                    _buildStatusBanner(),
                  if (_statusMessage != null) const SizedBox(height: 16),
                  if (_lastSyncAt != null) ...[
                    Text(
                      'Terakhir sinkron: ${_formatDateTime(_lastSyncAt!)}',
                      style: TextStyle(color: subtext, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _busy ? null : _test,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: _primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Test Koneksi',
                              style: TextStyle(color: _primary)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _busy ? null : _syncNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Sinkron Sekarang',
                                  style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _busy ? null : _disconnect,
                      child: const Text('Putuskan Sinkronisasi',
                          style: TextStyle(color: _danger)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTargetCard(cardColor, textColor, subtext, inputBg),
                  const SizedBox(height: 24),
                  _buildGuideCard(cardColor, textColor, subtext),
                ],
              ),
            ),
    );
  }

  Widget _buildTargetCard(
      Color cardColor, Color textColor, Color? subtext, Color inputBg) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: _primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Target Trading Harian',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Dipakai untuk menghitung "Target Hit" & peringatan max loss '
            'di ringkasan harian.',
            style: TextStyle(color: subtext, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Target Profit (Rp)', textColor),
                    const SizedBox(height: 8),
                    _buildField(
                      controller: _targetController,
                      hint: '500.000',
                      inputBg: inputBg,
                      textColor: textColor,
                      subtext: subtext,
                      keyboardType: TextInputType.number,
                      inputFormatters: [RupiahInputFormatter()],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Max Loss (Rp)', textColor),
                    const SizedBox(height: 8),
                    _buildField(
                      controller: _maxLossController,
                      hint: '500.000',
                      inputBg: inputBg,
                      textColor: textColor,
                      subtext: subtext,
                      keyboardType: TextInputType.number,
                      inputFormatters: [RupiahInputFormatter()],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : _saveTargets,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Simpan Target',
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroCard(Color cardColor, Color textColor, Color? subtext) {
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
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.sync_rounded, color: Colors.white, size: 28),
          SizedBox(height: 12),
          Text(
            'Sinkron ke Google Sheets',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Setiap jurnal yang Anda isi otomatis tercatat ke spreadsheet. '
            'Edit di spreadsheet juga ikut tersinkron saat Anda tekan '
            '"Sinkron Sekarang".',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, Color textColor) => Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required Color inputBg,
    required Color textColor,
    required Color? subtext,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(color: textColor, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: subtext, fontSize: 13),
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildStatusBanner() {
    final ok = _statusOk ?? false;
    final color = ok ? _success : _danger;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _statusMessage ?? '',
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard(Color cardColor, Color textColor, Color? subtext) {
    const steps = [
      'Buka sheets.google.com → buat spreadsheet baru.',
      'Menu Extensions → Apps Script.',
      'Hapus kode default, tempel script dari finvanso (file scripts/finvanso_sheet_sync.gs).',
      'Ganti nilai SECRET di script dengan token rahasia Anda.',
      'Klik Deploy → New deployment → tipe "Web app".',
      'Execute as: Me. Who has access: Anyone. Klik Deploy.',
      'Copy "Web app URL" → tempel di kolom URL di atas.',
      'Tempel token yang sama di kolom Token → Test Koneksi.',
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: _primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Cara Setup (sekali saja)',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...steps.asMap().entries.map((e) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${e.key + 1}',
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      e.value,
                      style: TextStyle(
                          color: subtext, fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(
                text: 'scripts/finvanso_sheet_sync.gs',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Path script disalin ke clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16, color: _primary),
            label: const Text('Salin path file script',
                style: TextStyle(color: _primary)),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}
