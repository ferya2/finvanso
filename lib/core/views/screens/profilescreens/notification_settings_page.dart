import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  // Push Notifications
  bool _pushEnabled = true;
  bool _transactionAlert = true;
  bool _budgetAlert = true;
  bool _goalReminder = true;
  bool _newsUpdate = false;
  bool _promoAlert = false;

  // Email Notifications
  bool _emailEnabled = true;
  bool _weeklyReport = true;
  bool _monthlyReport = true;

  // Sound & Vibration
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];
    final dividerColor = isDark ? Colors.grey[800] : Colors.grey[300];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifikasi',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Push Notification Section
            _buildSectionHeader('Notifikasi Push', textColor),
            const SizedBox(height: 12),
            Container(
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
              child: Column(
                children: [
                  _buildMainToggle(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifikasi Push',
                    subtitle: _pushEnabled ? 'Aktif' : 'Nonaktif',
                    value: _pushEnabled,
                    textColor: textColor,
                    subtextColor: subtextColor,
                    isDark: isDark,
                    onChanged: (value) => setState(() {
                      _pushEnabled = value;
                      if (!value) {
                        _transactionAlert = false;
                        _budgetAlert = false;
                        _goalReminder = false;
                        _newsUpdate = false;
                        _promoAlert = false;
                      }
                    }),
                  ),
                  if (_pushEnabled) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Notifikasi Transaksi',
                      subtitle: 'Peringatan saat ada transaksi masuk/keluar',
                      value: _transactionAlert,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _transactionAlert = value),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Peringatan Budget',
                      subtitle: 'Notifikasi saat budget hampir habis',
                      value: _budgetAlert,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _budgetAlert = value),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Pengingat Target',
                      subtitle: 'Reminder untuk menabung rutin',
                      value: _goalReminder,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _goalReminder = value),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Berita & Update',
                      subtitle: 'Tips dan berita keuangan terbaru',
                      value: _newsUpdate,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _newsUpdate = value),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Promo & Penawaran',
                      subtitle: 'Informasi promo dan penawaran menarik',
                      value: _promoAlert,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _promoAlert = value),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Email Notification Section
            _buildSectionHeader('Notifikasi Email', textColor),
            const SizedBox(height: 12),
            Container(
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
              child: Column(
                children: [
                  _buildMainToggle(
                    icon: Icons.email_outlined,
                    title: 'Notifikasi Email',
                    subtitle: _emailEnabled ? 'Aktif' : 'Nonaktif',
                    value: _emailEnabled,
                    textColor: textColor,
                    subtextColor: subtextColor,
                    isDark: isDark,
                    onChanged: (value) => setState(() {
                      _emailEnabled = value;
                      if (!value) {
                        _weeklyReport = false;
                        _monthlyReport = false;
                      }
                    }),
                  ),
                  if (_emailEnabled) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Laporan Mingguan',
                      subtitle: 'Ringkasan keuangan setiap minggu',
                      value: _weeklyReport,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _weeklyReport = value),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(color: dividerColor, height: 1),
                    ),
                    _buildSubToggle(
                      title: 'Laporan Bulanan',
                      subtitle: 'Ringkasan keuangan setiap bulan',
                      value: _monthlyReport,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      isDark: isDark,
                      onChanged: (value) => setState(() => _monthlyReport = value),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Sound & Vibration Section
            _buildSectionHeader('Suara & Getar', textColor),
            const SizedBox(height: 12),
            Container(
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
              child: Column(
                children: [
                  _buildMainToggle(
                    icon: Icons.volume_up_outlined,
                    title: 'Suara Notifikasi',
                    subtitle: _soundEnabled ? 'Aktif' : 'Nonaktif',
                    value: _soundEnabled,
                    textColor: textColor,
                    subtextColor: subtextColor,
                    isDark: isDark,
                    onChanged: (value) => setState(() => _soundEnabled = value),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(color: dividerColor, height: 1),
                  ),
                  _buildMainToggle(
                    icon: Icons.vibration_rounded,
                    title: 'Getar',
                    subtitle: _vibrationEnabled ? 'Aktif' : 'Nonaktif',
                    value: _vibrationEnabled,
                    textColor: textColor,
                    subtextColor: subtextColor,
                    isDark: isDark,
                    onChanged: (value) => setState(() => _vibrationEnabled = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFF6366F1),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Aktifkan notifikasi penting seperti transaksi dan peringatan budget untuk memantau keuangan Anda dengan lebih baik.',
                          style: TextStyle(
                            color: subtextColor,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMainToggle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color textColor,
    required Color? subtextColor,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6366F1), size: 22),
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
                  subtitle,
                  style: TextStyle(
                    color: value ? const Color(0xFF10B981) : subtextColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF6366F1),
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: isDark ? Colors.grey[800] : Colors.grey[300],
          ),
        ],
      ),
    );
  }

  Widget _buildSubToggle({
    required String title,
    required String subtitle,
    required bool value,
    required Color textColor,
    required Color? subtextColor,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 46),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subtextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF6366F1),
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: isDark ? Colors.grey[800] : Colors.grey[300],
          ),
        ],
      ),
    );
  }
}
