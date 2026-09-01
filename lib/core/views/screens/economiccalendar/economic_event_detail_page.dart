import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/economic_event.dart';

class EconomicEventDetailPage extends StatelessWidget {
  final EconomicEvent event;

  const EconomicEventDetailPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    Color impactColor;
    IconData impactIcon;
    switch (event.impact.toLowerCase()) {
      case 'high':
        impactColor = const Color(0xFFEF4444);
        impactIcon = Icons.trending_up_rounded;
        break;
      case 'medium':
        impactColor = const Color(0xFFF59E0B);
        impactIcon = Icons.trending_flat_rounded;
        break;
      default:
        impactColor = const Color(0xFF10B981);
        impactIcon = Icons.trending_down_rounded;
    }

    final dateFormat = DateFormat('EEEE, dd MMMM yyyy');
    final timeFormat = DateFormat('HH:mm');
    final bool hasActual = event.actual != null && event.actual!.isNotEmpty;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: cardColor,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: backgroundColor.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back_ios_rounded, color: textColor, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      impactColor.withValues(alpha: 0.8),
                      impactColor.withValues(alpha: 0.4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              event.countryFlag,
                              style: const TextStyle(fontSize: 48),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      event.country,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    event.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status & Impact
                  Row(
                    children: [
                      Expanded(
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
                              Icon(impactIcon, color: impactColor, size: 28),
                              const SizedBox(height: 8),
                              Text(
                                'Impact',
                                style: TextStyle(color: subtextColor, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.impactLevel,
                                style: TextStyle(
                                  color: impactColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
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
                              Icon(
                                hasActual ? Icons.check_circle_rounded : Icons.schedule_rounded,
                                color: hasActual ? const Color(0xFF10B981) : const Color(0xFF6366F1),
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Status',
                                style: TextStyle(color: subtextColor, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasActual ? 'Dirilis' : 'Menunggu',
                                style: TextStyle(
                                  color: hasActual ? const Color(0xFF10B981) : const Color(0xFF6366F1),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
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
                              Icon(Icons.category_rounded, color: const Color(0xFF6366F1), size: 28),
                              const SizedBox(height: 8),
                              Text(
                                'Kategori',
                                style: TextStyle(color: subtextColor, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.category,
                                style: const TextStyle(
                                  color: Color(0xFF6366F1),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Date & Time
                  Container(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jadwal Rilis',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.calendar_today_rounded, color: Color(0xFF6366F1), size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateFormat.format(event.date),
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pukul ${timeFormat.format(event.date)} WIB',
                                    style: TextStyle(color: subtextColor, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getDateStatusColor(event.date).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getDateStatus(event.date),
                                style: TextStyle(
                                  color: _getDateStatusColor(event.date),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Data Section
                  Container(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Data Ekonomi',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDataCard(
                                context,
                                label: 'Aktual',
                                value: event.actual ?? '-',
                                icon: Icons.check_circle_outline_rounded,
                                color: hasActual ? const Color(0xFF10B981) : subtextColor!,
                                isDark: isDark,
                                isHighlighted: hasActual,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDataCard(
                                context,
                                label: 'Prediksi',
                                value: event.forecast ?? '-',
                                icon: Icons.auto_graph_rounded,
                                color: const Color(0xFF6366F1),
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDataCard(
                                context,
                                label: 'Sebelumnya',
                                value: event.previous ?? '-',
                                icon: Icons.history_rounded,
                                color: subtextColor!,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildComparisonCard(context, isDark, textColor, subtextColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Analysis Section
                  Container(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF6366F1), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Tentang Indikator Ini',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _getEventDescription(event),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Market Impact Section
                  Container(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: impactColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.show_chart_rounded, color: impactColor, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Dampak Pasar',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildMarketImpactItem(
                          context,
                          'Forex',
                          _getForexImpact(event),
                          Icons.currency_exchange_rounded,
                          isDark,
                          textColor,
                          subtextColor,
                        ),
                        const SizedBox(height: 12),
                        _buildMarketImpactItem(
                          context,
                          'Saham',
                          _getStockImpact(event),
                          Icons.candlestick_chart_rounded,
                          isDark,
                          textColor,
                          subtextColor,
                        ),
                        const SizedBox(height: 12),
                        _buildMarketImpactItem(
                          context,
                          'Obligasi',
                          _getBondImpact(event),
                          Icons.account_balance_rounded,
                          isDark,
                          textColor,
                          subtextColor,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Trading Tips
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6366F1),
                          const Color(0xFF8B5CF6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.tips_and_updates_rounded, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Tips Trading',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _getTradingTips(event),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted
            ? color.withValues(alpha: 0.1)
            : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7)),
        borderRadius: BorderRadius.circular(14),
        border: isHighlighted ? Border.all(color: color.withValues(alpha: 0.3), width: 1) : null,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context, bool isDark, Color textColor, Color? subtextColor) {
    String comparison = '-';
    Color comparisonColor = subtextColor!;
    IconData comparisonIcon = Icons.remove;

    if (event.actual != null && event.forecast != null) {
      try {
        final actual = double.tryParse(event.actual!.replaceAll(RegExp(r'[^0-9.-]'), ''));
        final forecast = double.tryParse(event.forecast!.replaceAll(RegExp(r'[^0-9.-]'), ''));

        if (actual != null && forecast != null) {
          if (actual > forecast) {
            comparison = 'Di Atas';
            comparisonColor = const Color(0xFF10B981);
            comparisonIcon = Icons.arrow_upward_rounded;
          } else if (actual < forecast) {
            comparison = 'Di Bawah';
            comparisonColor = const Color(0xFFEF4444);
            comparisonIcon = Icons.arrow_downward_rounded;
          } else {
            comparison = 'Sesuai';
            comparisonColor = const Color(0xFF6366F1);
            comparisonIcon = Icons.check_rounded;
          }
        }
      } catch (_) {}
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(comparisonIcon, color: comparisonColor, size: 24),
          const SizedBox(height: 10),
          Text(
            'vs Prediksi',
            style: TextStyle(
              color: subtextColor.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            comparison,
            style: TextStyle(
              color: comparisonColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketImpactItem(
    BuildContext context,
    String market,
    String impact,
    IconData icon,
    bool isDark,
    Color textColor,
    Color? subtextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: subtextColor, size: 22),
          const SizedBox(width: 12),
          Text(
            market,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Expanded(
            flex: 2,
            child: Text(
              impact,
              style: TextStyle(
                color: subtextColor,
                fontSize: 13,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _getDateStatus(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);

    if (eventDate.isBefore(today)) {
      return 'Sudah Lewat';
    } else if (eventDate == today) {
      return 'Hari Ini';
    } else if (eventDate == today.add(const Duration(days: 1))) {
      return 'Besok';
    } else {
      final diff = eventDate.difference(today).inDays;
      return '$diff hari lagi';
    }
  }

  Color _getDateStatusColor(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(date.year, date.month, date.day);

    if (eventDate.isBefore(today)) {
      return Colors.grey;
    } else if (eventDate == today) {
      return const Color(0xFF10B981);
    } else {
      return const Color(0xFF6366F1);
    }
  }

  String _getEventDescription(EconomicEvent event) {
    switch (event.category) {
      case 'Employment':
        return 'Non-Farm Payrolls (NFP) dan data ketenagakerjaan lainnya mengukur perubahan jumlah pekerja di sektor non-pertanian. Ini adalah salah satu indikator ekonomi paling penting karena menunjukkan kesehatan pasar tenaga kerja dan pertumbuhan ekonomi secara keseluruhan.\n\nData yang lebih tinggi dari perkiraan umumnya positif untuk mata uang negara tersebut karena menunjukkan ekonomi yang kuat dan dapat mendorong bank sentral untuk menaikkan suku bunga.';
      case 'Interest Rate':
        return 'Keputusan suku bunga oleh bank sentral adalah salah satu penggerak pasar terbesar. Suku bunga yang lebih tinggi cenderung menarik investor asing yang mencari imbal hasil lebih baik, yang meningkatkan permintaan untuk mata uang tersebut.\n\nPernyataan kebijakan moneter yang menyertai keputusan suku bunga juga sangat penting karena memberikan panduan tentang arah kebijakan di masa depan.';
      case 'GDP':
        return 'Produk Domestik Bruto (PDB) mengukur total nilai barang dan jasa yang diproduksi dalam suatu negara. Ini adalah ukuran paling komprehensif dari aktivitas ekonomi dan kesehatan ekonomi secara keseluruhan.\n\nPertumbuhan PDB yang kuat menunjukkan ekonomi yang berkembang, yang biasanya positif untuk mata uang dan pasar saham negara tersebut.';
      case 'Inflation':
        return 'Indeks Harga Konsumen (CPI) mengukur perubahan harga barang dan jasa yang dibeli konsumen. Ini adalah ukuran inflasi utama yang digunakan bank sentral untuk membuat keputusan kebijakan moneter.\n\nInflasi yang lebih tinggi dari target dapat menyebabkan bank sentral menaikkan suku bunga, yang biasanya memperkuat mata uang.';
      case 'Retail':
        return 'Data penjualan ritel mengukur total penerimaan toko ritel. Ini adalah indikator penting dari pengeluaran konsumen, yang merupakan komponen terbesar dari aktivitas ekonomi.\n\nPenjualan ritel yang kuat menunjukkan kepercayaan konsumen yang tinggi dan ekonomi yang sehat.';
      case 'Manufacturing':
        return 'Purchasing Managers\' Index (PMI) Manufaktur adalah survei berbasis sentimen yang mengukur aktivitas di sektor manufaktur. Nilai di atas 50 menunjukkan ekspansi, sementara di bawah 50 menunjukkan kontraksi.\n\nPMI adalah indikator leading yang memberikan gambaran awal tentang kesehatan ekonomi sebelum data keras lainnya tersedia.';
      case 'Trade':
        return 'Neraca perdagangan mengukur selisih antara ekspor dan impor suatu negara. Surplus perdagangan (ekspor > impor) umumnya positif untuk mata uang karena menunjukkan permintaan yang kuat untuk barang negara tersebut.\n\nDefisit perdagangan yang besar dan persisten dapat memberikan tekanan pada mata uang.';
      default:
        return 'Indikator ekonomi ini memberikan wawasan tentang kondisi ekonomi dan dapat mempengaruhi keputusan kebijakan moneter bank sentral.\n\nData yang lebih baik dari perkiraan umumnya positif untuk mata uang negara tersebut, sementara data yang lebih buruk dapat memberikan tekanan.';
    }
  }

  String _getForexImpact(EconomicEvent event) {
    switch (event.category) {
      case 'Interest Rate':
        return 'Sangat tinggi - penggerak utama nilai tukar';
      case 'Employment':
        return 'Tinggi - mempengaruhi ekspektasi kebijakan';
      case 'GDP':
        return 'Tinggi - indikator kesehatan ekonomi';
      case 'Inflation':
        return 'Tinggi - menentukan arah suku bunga';
      default:
        return 'Sedang - dapat mempengaruhi sentimen';
    }
  }

  String _getStockImpact(EconomicEvent event) {
    switch (event.category) {
      case 'Interest Rate':
        return 'Tinggi - mempengaruhi valuasi perusahaan';
      case 'Employment':
        return 'Sedang - indikator konsumsi';
      case 'GDP':
        return 'Tinggi - pertumbuhan pendapatan perusahaan';
      case 'Retail':
        return 'Tinggi - terutama sektor konsumen';
      default:
        return 'Sedang - tergantung sektor terkait';
    }
  }

  String _getBondImpact(EconomicEvent event) {
    switch (event.category) {
      case 'Interest Rate':
        return 'Sangat tinggi - langsung mempengaruhi yield';
      case 'Inflation':
        return 'Tinggi - mempengaruhi real return';
      case 'GDP':
        return 'Sedang - risiko kredit dan yield';
      default:
        return 'Rendah hingga sedang';
    }
  }

  String _getTradingTips(EconomicEvent event) {
    if (event.impact.toLowerCase() == 'high') {
      return '⚠️ Event dengan impact tinggi - Pertimbangkan untuk:\n\n'
          '• Mengurangi posisi atau menggunakan stop loss lebih ketat sebelum rilis\n'
          '• Menunggu 5-15 menit setelah rilis untuk volatilitas awal mereda\n'
          '• Perhatikan reaksi harga terhadap data vs ekspektasi\n'
          '• Waspadai false breakout segera setelah rilis';
    } else if (event.impact.toLowerCase() == 'medium') {
      return '📊 Event dengan impact sedang:\n\n'
          '• Dapat trading dengan ukuran posisi normal\n'
          '• Perhatikan konfluensi dengan faktor teknikal\n'
          '• Data bisa memvalidasi atau membatalkan bias yang ada\n'
          '• Cocok untuk trading news dengan risk management yang tepat';
    } else {
      return '📈 Event dengan impact rendah:\n\n'
          '• Biasanya tidak menyebabkan volatilitas signifikan\n'
          '• Fokus pada faktor teknikal untuk entry\n'
          '• Dapat diabaikan kecuali ada surprise besar\n'
          '• Bagus untuk melanjutkan trading pada trend yang ada';
    }
  }
}
