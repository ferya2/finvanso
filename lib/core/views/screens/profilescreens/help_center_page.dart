import 'package:flutter/material.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final _searchController = TextEditingController();
  int _expandedIndex = -1;

  final List<Map<String, dynamic>> _faqCategories = [
    {
      'icon': Icons.account_circle_outlined,
      'title': 'Akun & Profil',
      'color': const Color(0xFF6366F1),
      'faqs': [
        {
          'question': 'Bagaimana cara mengubah foto profil?',
          'answer': 'Buka halaman Profil > Edit Profil > Tap pada foto profil > Pilih foto dari galeri atau ambil foto baru dengan kamera.',
        },
        {
          'question': 'Bagaimana cara mengubah password?',
          'answer': 'Buka halaman Profil > Keamanan > Ubah Kata Sandi > Masukkan password lama dan password baru.',
        },
        {
          'question': 'Bagaimana cara menghapus akun?',
          'answer': 'Untuk menghapus akun, hubungi tim supports kami melalui email support@finvanso.com dengan subjek "Hapus Akun".',
        },
      ],
    },
    {
      'icon': Icons.account_balance_wallet_outlined,
      'title': 'Budget & Keuangan',
      'color': const Color(0xFF10B981),
      'faqs': [
        {
          'question': 'Bagaimana cara membuat budget baru?',
          'answer': 'Buka halaman Budget > Tap tombol + > Pilih kategori > Masukkan jumlah budget > Simpan.',
        },
        {
          'question': 'Bagaimana cara mengedit budget yang sudah ada?',
          'answer': 'Swipe card budget ke kanan untuk edit, atau swipe ke kiri untuk menghapus.',
        },
        {
          'question': 'Apa yang terjadi jika budget melebihi limit?',
          'answer': 'Anda akan mendapatkan notifikasi peringatan saat pengeluaran mencapai 80% dan 100% dari budget.',
        },
      ],
    },
    {
      'icon': Icons.savings_outlined,
      'title': 'Target & Tabungan',
      'color': const Color(0xFFF59E0B),
      'faqs': [
        {
          'question': 'Bagaimana cara membuat target tabungan?',
          'answer': 'Buka halaman Perencanaan > Tap "Tambah Target" > Masukkan nama, target, dan deadline > Simpan.',
        },
        {
          'question': 'Bagaimana cara menambah setoran ke target?',
          'answer': 'Tap pada card target > Tap tombol "Tambah Setoran" > Masukkan jumlah > Simpan.',
        },
        {
          'question': 'Apakah bisa memiliki lebih dari satu target?',
          'answer': 'Ya, Anda bisa membuat target tabungan sebanyak yang diinginkan tanpa batasan.',
        },
      ],
    },
    {
      'icon': Icons.notifications_outlined,
      'title': 'Notifikasi',
      'color': const Color(0xFFEF4444),
      'faqs': [
        {
          'question': 'Bagaimana cara mengaktifkan notifikasi?',
          'answer': 'Buka halaman Profil > Notifikasi > Aktifkan toggle untuk jenis notifikasi yang diinginkan.',
        },
        {
          'question': 'Kenapa saya tidak menerima notifikasi?',
          'answer': 'Pastikan notifikasi Finvanso diizinkan di pengaturan HP Anda dan toggle notifikasi di aplikasi sudah aktif.',
        },
      ],
    },
    {
      'icon': Icons.security_outlined,
      'title': 'Keamanan',
      'color': const Color(0xFF8B5CF6),
      'faqs': [
        {
          'question': 'Apakah data saya aman?',
          'answer': 'Ya, semua data dienkripsi end-to-end dan disimpan dengan standar keamanan tinggi.',
        },
        {
          'question': 'Bagaimana cara mengaktifkan biometrik?',
          'answer': 'Buka halaman Profil > Keamanan > Aktifkan toggle Biometrik > Verifikasi dengan sidik jari atau Face ID.',
        },
        {
          'question': 'Lupa PIN, bagaimana cara reset?',
          'answer': 'Buka halaman Keamanan > Ubah PIN > Tap "Lupa PIN" > Verifikasi melalui email > Buat PIN baru.',
        },
      ],
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];
    final inputColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7);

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
          'Pusat Bantuan',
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
            // Header Card
            Container(
              width: double.infinity,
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
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ada yang bisa kami bantu?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cari jawaban dari pertanyaan yang sering diajukan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: inputColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Cari pertanyaan...',
                  hintStyle: TextStyle(color: subtextColor),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6366F1)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Quick Actions
            Text(
              'Butuh Bantuan Cepat?',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickAction(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Live Chat',
                    color: const Color(0xFF10B981),
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    onTap: () => _showComingSoonSnackbar('Live Chat'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAction(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    color: const Color(0xFF6366F1),
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    onTap: () => _showContactEmail(context, isDark, cardColor, textColor, subtextColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAction(
                    icon: Icons.phone_outlined,
                    title: 'Telepon',
                    color: const Color(0xFFF59E0B),
                    cardColor: cardColor,
                    textColor: textColor,
                    isDark: isDark,
                    onTap: () => _showComingSoonSnackbar('Telepon'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // FAQ Categories
            Text(
              'Pertanyaan Umum (FAQ)',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(_faqCategories.length, (categoryIndex) {
              final category = _faqCategories[categoryIndex];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (category['color'] as Color).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(category['icon'] as IconData, color: category['color'] as Color, size: 22),
                    ),
                    title: Text(
                      category['title'] as String,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${(category['faqs'] as List).length} pertanyaan',
                      style: TextStyle(
                        color: subtextColor,
                        fontSize: 12,
                      ),
                    ),
                    children: [
                      const Divider(height: 1),
                      ...List.generate((category['faqs'] as List).length, (faqIndex) {
                        final faq = (category['faqs'] as List)[faqIndex];
                        final isExpanded = _expandedIndex == (categoryIndex * 100 + faqIndex);
                        return Column(
                          children: [
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _expandedIndex = isExpanded ? -1 : (categoryIndex * 100 + faqIndex);
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            faq['question'] as String,
                                            style: TextStyle(
                                              color: textColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                          color: subtextColor,
                                        ),
                                      ],
                                    ),
                                    if (isExpanded) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          faq['answer'] as String,
                                          style: TextStyle(
                                            color: subtextColor,
                                            fontSize: 13,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (faqIndex < (category['faqs'] as List).length - 1)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Divider(color: isDark ? Colors.grey[800] : Colors.grey[300], height: 1),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            // Still need help?
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                  Icon(Icons.help_outline_rounded, color: subtextColor, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Masih butuh bantuan?',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tim support kami siap membantu Anda 24/7',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _showContactEmail(context, isDark, cardColor, textColor, subtextColor),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Hubungi Support',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  Widget _buildQuickAction({
    required IconData icon,
    required String title,
    required Color color,
    required Color cardColor,
    required Color textColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactEmail(BuildContext context, bool isDark, Color cardColor, Color textColor, Color? subtextColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: subtextColor?.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.email_rounded, color: Color(0xFF6366F1), size: 36),
            ),
            const SizedBox(height: 16),
            Text(
              'Hubungi via Email',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'support@finvanso.com',
              style: TextStyle(
                color: subtextColor,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Email disalin ke clipboard'),
                        ],
                      ),
                      backgroundColor: const Color(0xFF10B981),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'Salin Email',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Tutup', style: TextStyle(color: subtextColor)),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoonSnackbar(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Text('$feature akan segera hadir'),
          ],
        ),
        backgroundColor: const Color(0xFF6366F1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
