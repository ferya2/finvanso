import 'package:flutter/material.dart';

class FinancialPlanningDetailPage extends StatefulWidget {
  final String title;
  final double target;
  final double current;
  final IconData icon;
  final List<Color> gradient;

  const FinancialPlanningDetailPage({
    super.key,
    required this.title,
    required this.target,
    required this.current,
    required this.icon,
    required this.gradient,
  });

  @override
  State<FinancialPlanningDetailPage> createState() => _FinancialPlanningDetailPageState();
}

class _FinancialPlanningDetailPageState extends State<FinancialPlanningDetailPage> {
  late double _current;
  late List<Map<String, dynamic>> _transactions;

  @override
  void initState() {
    super.initState();
    _current = widget.current;
    _transactions = _getPlanningTransactions(widget.title);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final progress = (_current / widget.target * 100);
    final remaining = widget.target - _current;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          // App Bar with Gradient
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: widget.gradient[0],
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 18),
                ),
                onPressed: () => _showOptionsMenu(context, textColor, subtextColor, cardColor),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(widget.icon, color: Colors.white, size: 36),
                      ),
                      const SizedBox(height: 12),
                      // Title
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Target: Rp ${_formatNumber(widget.target.toInt())}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Circular Progress
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 80,
                            height: 80,
                            child: CircularProgressIndicator(
                              value: _current / widget.target,
                              strokeWidth: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.3),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          Text(
                            '${progress.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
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
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          label: 'Terkumpul',
                          value: 'Rp ${_formatNumber(_current.toInt())}',
                          icon: Icons.account_balance_wallet_rounded,
                          color: const Color(0xFF10B981),
                          isDark: isDark,
                          cardColor: cardColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          label: 'Sisa Target',
                          value: 'Rp ${_formatNumber(remaining.toInt())}',
                          icon: Icons.flag_rounded,
                          color: const Color(0xFFF59E0B),
                          isDark: isDark,
                          cardColor: cardColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          label: 'Estimasi Selesai',
                          value: _getEstimatedCompletion(_current, widget.target, widget.title),
                          icon: Icons.calendar_month_rounded,
                          color: widget.gradient[0],
                          isDark: isDark,
                          cardColor: cardColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          label: 'Rata-rata/Bulan',
                          value: 'Rp ${_formatNumber(_getMonthlyAverage(widget.title))}',
                          icon: Icons.trending_up_rounded,
                          color: widget.gradient[1],
                          isDark: isDark,
                          cardColor: cardColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Tips Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.gradient[0].withValues(alpha: 0.15),
                          widget.gradient[1].withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.gradient[0].withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: widget.gradient[0].withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.lightbulb_outline_rounded, color: widget.gradient[0], size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tips',
                                style: TextStyle(
                                  color: widget.gradient[0],
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _getPlanningTips(widget.title),
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // History Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat Setoran',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_transactions.length} transaksi',
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Transaction List
                  ...List.generate(_transactions.length, (index) {
                    final tx = _transactions[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: tx['type'] == 'deposit'
                                  ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              tx['type'] == 'deposit'
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              color: tx['type'] == 'deposit'
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx['description'] as String,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tx['date'] as String,
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${tx['type'] == 'deposit' ? '+' : '-'}Rp ${_formatNumber(tx['amount'] as int)}',
                            style: TextStyle(
                              color: tx['type'] == 'deposit'
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDepositDialog(context, isDark, textColor, subtextColor, cardColor),
        backgroundColor: widget.gradient[0],
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah Setoran',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required Color? subtextColor,
  }) {
    return Container(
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: subtextColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDepositDialog(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color? subtextColor,
    Color cardColor,
  ) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: subtextColor?.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tambah Setoran',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.title,
                                style: TextStyle(
                                  color: widget.gradient[0],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: Icon(Icons.close, color: subtextColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Amount Input
                      Text(
                        'Jumlah Setoran',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Container(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'Rp',
                                style: TextStyle(
                                  color: widget.gradient[0],
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: subtextColor,
                              fontSize: 18,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Quick Amount
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [500000, 1000000, 2000000, 5000000]
                            .map((amount) => GestureDetector(
                                  onTap: () => amountController.text = amount.toString(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: widget.gradient[0].withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      'Rp ${_formatNumber(amount)}',
                                      style: TextStyle(
                                        color: widget.gradient[0],
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      // Note Input
                      Text(
                        'Catatan (Opsional)',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: noteController,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            hintText: 'Contoh: Setoran bulanan',
                            hintStyle: TextStyle(color: subtextColor),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final amount = double.tryParse(amountController.text) ?? 0;
                            if (amount > 0) {
                              setState(() {
                                _current += amount;
                                _transactions.insert(0, {
                                  'description': noteController.text.isNotEmpty
                                      ? noteController.text
                                      : 'Setoran Baru',
                                  'date': 'Hari ini',
                                  'amount': amount.toInt(),
                                  'type': 'deposit',
                                });
                              });
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: Colors.white),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          'Setoran Rp ${_formatNumber(amount.toInt())} berhasil ditambahkan',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.gradient[0],
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Simpan Setoran',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, Color textColor, Color? subtextColor, Color cardColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: subtextColor?.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.edit_rounded, color: Color(0xFF6366F1), size: 20),
              ),
              title: Text('Edit Target', style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
              subtitle: Text('Ubah target atau nama', style: TextStyle(color: subtextColor, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                // TODO: Implement edit
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
              ),
              title: Text('Hapus Perencanaan', style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
              subtitle: Text('Hapus perencanaan ini', style: TextStyle(color: subtextColor, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteConfirmation(context, textColor, subtextColor, cardColor);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Color textColor, Color? subtextColor, Color cardColor) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                'Hapus Perencanaan?',
                style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Apakah Anda yakin ingin menghapus "${widget.title}"? Data tidak dapat dikembalikan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: subtextColor, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: subtextColor!.withValues(alpha: 0.3)),
                        ),
                      ),
                      child: Text('Batal', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white),
                                const SizedBox(width: 12),
                                Flexible(child: Text('${widget.title} berhasil dihapus')),
                              ],
                            ),
                            backgroundColor: const Color(0xFFEF4444),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getPlanningTransactions(String title) {
    if (title.contains('Dana Darurat')) {
      return [
        {'description': 'Setoran Bulanan', 'date': '1 Jan 2026', 'amount': 2500000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Des 2025', 'amount': 2500000, 'type': 'deposit'},
        {'description': 'Bonus Akhir Tahun', 'date': '15 Des 2025', 'amount': 5000000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Nov 2025', 'amount': 2500000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Okt 2025', 'amount': 2500000, 'type': 'deposit'},
      ];
    } else if (title.contains('Liburan')) {
      return [
        {'description': 'Setoran Mingguan', 'date': '5 Jan 2026', 'amount': 500000, 'type': 'deposit'},
        {'description': 'Setoran Mingguan', 'date': '29 Des 2025', 'amount': 500000, 'type': 'deposit'},
        {'description': 'THR Lebaran', 'date': '20 Des 2025', 'amount': 3000000, 'type': 'deposit'},
        {'description': 'Setoran Mingguan', 'date': '22 Des 2025', 'amount': 500000, 'type': 'deposit'},
        {'description': 'Setoran Mingguan', 'date': '15 Des 2025', 'amount': 500000, 'type': 'deposit'},
      ];
    } else {
      return [
        {'description': 'Setoran Awal', 'date': '1 Jan 2026', 'amount': 1000000, 'type': 'deposit'},
        {'description': 'Cashback Promo', 'date': '28 Des 2025', 'amount': 500000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Des 2025', 'amount': 1500000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Nov 2025', 'amount': 1000000, 'type': 'deposit'},
        {'description': 'Setoran Bulanan', 'date': '1 Okt 2025', 'amount': 1000000, 'type': 'deposit'},
      ];
    }
  }

  String _getEstimatedCompletion(double current, double target, String title) {
    final remaining = target - current;
    final monthlyAvg = _getMonthlyAverage(title);
    if (monthlyAvg <= 0) return '-';
    final monthsLeft = (remaining / monthlyAvg).ceil();
    if (monthsLeft <= 0) return 'Selesai!';
    if (monthsLeft == 1) return '1 bulan lagi';
    if (monthsLeft < 12) return '$monthsLeft bulan lagi';
    final years = monthsLeft ~/ 12;
    final months = monthsLeft % 12;
    if (months == 0) return '$years tahun lagi';
    return '$years thn $months bln';
  }

  int _getMonthlyAverage(String title) {
    if (title.contains('Dana Darurat')) return 2500000;
    if (title.contains('Liburan')) return 1750000;
    return 1250000;
  }

  String _getPlanningTips(String title) {
    if (title.contains('Dana Darurat')) {
      return 'Targetkan dana darurat 6x pengeluaran bulanan untuk keamanan finansial optimal.';
    } else if (title.contains('Liburan')) {
      return 'Pesan tiket dan hotel lebih awal untuk mendapatkan harga terbaik.';
    }
    return 'Manfaatkan promo dan cashback untuk mempercepat pencapaian target.';
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
