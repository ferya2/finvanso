import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../services/auth_service.dart';
import '../../../services/backup_service.dart';
import '../auth/login_page.dart';

const _accent = Color(0xFF6366F1);
const _danger = Color(0xFFEF4444);
const _success = Color(0xFF10B981);
const _amber = Color(0xFFF59E0B);

/// "Backup & Restore" hub — cloud (per logged-in user) + local file, covering
/// all app data (trading journal, funded accounts & trades).
class BackupRestorePage extends StatefulWidget {
  const BackupRestorePage({super.key});

  @override
  State<BackupRestorePage> createState() => _BackupRestorePageState();
}

class _BackupRestorePageState extends State<BackupRestorePage> {
  final _auth = AuthService.instance;
  final _backup = BackupService.instance;

  BackupSummary _local = const BackupSummary();
  BackupMeta? _cloudInfo;
  bool _loading = true;
  bool _busy = false;
  String _busyLabel = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final local = await _backup.localSummary();
    BackupMeta? info;
    if (_auth.isLoggedIn && _backup.isCloudReady) {
      try {
        info = await _backup.cloudBackupInfo(_auth.uid!);
      } catch (_) {
        info = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _local = local;
      _cloudInfo = info;
      _loading = false;
    });
  }

  Color _card(bool d) => d ? const Color(0xFF1A1A1A) : Colors.white;
  Color _text(bool d) => d ? Colors.white : const Color(0xFF1A1A1A);
  Color? _muted(bool d) => d ? Colors.grey[400] : Colors.grey[600];
  Color _bord(bool d) => d ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

  Future<void> _run(String label, Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _busyLabel = label;
    });
    try {
      await action();
    } catch (e) {
      _snack('$e'.replaceFirst('Exception: ', ''), _danger);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---- Actions -----------------------------------------------------------

  Future<void> _login() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
    if (ok == true) _load();
  }

  Future<void> _logout() async {
    final ok = await _confirm('Keluar?',
        'Data lokal tetap aman di device. Kamu bisa masuk lagi kapan saja.');
    if (!ok) return;
    await _auth.signOut();
    _load();
  }

  Future<void> _cloudBackup() => _run('Backup ke cloud…', () async {
        await _backup.backupToCloud(_auth.uid!);
        _cloudInfo = await _backup.cloudBackupInfo(_auth.uid!);
        _snack('Backup ke cloud berhasil.', _success);
        if (mounted) setState(() {});
      });

  Future<void> _cloudRestore() async {
    final ok = await _confirm('Restore dari cloud?',
        'Data dari cloud akan digabung ke device ini (versi terbaru yang menang). Lanjut?');
    if (!ok) return;
    await _run('Restore dari cloud…', () async {
      final summary = await _backup.restoreFromCloud(_auth.uid!);
      if (summary == null) {
        _snack('Belum ada backup di cloud.', _amber);
        return;
      }
      await _load();
      _snack('Restore selesai: ${summary.total} item dipulihkan.', _success);
    });
  }

  Future<void> _exportFile() => _run('Menyiapkan file…', () async {
        final bytes = await _backup.exportBlob();
        final dir = await getTemporaryDirectory();
        final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
        final path = '${dir.path}/finvanso_backup_$stamp.fvbackup';
        await File(path).writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(ShareParams(
          files: [XFile(path)],
          subject: 'Finvanso Backup',
          text: 'Backup data Finvanso ($stamp).',
        ));
      });

  Future<void> _importFile() async {
    final result = await FilePicker.pickFiles(withData: true);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes ??
        (file.path != null ? await File(file.path!).readAsBytes() : null);
    if (bytes == null) {
      _snack('Tidak bisa membaca file.', _danger);
      return;
    }
    final ok = await _confirm('Import backup?',
        'Isi file akan digabung ke data device ini (versi terbaru yang menang). Lanjut?');
    if (!ok) return;
    await _run('Mengimpor…', () async {
      final summary = await _backup.importBlob(bytes);
      await _load();
      _snack('Import selesai: ${summary.total} item.', _success);
    });
  }

  Future<bool> _confirm(String title, String body) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card(isDark),
        title: Text(title, style: TextStyle(color: _text(isDark))),
        content: Text(body, style: TextStyle(color: _muted(isDark))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Lanjut',
                  style: TextStyle(color: _accent))),
        ],
      ),
    );
    return res ?? false;
  }

  void _snack(String m, Color c) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m), backgroundColor: c));
  }

  // ---- UI ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: _text(isDark)),
        title: Text('Backup & Restore',
            style:
                TextStyle(color: _text(isDark), fontWeight: FontWeight.bold)),
      ),
      body: Stack(children: [
        _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _summaryCard(isDark),
                  const SizedBox(height: 16),
                  _accountCard(isDark),
                  const SizedBox(height: 16),
                  _cloudCard(isDark),
                  const SizedBox(height: 16),
                  _fileCard(isDark),
                ],
              ),
        if (_busy)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(_busyLabel,
                        style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _shell(bool isDark, {required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card(isDark),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _bord(isDark)),
        ),
        child: child,
      );

  Widget _summaryCard(bool isDark) {
    Widget stat(String label, int value, IconData icon, Color color) => Expanded(
          child: Column(children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text('$value',
                style: TextStyle(
                    color: _text(isDark),
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted(isDark), fontSize: 11)),
          ]),
        );
    return _shell(isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Data di Device',
                style: TextStyle(
                    color: _text(isDark),
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            const SizedBox(height: 14),
            Row(children: [
              stat('Jurnal', _local.journals, Icons.book_rounded, _accent),
              stat('Akun Funded', _local.accounts,
                  Icons.workspace_premium_rounded, const Color(0xFF0F766E)),
              stat('Trade Funded', _local.trades,
                  Icons.candlestick_chart_rounded, const Color(0xFF8B5CF6)),
            ]),
          ],
        ));
  }

  Widget _accountCard(bool isDark) {
    final loggedIn = _auth.isLoggedIn;
    return _shell(isDark,
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (loggedIn ? _success : _muted(isDark)!)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
                loggedIn
                    ? Icons.verified_user_rounded
                    : Icons.person_off_rounded,
                color: loggedIn ? _success : _muted(isDark)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loggedIn ? 'Masuk sebagai' : 'Belum login',
                    style: TextStyle(color: _muted(isDark), fontSize: 12)),
                Text(loggedIn ? (_auth.email ?? 'Akun') : 'Login untuk backup cloud',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: _text(isDark),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ],
            ),
          ),
          loggedIn
              ? TextButton(
                  onPressed: _busy ? null : _logout,
                  child: const Text('Keluar',
                      style: TextStyle(color: _danger)))
              : ElevatedButton(
                  onPressed: _busy ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Login',
                      style: TextStyle(color: Colors.white)),
                ),
        ]));
  }

  Widget _cloudCard(bool isDark) {
    final canCloud = _auth.isLoggedIn && _backup.isCloudReady;
    final info = _cloudInfo;
    return _shell(isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.cloud_rounded, color: _accent, size: 20),
              const SizedBox(width: 8),
              Text('Cloud Backup',
                  style: TextStyle(
                      color: _text(isDark),
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ]),
            const SizedBox(height: 6),
            Text(
              !_backup.isCloudReady
                  ? 'Cloud belum aktif (Firebase belum siap).'
                  : !_auth.isLoggedIn
                      ? 'Login dulu untuk backup ke cloud.'
                      : info?.createdAt != null
                          ? 'Backup terakhir: ${DateFormat('dd MMM yyyy • HH:mm').format(info!.createdAt!)} (${info.itemCount} item).'
                          : 'Belum ada backup di cloud.',
              style: TextStyle(color: _muted(isDark), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: _btn(
                  isDark,
                  'Backup',
                  Icons.cloud_upload_rounded,
                  _accent,
                  canCloud && !_busy ? _cloudBackup : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _btn(
                  isDark,
                  'Restore',
                  Icons.cloud_download_rounded,
                  _success,
                  canCloud && !_busy ? _cloudRestore : null,
                  outlined: true,
                ),
              ),
            ]),
          ],
        ));
  }

  Widget _fileCard(bool isDark) {
    return _shell(isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.folder_zip_rounded, color: _amber, size: 20),
              const SizedBox(width: 8),
              Text('Backup ke File',
                  style: TextStyle(
                      color: _text(isDark),
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ]),
            const SizedBox(height: 6),
            Text(
              'Simpan/muat file .fvbackup (offline, tanpa login). Cocok untuk cadangan manual.',
              style: TextStyle(color: _muted(isDark), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: _btn(isDark, 'Export', Icons.ios_share_rounded, _amber,
                    _busy ? null : _exportFile),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _btn(isDark, 'Import', Icons.file_open_rounded, _amber,
                    _busy ? null : _importFile,
                    outlined: true),
              ),
            ]),
          ],
        ));
  }

  Widget _btn(bool isDark, String label, IconData icon, Color color,
      VoidCallback? onTap,
      {bool outlined = false}) {
    return SizedBox(
      height: 46,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18, color: color),
              label: Text(label, style: TextStyle(color: color)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18, color: Colors.white),
              label: Text(label, style: const TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
    );
  }
}
