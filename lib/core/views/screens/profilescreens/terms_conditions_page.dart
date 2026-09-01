import 'package:flutter/material.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final List<Map<String, dynamic>> sections = [
      {
        'number': '1',
        'title': 'Penerimaan Ketentuan',
        'content': '''Dengan mengunduh, mengakses, atau menggunakan aplikasi Finvanso, Anda menyetujui untuk terikat oleh Syarat dan Ketentuan ini. Jika Anda tidak setuju dengan ketentuan ini, mohon untuk tidak menggunakan aplikasi kami.

Kami berhak untuk mengubah ketentuan ini kapan saja. Perubahan akan berlaku setelah dipublikasikan di aplikasi.''',
      },
      {
        'number': '2',
        'title': 'Deskripsi Layanan',
        'content': '''Finvanso adalah aplikasi manajemen keuangan pribadi yang menyediakan:

• Pencatatan transaksi keuangan
• Pengelolaan budget bulanan
• Perencanaan target tabungan
• Analisis dan laporan keuangan
• Pengingat dan notifikasi keuangan

Layanan ini bersifat informatif dan bukan merupakan nasihat keuangan profesional.''',
      },
      {
        'number': '3',
        'title': 'Akun Pengguna',
        'content': '''Untuk menggunakan layanan kami, Anda harus:

• Berusia minimal 17 tahun atau memiliki izin orang tua
• Memberikan informasi yang akurat dan lengkap
• Menjaga kerahasiaan kredensial akun Anda
• Bertanggung jawab atas semua aktivitas di akun Anda
• Segera memberitahu kami jika ada penggunaan tidak sah

Kami berhak menangguhkan atau menghapus akun yang melanggar ketentuan ini.''',
      },
      {
        'number': '4',
        'title': 'Penggunaan yang Dilarang',
        'content': '''Anda dilarang untuk:

• Menggunakan layanan untuk tujuan ilegal
• Mengganggu atau merusak sistem keamanan kami
• Mengakses data pengguna lain tanpa izin
• Menyebarkan malware atau konten berbahaya
• Melakukan aktivitas yang dapat merusak reputasi Finvanso
• Menjual atau mengalihkan akun Anda kepada pihak lain
• Menggunakan bot atau sistem otomatis tanpa izin''',
      },
      {
        'number': '5',
        'title': 'Konten Pengguna',
        'content': '''Data yang Anda masukkan ke dalam aplikasi adalah milik Anda. Dengan menggunakan layanan kami, Anda memberikan kami lisensi untuk:

• Menyimpan dan memproses data Anda
• Membuat backup untuk keamanan
• Menggunakan data anonim untuk analisis

Anda bertanggung jawab atas keakuratan data yang Anda masukkan.''',
      },
      {
        'number': '6',
        'title': 'Hak Kekayaan Intelektual',
        'content': '''Semua konten dalam aplikasi Finvanso, termasuk namun tidak terbatas pada:

• Logo, desain, dan tampilan visual
• Kode program dan algoritma
• Teks, grafik, dan ikon
• Fitur dan fungsionalitas

Adalah milik Finvanso dan dilindungi oleh hukum hak cipta. Anda tidak boleh menyalin, memodifikasi, atau mendistribusikan konten kami tanpa izin tertulis.''',
      },
      {
        'number': '7',
        'title': 'Batasan Tanggung Jawab',
        'content': '''Finvanso disediakan "sebagaimana adanya". Kami tidak menjamin bahwa:

• Layanan akan selalu tersedia tanpa gangguan
• Data akan selalu akurat atau lengkap
• Layanan akan memenuhi semua kebutuhan Anda

Kami tidak bertanggung jawab atas kerugian yang timbul dari:

• Keputusan keuangan berdasarkan informasi dari aplikasi
• Kehilangan data karena faktor di luar kendali kami
• Akses tidak sah ke akun Anda''',
      },
      {
        'number': '8',
        'title': 'Pembayaran dan Langganan',
        'content': '''Jika Anda berlangganan layanan premium:

• Pembayaran diproses melalui platform toko aplikasi
• Langganan diperpanjang otomatis kecuali dibatalkan
• Pembatalan harus dilakukan minimal 24 jam sebelum periode berakhir
• Tidak ada pengembalian dana untuk periode yang sudah berjalan
• Harga dapat berubah dengan pemberitahuan sebelumnya''',
      },
      {
        'number': '9',
        'title': 'Penghentian',
        'content': '''Kami dapat menghentikan atau menangguhkan akses Anda tanpa pemberitahuan jika:

• Anda melanggar Syarat dan Ketentuan ini
• Kami mendeteksi aktivitas mencurigakan
• Diperlukan untuk kepatuhan hukum
• Atas kebijakan kami sendiri

Anda dapat menghentikan penggunaan kapan saja dengan menghapus akun Anda.''',
      },
      {
        'number': '10',
        'title': 'Hukum yang Berlaku',
        'content': '''Syarat dan Ketentuan ini diatur oleh hukum Republik Indonesia. Setiap perselisihan akan diselesaikan melalui:

• Negosiasi itikad baik
• Mediasi
• Arbitrase atau pengadilan yang berwenang di Indonesia

Dengan menggunakan layanan kami, Anda tunduk pada yurisdiksi ini.''',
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
          'Syarat & Ketentuan',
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
                    child: const Icon(Icons.gavel_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Syarat & Ketentuan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Berlaku sejak: 1 Januari 2026',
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
                color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.info_outline_rounded, color: Color(0xFFF59E0B), size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Mohon baca dengan seksama sebelum menggunakan aplikasi Finvanso.',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Table of Contents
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Isi',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...sections.map((section) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              section['number'] as String,
                              style: const TextStyle(
                                color: Color(0xFF6366F1),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          section['title'] as String,
                          style: TextStyle(
                            color: subtextColor,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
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
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              section['number'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            section['title'] as String,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      section['content'] as String,
                      style: TextStyle(
                        color: subtextColor,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            )),
            // Footer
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
                  Icon(Icons.handshake_outlined, color: const Color(0xFF10B981), size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Terima Kasih',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Terima kasih telah menggunakan Finvanso. Dengan melanjutkan penggunaan aplikasi, Anda menyetujui Syarat dan Ketentuan ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.email_outlined, color: Color(0xFF6366F1), size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'legal@finvanso.com',
                        style: TextStyle(
                          color: Color(0xFF6366F1),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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
