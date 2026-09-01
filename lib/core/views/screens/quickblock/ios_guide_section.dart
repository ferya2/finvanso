import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class IosGuideSection extends StatelessWidget {
  const IosGuideSection({super.key});

  static const _primary = Color(0xFF6366F1);
  static const _secondary = Color(0xFF8B5CF6);
  static const _success = Color(0xFF10B981);
  static const _warning = Color(0xFFF59E0B);

  Future<void> _openSettings(BuildContext context) async {
    final uri = Uri.parse('app-settings:');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _toast(context, 'Tidak bisa membuka Settings dari aplikasi. '
          'Silakan buka manual: Settings → Screen Time.');
    }
  }

  Future<void> _openShortcuts(BuildContext context) async {
    final uri = Uri.parse('shortcuts://');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _toast(context, 'Shortcuts app tidak tersedia. Install dari App Store dulu.');
    }
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtext = isDark ? Colors.grey[500] : Colors.grey[600];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHero(),
        const SizedBox(height: 20),
        _buildMethodCard(
          context: context,
          cardColor: cardColor,
          textColor: textColor,
          subtext: subtext,
          badge: 'Recommended',
          badgeColor: _success,
          icon: Icons.hourglass_top_rounded,
          title: 'Screen Time + Downtime',
          description:
              'Hard block dengan shield bawaan Apple. Paling efektif kalau '
              'Anda set Screen Time Passcode supaya tidak bisa di-bypass cepat.',
          steps: const [
            'Buka Settings → Screen Time → aktifkan kalau belum',
            'Tap "App Limits" → Add Limit → pilih aplikasi trading & sosmed',
            'Set limit 1 menit/hari → centang "Block at End of Limit"',
            'Tap "Use Screen Time Passcode" → buat passcode rahasia',
            '(Opsional) Tap "Downtime" → set jadwal otomatis tiap hari',
          ],
          actionLabel: 'Buka Pengaturan iOS',
          onAction: () => _openSettings(context),
        ),
        const SizedBox(height: 16),
        _buildMethodCard(
          context: context,
          cardColor: cardColor,
          textColor: textColor,
          subtext: subtext,
          badge: 'Optional',
          badgeColor: _warning,
          icon: Icons.bolt_rounded,
          title: 'Shortcuts Automation',
          description:
              'Setiap kali Anda buka aplikasi trading, otomatis muncul '
              'reminder anti-overtrade. Bukan hard-block, tapi cukup '
              'menyentak untuk break impulsive habit.\n\n'
              '⚠️ Catatan: iOS membatasi list app di trigger Shortcuts '
              '— MetaTrader 5, beberapa app broker, dan app yang tidak '
              'mengimplementasi SiriKit kadang TIDAK muncul di list. '
              'Kalau app Anda tidak muncul, lewati metode ini dan andalkan '
              'Screen Time di atas yang menampilkan semua app.',
          steps: const [
            'Buka aplikasi Shortcuts (bawaan iOS)',
            'Tab "Automation" → "+" → "New Automation"',
            'Pilih "App" → pilih app trading → check "Is Opened"',
            'Add Action: "Show Notification" → ketik reminder anti-overtrade',
            'Toggle OFF "Ask Before Running" (iOS 16+) → otomatis jalan',
            'Save',
          ],
          actionLabel: 'Buka Shortcuts',
          onAction: () => _openShortcuts(context),
        ),
        const SizedBox(height: 16),
        _buildInfoCard(cardColor, textColor, subtext),
      ],
    );
  }

  Widget _buildHero() {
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
            'Cegah Overtrade di iOS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'iOS punya privacy yang ketat — aplikasi pihak ketiga tidak '
            'bisa memblokir app lain. Tapi Anda bisa pakai 2 tool gratis '
            'bawaan iOS di bawah ini.',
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

  Widget _buildMethodCard({
    required BuildContext context,
    required Color cardColor,
    required Color textColor,
    required Color? subtext,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required String title,
    required String description,
    required List<String> steps,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(color: subtext, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((entry) {
            final idx = entry.key;
            final text = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
                      '${idx + 1}',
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
                      text,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.open_in_new_rounded,
                  color: Colors.white, size: 18),
              label: Text(
                actionLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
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

  Widget _buildInfoCard(
      Color cardColor, Color textColor, Color? subtext) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: _primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kenapa iOS tidak bisa hard-block seperti Android?',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Apple memberikan API blocking (FamilyControls) hanya untuk '
                  'developer dengan Apple Developer Program berbayar '
                  '(\$99/tahun) dan capability khusus. Untuk pemakaian pribadi '
                  'tanpa biaya, gunakan tools bawaan iOS di atas.',
                  style: TextStyle(
                    color: subtext,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
