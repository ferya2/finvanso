import 'package:flutter/material.dart';

class StatistikPage extends StatefulWidget {
  const StatistikPage({super.key});

  @override
  State<StatistikPage> createState() => _StatistikPageState();
}

class _StatistikPageState extends State<StatistikPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  String _selectedPeriod = 'Bulan Ini';
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimations = List.generate(5, (index) {
      final start = index * 0.12;
      final end = start + 0.4;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOut),
        ),
      );
    });

    _slideAnimations = List.generate(5, (index) {
      final start = index * 0.12;
      final end = start + 0.4;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
        ),
      );
    });

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, _) {
        return FadeTransition(
          opacity: _fadeAnimations[index],
          child: SlideTransition(
            position: _slideAnimations[index],
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildAnimatedSection(0, _buildHeader(textColor, subtextColor, cardColor, isDark)),
                const SizedBox(height: 24),
                _buildAnimatedSection(1, _buildSummaryCards(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 24),
                _buildAnimatedSection(2, _buildChartSection(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 24),
                _buildAnimatedSection(3, _buildCategoryBreakdown(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 24),
                _buildAnimatedSection(4, _buildTrendSection(isDark, textColor, subtextColor, cardColor)),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color textColor, Color? subtextColor, Color cardColor, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistik',
              style: TextStyle(
                color: textColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Analisis keuangan Anda',
              style: TextStyle(
                color: subtextColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => _showPeriodPicker(cardColor, textColor, subtextColor, isDark),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isDark ? null : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  _selectedPeriod,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.keyboard_arrow_down_rounded, color: subtextColor, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Pemasukan',
            amount: 'Rp 5.200.000',
            change: '+12%',
            isPositive: true,
            icon: Icons.trending_up_rounded,
            isDark: isDark,
            textColor: textColor,
            subtextColor: subtextColor,
            cardColor: cardColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            title: 'Pengeluaran',
            amount: 'Rp 2.150.000',
            change: '-8%',
            isPositive: false,
            icon: Icons.trending_down_rounded,
            isDark: isDark,
            textColor: textColor,
            subtextColor: subtextColor,
            cardColor: cardColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String amount,
    required String change,
    required bool isPositive,
    required IconData icon,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final changeColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: subtextColor,
                  fontSize: 13,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: changeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: changeColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            amount,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: changeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$change dari bulan lalu',
              style: TextStyle(
                color: changeColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Grafik Pengeluaran',
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildTabSelector(isDark, textColor, subtextColor),
            ],
          ),
          const SizedBox(height: 24),
          // Custom bar chart
          SizedBox(
            height: 180,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildChartBar('Sen', 0.6, isDark, textColor, subtextColor),
                _buildChartBar('Sel', 0.8, isDark, textColor, subtextColor),
                _buildChartBar('Rab', 0.45, isDark, textColor, subtextColor),
                _buildChartBar('Kam', 0.9, isDark, textColor, subtextColor),
                _buildChartBar('Jum', 0.7, isDark, textColor, subtextColor),
                _buildChartBar('Sab', 1.0, isDark, textColor, subtextColor),
                _buildChartBar('Min', 0.5, isDark, textColor, subtextColor),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Pemasukan', const Color(0xFF10B981)),
              const SizedBox(width: 24),
              _buildLegendItem('Pengeluaran', const Color(0xFF6366F1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(bool isDark, Color textColor, Color? subtextColor) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _buildTabItem('Harian', 0, isDark, textColor),
          _buildTabItem('Mingguan', 1, isDark, textColor),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, int index, bool isDark, Color textColor) {
    final isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildChartBar(String label, double value, bool isDark, Color textColor, Color? subtextColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 32,
          height: 140 * value,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: subtextColor,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori Pengeluaran',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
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
              // Pie chart placeholder
              SizedBox(
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(140, 140),
                      painter: _PieChartPainter(),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rp 2.15M',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Total',
                          style: TextStyle(
                            color: subtextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildCategoryItem(
                icon: Icons.restaurant_rounded,
                title: 'Makanan & Minuman',
                amount: 'Rp 850.000',
                percentage: 40,
                color: const Color(0xFFFF9500),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 12),
              _buildCategoryItem(
                icon: Icons.directions_car_rounded,
                title: 'Transportasi',
                amount: 'Rp 400.000',
                percentage: 19,
                color: const Color(0xFF34C759),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 12),
              _buildCategoryItem(
                icon: Icons.shopping_bag_rounded,
                title: 'Belanja',
                amount: 'Rp 600.000',
                percentage: 28,
                color: const Color(0xFF6366F1),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 12),
              _buildCategoryItem(
                icon: Icons.more_horiz_rounded,
                title: 'Lainnya',
                amount: 'Rp 300.000',
                percentage: 13,
                color: const Color(0xFF8E8E93),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem({
    required IconData icon,
    required String title,
    required String amount,
    required int percentage,
    required Color color,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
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
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$percentage%',
              style: TextStyle(
                color: subtextColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrendSection(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tren Keuangan',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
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
              _buildTrendItem(
                icon: Icons.savings_rounded,
                title: 'Tingkat Tabungan',
                value: '58%',
                subtitle: 'Dari target 60%',
                color: const Color(0xFF10B981),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 16),
              Divider(color: isDark ? Colors.grey[800] : Colors.grey[300], height: 1),
              const SizedBox(height: 16),
              _buildTrendItem(
                icon: Icons.account_balance_rounded,
                title: 'Rasio Utang',
                value: '15%',
                subtitle: 'Sehat (di bawah 30%)',
                color: const Color(0xFF6366F1),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 16),
              Divider(color: isDark ? Colors.grey[800] : Colors.grey[300], height: 1),
              const SizedBox(height: 16),
              _buildTrendItem(
                icon: Icons.trending_up_rounded,
                title: 'Pertumbuhan Aset',
                value: '+8.5%',
                subtitle: 'Bulan ini',
                color: const Color(0xFFFF9500),
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendItem({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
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
                  color: subtextColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showPeriodPicker(Color cardColor, Color textColor, Color? subtextColor, bool isDark) {
    final periods = ['Minggu Ini', 'Bulan Ini', '3 Bulan', '6 Bulan', '1 Tahun'];

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pilih Periode',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...periods.map((period) => ListTile(
              onTap: () {
                setState(() => _selectedPeriod = period);
                Navigator.pop(context);
              },
              title: Text(
                period,
                style: TextStyle(
                  color: _selectedPeriod == period ? const Color(0xFF6366F1) : textColor,
                  fontWeight: _selectedPeriod == period ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              trailing: _selectedPeriod == period
                  ? const Icon(Icons.check_rounded, color: Color(0xFF6366F1))
                  : null,
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 24.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw segments
    final segments = [
      (0.40, const Color(0xFFFF9500)), // Makanan 40%
      (0.19, const Color(0xFF34C759)), // Transport 19%
      (0.28, const Color(0xFF6366F1)), // Belanja 28%
      (0.13, const Color(0xFF8E8E93)), // Lainnya 13%
    ];

    double startAngle = -90 * (3.14159 / 180);
    for (final segment in segments) {
      final sweepAngle = segment.$1 * 2 * 3.14159;
      paint.color = segment.$2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle - 0.05,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
