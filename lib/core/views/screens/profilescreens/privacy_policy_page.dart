import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final List<Map<String, dynamic>> sections = [
      {
        'icon': Icons.info_outline_rounded,
        'title': 'Informasi yang Kami Kumpulkan',
        'content': '''Kami mengumpulkan informasi yang Anda berikan secara langsung kepada kami, termasuk:

• Informasi akun: nama, alamat email, nomor telepon, dan foto profil
• Data keuangan: catatan transaksi, budget, dan target tabungan yang Anda input
• Informasi perangkat: jenis perangkat, sistem operasi, dan pengidentifikasi unik perangkat
• Data penggunaan: fitur yang digunakan, waktu penggunaan, dan preferensi aplikasi''',
      },
      {
        'icon': Icons.security_outlined,
        'title': 'Bagaimana Kami Menggunakan Data',
        'content': '''Kami menggunakan informasi yang dikumpulkan untuk:

• Menyediakan, memelihara, dan meningkatkan layanan kami
• Mengirim notifikasi terkait transaksi dan pengingat budget
• Memberikan laporan dan analisis keuangan personal
• Merespons komentar, pertanyaan, dan permintaan Anda
• Mendeteksi dan mencegah aktivitas penipuan atau tidak sah''',
      },
      {
        'icon': Icons.share_outlined,
        'title': 'Pembagian Informasi',
        'content': '''Kami TIDAK menjual data pribadi Anda. Kami hanya membagikan informasi dalam situasi berikut:

• Dengan persetujuan Anda
• Untuk mematuhi hukum atau proses hukum
• Dengan penyedia layanan pihak ketiga yang membantu operasi kami
• Dalam hal merger, akuisisi, atau penjualan aset perusahaan

Semua pihak ketiga wajib menjaga kerahasiaan data Anda.''',
      },
      {
        'icon': Icons.lock_outline_rounded,
        'title': 'Keamanan Data',
        'content': '''Kami menerapkan langkah-langkah keamanan yang ketat:

• Enkripsi end-to-end untuk semua data sensitif
• Autentikasi dua faktor untuk akses akun
• Pemantauan keamanan 24/7
• Audit keamanan berkala oleh pihak independen
• Penyimpanan data di server yang aman dan terenkripsi

Meskipun demikian, tidak ada metode transmisi internet yang 100% aman.''',
      },
      {
        'icon': Icons.storage_outlined,
        'title': 'Penyimpanan Data',
        'content': '''• Data Anda disimpan selama akun Anda aktif
• Anda dapat meminta penghapusan data kapan saja
• Setelah penghapusan akun, data akan dihapus dalam 30 hari
• Beberapa data mungkin disimpan lebih lama untuk keperluan hukum
• Backup data disimpan dengan enkripsi yang sama''',
      },
      {
        'icon': Icons.person_outline_rounded,
        'title': 'Hak Anda',
        'content': '''Anda memiliki hak untuk:

• Mengakses data pribadi yang kami simpan
• Memperbarui atau memperbaiki data Anda
• Menghapus akun dan data Anda
• Menolak penggunaan data untuk tujuan tertentu
• Mengekspor data Anda dalam format yang dapat dibaca
• Menarik persetujuan kapan saja''',
      },
      {
        'icon': Icons.cookie_outlined,
        'title': 'Cookies & Teknologi Pelacakan',
        'content': '''Kami menggunakan cookies dan teknologi serupa untuk:

• Mengingat preferensi Anda
• Menganalisis penggunaan aplikasi
• Meningkatkan pengalaman pengguna
• Menyediakan konten yang dipersonalisasi

Anda dapat mengatur preferensi cookies di pengaturan aplikasi.''',
      },
      {
        'icon': Icons.child_care_outlined,
        'title': 'Privasi Anak',
        'content': '''Layanan kami tidak ditujukan untuk anak di bawah 13 tahun. Kami tidak secara sengaja mengumpulkan informasi pribadi dari anak-anak. Jika Anda adalah orang tua dan mengetahui anak Anda telah memberikan data, silakan hubungi kami.''',
      },
      {
        'icon': Icons.update_outlined,
        'title': 'Perubahan Kebijakan',
        'content': '''Kami dapat memperbarui kebijakan ini dari waktu ke waktu. Perubahan akan diberitahukan melalui:

• Notifikasi dalam aplikasi
• Email ke alamat terdaftar
• Pembaruan tanggal "Terakhir diperbarui"

Penggunaan berkelanjutan setelah perubahan berarti Anda menyetujui kebijakan baru.''',
      },
    ];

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
          'Kebijakan Privasi',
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
            // Header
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
                    child: const Icon(Icons.privacy_tip_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Privasi Anda Penting',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Terakhir diperbarui: 1 Januari 2026',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Introduction
            Container(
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
              child: Text(
                'Finvanso ("kami") berkomitmen untuk melindungi privasi Anda. Kebijakan Privasi ini menjelaskan bagaimana kami mengumpulkan, menggunakan, dan melindungi informasi pribadi Anda saat Anda menggunakan aplikasi kami.',
                style: TextStyle(
                  color: subtextColor,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Sections
            ...sections.map((section) => Container(
              margin: const EdgeInsets.only(bottom: 16),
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
                      color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(section['icon'] as IconData, color: const Color(0xFF6366F1), size: 22),
                  ),
                  title: Text(
                    section['title'] as String,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        section['content'] as String,
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
            // Contact
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.contact_support_outlined, color: const Color(0xFF6366F1), size: 32),
                  const SizedBox(height: 12),
                  Text(
                    'Ada Pertanyaan?',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jika Anda memiliki pertanyaan tentang Kebijakan Privasi ini, hubungi kami di:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'privacy@finvanso.com',
                    style: TextStyle(
                      color: Color(0xFF6366F1),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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
}
