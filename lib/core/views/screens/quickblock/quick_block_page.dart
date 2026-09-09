import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/blocked_app.dart';
import '../../../services/block_history_service.dart';
import '../../../services/quick_block_service.dart';
import 'app_picker_page.dart';
import 'block_history_page.dart';
import 'ios_guide_section.dart';
import 'scalping_guard_page.dart';

class QuickBlockPage extends StatefulWidget {
  const QuickBlockPage({super.key});

  @override
  State<QuickBlockPage> createState() => _QuickBlockPageState();
}

class _QuickBlockPageState extends State<QuickBlockPage>
    with WidgetsBindingObserver {
  static const _primary = Color(0xFF6366F1);
  static const _secondary = Color(0xFF8B5CF6);
  static const _selectedPackagesKey = 'quick_block_selected_packages';
  static const _unblockHour = 6; // 06:00 next day

  final QuickBlockService _service = QuickBlockService.instance;

  Set<String> _selectedPackages = {};
  Map<String, String> _packageNames = {};
  QuickBlockPermissionStatus _permissions =
      QuickBlockPermissionStatus.empty();
  BlockSession? _activeSession;
  bool _loading = true;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  @override


  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionsAndSession();
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_selectedPackagesKey) ?? const [];
    setState(() {
      _selectedPackages = stored.toSet();
    });
    await _refreshPermissionsAndSession();
    if (_service.isSupported && _selectedPackages.isNotEmpty) {
      _hydratePackageNames();
    }
  }

  Future<void> _hydratePackageNames() async {
    try {
      final apps = await _service.getInstalledApps();
      if (!mounted) return;
      setState(() {
        _packageNames = {for (final a in apps) a.packageName: a.appName};
      });
    } catch (_) {
      // ignore
    }
  }

  Future<void> _refreshPermissionsAndSession() async {
    if (!_service.isSupported) {
      setState(() => _loading = false);
      return;
    }
    final perms = await _service.getPermissionStatus();
    final session = await _service.getActiveSession();
    if (!mounted) return;
    setState(() {
      _permissions = perms;
      _activeSession = session;
      _loading = false;
    });
    _restartCountdown();
  }

  void _restartCountdown() {
    _countdownTimer?.cancel();
    if (_activeSession == null) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_activeSession!.remaining == Duration.zero) {
        _countdownTimer?.cancel();
        _refreshPermissionsAndSession();
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _openAppPicker() async {
    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AppPickerPage(initiallySelected: _selectedPackages),
      ),
    );
    if (result == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_selectedPackagesKey, result);
    if (!mounted) return;
    setState(() => _selectedPackages = result.toSet());
    _hydratePackageNames();
  }

  DateTime _computeEndsAt() {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, _unblockHour);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    return target;
  }

  Future<void> _startBlock() async {
    if (_selectedPackages.isEmpty) {
      _showSnack('Pilih minimal satu aplikasi untuk diblokir.');
      return;
    }
    if (!_permissions.allGranted) {
      _showSnack('Berikan semua izin yang diperlukan terlebih dahulu.');
      return;
    }
    final endsAt = _computeEndsAt();
    final confirmed = await _showConfirmDialog(endsAt);
    if (confirmed != true) return;
    final startsAt = DateTime.now();
    final packages = _selectedPackages.toList();
    try {
      await _service.startBlock(
        packages: packages,
        endsAt: endsAt,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnack('Quick Block belum tersedia di build ini.');
      return;
    }
    await BlockHistoryService.instance.addEntry(
      BlockHistoryEntry(
        packages: packages,
        appNames: {for (final p in packages) p: _packageNames[p] ?? p},
        startsAt: startsAt,
        endsAt: endsAt,
      ),
    );
    await _refreshPermissionsAndSession();
    if (!mounted) return;
    _showSnack('Quick Block aktif sampai ${_formatTime(endsAt)}');
  }

  Future<void> _stopBlock() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hentikan Quick Block?'),
        content: const Text(
          'Aplikasi yang diblokir akan langsung dapat dibuka kembali. '
          'Ingat tujuan disiplin Anda — yakin ingin berhenti?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hentikan',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.stopBlock();
    } catch (_) {
      // ignore
    }
    await _refreshPermissionsAndSession();
  }

  Future<bool?> _showConfirmDialog(DateTime endsAt) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aktifkan Quick Block?'),
        content: Text(
          '${_selectedPackages.length} aplikasi akan diblokir sampai '
          '${_formatTime(endsAt)} besok pagi.\n\n'
          'Fokus pada strategi, hindari overtrade.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primary),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Mulai Block',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatTime(DateTime dt) {
    String twoDigit(int n) => n.toString().padLeft(2, '0');
    return '${twoDigit(dt.hour)}:${twoDigit(dt.minute)}';
  }

  String _formatRemaining(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Quick Block',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history_rounded, color: textColor),
            tooltip: 'Riwayat block',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BlockHistoryPage()),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : RefreshIndicator(
              color: _primary,
              onRefresh: _refreshPermissionsAndSession,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildScalpingGuardTile(textColor),
                    const SizedBox(height: 20),
                    if (!_service.isSupported)
                      Platform.isIOS
                          ? const IosGuideSection()
                          : _buildPlatformUnsupportedCard(isDark, textColor)
                    else if (_activeSession != null)
                      _buildActiveSessionCard(isDark, textColor)
                    else ...[
                      _buildIntroCard(isDark),
                      const SizedBox(height: 20),
                      _buildPermissionsCard(isDark, textColor),
                      const SizedBox(height: 20),
                      _buildKeepAliveCard(isDark, textColor),
                      const SizedBox(height: 20),
                      _buildAppsCard(isDark, textColor),
                      const SizedBox(height: 24),
                      _buildStartButton(),
                    ],
                    if (_service.isSupported) ...[
                      const SizedBox(height: 20),
                      _buildHistoryTile(isDark, textColor),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildServiceDownWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEF4444).withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFEF4444), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Enforcement Tidak Aktif',
                  style: TextStyle(
                    color: const Color(0xFFEF4444),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Status Aksesibilitas terdaftar di sistem, tapi service '
            'Finvanso tidak berjalan (umum terjadi setelah app diinstal ulang '
            'via "flutter run"). Aplikasi yang diblokir saat ini BISA dibuka.\n\n'
            'Solusi cepat: Settings → Aksesibilitas → Finvanso Quick Block → '
            'toggle OFF lalu ON kembali.',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _service.openAccessibilitySettings,
              icon: const Icon(Icons.settings_accessibility_rounded,
                  color: Colors.white, size: 18),
              label: const Text(
                'Buka Pengaturan Aksesibilitas',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeepAliveCard(bool isDark, Color textColor) {
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];
    final batteryOk = _permissions.batteryUnrestricted;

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
              Text(
                'Jaga Tetap Aktif',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (batteryOk)
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF10B981), size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sebagian HP (Xiaomi, Oppo, Vivo, Samsung) mematikan Quick Block '
            'saat idle untuk hemat baterai. Aktifkan dua hal ini agar '
            'enforcement tidak mati sendiri.',
            style: TextStyle(color: subtext, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 16),
          _buildKeepAliveRow(
            icon: Icons.battery_saver_rounded,
            title: 'Matikan Optimasi Baterai',
            description: 'Izinkan Finvanso jalan tanpa dibatasi sistem.',
            granted: batteryOk,
            actionLabel: 'Atur',
            onTap: () async {
              await _service.requestDisableBatteryOptimization();
            },
            textColor: textColor,
            subtext: subtext,
          ),
          const SizedBox(height: 12),
          _buildKeepAliveRow(
            icon: Icons.restart_alt_rounded,
            title: 'Izinkan Autostart',
            description: 'Khusus Xiaomi/Oppo/Vivo/Huawei — wajib agar service '
                'hidup lagi setelah HP idle/restart.',
            granted: null,
            actionLabel: 'Buka',
            onTap: () async {
              final opened = await _service.openAutoStartSettings();
              if (!opened && mounted) {
                _showSnack('Buka manual: Settings → Apps → Finvanso → '
                    'Autostart / Background.');
              }
            },
            textColor: textColor,
            subtext: subtext,
          ),
        ],
      ),
    );
  }

  Widget _buildKeepAliveRow({
    required IconData icon,
    required String title,
    required String description,
    required bool? granted,
    required String actionLabel,
    required Future<void> Function() onTap,
    required Color textColor,
    required Color? subtext,
  }) {
    final isGranted = granted == true;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isGranted ? const Color(0xFF10B981) : _primary)
                .withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isGranted ? const Color(0xFF10B981) : _primary,
            size: 20,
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
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(description, style: TextStyle(color: subtext, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (isGranted)
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF10B981), size: 22)
        else
          GestureDetector(
            onTap: () => onTap(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildScalpingGuardTile(Color textColor) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ScalingGuardPage()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_primary, _secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.shield_moon_rounded,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scalping Guard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tier scaling, target harian & auto-lock anti-FOMO',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(bool isDark, Color textColor) {
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BlockHistoryPage()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.history_rounded,
                    color: _primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Block',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lihat sesi Quick Block yang pernah Anda aktifkan',
                      style: TextStyle(color: subtext, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: subtext, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformUnsupportedCard(bool isDark, Color textColor) {
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: _primary, size: 28),
          const SizedBox(height: 12),
          Text(
            Platform.isIOS
                ? 'Belum tersedia di iOS'
                : 'Belum tersedia di platform ini',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fitur Quick Block saat ini hanya tersedia di Android. '
            'Versi iOS sedang dalam tahap pengembangan dan menunggu '
            'persetujuan capability Family Controls dari Apple.',
            style: TextStyle(color: subtext, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_rounded, color: Colors.white, size: 32),
          SizedBox(height: 12),
          Text(
            'Cegah Overtrade,\nBangun Konsistensi',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Block aplikasi trading & sosial media sampai jam 06:00 '
            'besok pagi. Pulih dulu, baru kembali dengan plan.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsCard(bool isDark, Color textColor) {
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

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
              Text(
                'Izin Diperlukan',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_permissions.allGranted)
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF10B981), size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Quick Block butuh tiga izin sistem untuk dapat memblokir aplikasi.',
            style: TextStyle(color: subtext, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 16),
          _buildPermissionRow(
            icon: Icons.analytics_outlined,
            title: 'Usage Access',
            description: 'Untuk membaca aplikasi yang sedang aktif.',
            granted: _permissions.usageAccess,
            onTap: _service.openUsageAccessSettings,
            textColor: textColor,
            subtext: subtext,
          ),
          const SizedBox(height: 12),
          _buildPermissionRow(
            icon: Icons.accessibility_new_rounded,
            title: 'Aksesibilitas',
            description: 'Mendeteksi pembukaan aplikasi yang diblokir.',
            granted: _permissions.accessibility,
            onTap: _service.openAccessibilitySettings,
            textColor: textColor,
            subtext: subtext,
          ),
          const SizedBox(height: 12),
          _buildPermissionRow(
            icon: Icons.layers_outlined,
            title: 'Tampilkan di Atas Aplikasi',
            description: 'Menampilkan layar blokir saat aplikasi dibuka.',
            granted: _permissions.overlay,
            onTap: _service.openOverlaySettings,
            textColor: textColor,
            subtext: subtext,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRow({
    required IconData icon,
    required String title,
    required String description,
    required bool granted,
    required Future<void> Function() onTap,
    required Color textColor,
    required Color? subtext,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: granted ? null : () => onTap(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (granted ? const Color(0xFF10B981) : _primary)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: granted ? const Color(0xFF10B981) : _primary,
                size: 20,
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
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(color: subtext, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (granted)
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF10B981), size: 22)
            else
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Buka',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppsCard(bool isDark, Color textColor) {
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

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
              Text(
                'Aplikasi yang Diblokir',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _openAppPicker,
                child: const Text(
                  'Pilih',
                  style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (_selectedPackages.isEmpty)
            Text(
              'Belum ada aplikasi yang dipilih. Tap "Pilih" untuk menambahkan.',
              style: TextStyle(color: subtext, fontSize: 13, height: 1.4),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedPackages.map((p) {
                final label = _packageNames[p] ?? p;
                return Chip(
                  label: Text(
                    label,
                    style: TextStyle(color: textColor, fontSize: 12),
                  ),
                  backgroundColor: _primary.withValues(alpha: 0.12),
                  side: BorderSide(color: _primary.withValues(alpha: 0.3)),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    final canStart =
        _permissions.allGranted && _selectedPackages.isNotEmpty;
    final endsAt = _computeEndsAt();
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: canStart ? _startBlock : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              disabledBackgroundColor:
                  _primary.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'Block Sampai Besok Pagi',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Akan ter-unblock otomatis pukul ${_formatTime(endsAt)}',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildActiveSessionCard(bool isDark, Color textColor) {
    final session = _activeSession!;
    final remaining = session.remaining;
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final serviceDown = !_permissions.serviceHealthy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (serviceDown) ...[
          _buildServiceDownWarning(),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_primary, _secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const Icon(Icons.lock_rounded,
                  color: Colors.white, size: 36),
              const SizedBox(height: 12),
              const Text(
                'Quick Block Aktif',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _formatRemaining(remaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tersedia kembali pada ${_formatTime(session.endsAt)}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${session.packages.length} Aplikasi Diblokir',
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: session.packages.map((p) {
                  final label = _packageNames[p] ?? p;
                  return Chip(
                    label: Text(
                      label,
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                    backgroundColor: _primary.withValues(alpha: 0.12),
                    side:
                        BorderSide(color: _primary.withValues(alpha: 0.3)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: _stopBlock,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: Color(0xFFEF4444)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text(
            'Hentikan Lebih Awal',
            style: TextStyle(
              color: Color(0xFFEF4444),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
