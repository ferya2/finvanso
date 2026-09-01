import 'package:flutter/material.dart';

class MonthlyBudgetPage extends StatefulWidget {
  const MonthlyBudgetPage({super.key});

  @override
  State<MonthlyBudgetPage> createState() => _MonthlyBudgetPageState();
}

class _MonthlyBudgetPageState extends State<MonthlyBudgetPage> {
  // Daftar kategori yang tersedia untuk dipilih
  final List<Map<String, dynamic>> _availableCategories = [
    {'icon': Icons.restaurant_rounded, 'name': 'Makanan & Minuman', 'color': const Color(0xFFFF9500)},
    {'icon': Icons.directions_car_rounded, 'name': 'Transportasi', 'color': const Color(0xFF34C759)},
    {'icon': Icons.shopping_bag_rounded, 'name': 'Belanja', 'color': const Color(0xFFEF4444)},
    {'icon': Icons.home_rounded, 'name': 'Rumah & Utilitas', 'color': const Color(0xFF3B82F6)},
    {'icon': Icons.school_rounded, 'name': 'Pendidikan', 'color': const Color(0xFF8B5CF6)},
    {'icon': Icons.medical_services_rounded, 'name': 'Kesehatan', 'color': const Color(0xFF10B981)},
    {'icon': Icons.movie_rounded, 'name': 'Hiburan', 'color': const Color(0xFFF59E0B)},
    {'icon': Icons.savings_rounded, 'name': 'Tabungan', 'color': const Color(0xFF06B6D4)},
    {'icon': Icons.card_giftcard_rounded, 'name': 'Hadiah & Donasi', 'color': const Color(0xFFEC4899)},
    {'icon': Icons.pets_rounded, 'name': 'Hewan Peliharaan', 'color': const Color(0xFF84CC16)},
    {'icon': Icons.flight_rounded, 'name': 'Liburan', 'color': const Color(0xFF14B8A6)},
    {'icon': Icons.sports_esports_rounded, 'name': 'Games & Hobi', 'color': const Color(0xFF7C3AED)},
    {'icon': Icons.phone_android_rounded, 'name': 'Pulsa & Internet', 'color': const Color(0xFF0EA5E9)},
    {'icon': Icons.child_care_rounded, 'name': 'Anak & Keluarga', 'color': const Color(0xFFF97316)},
    {'icon': Icons.more_horiz_rounded, 'name': 'Lainnya', 'color': const Color(0xFF6B7280)},
  ];

  final List<Map<String, dynamic>> _budgetCategories = [
    {
      'icon': Icons.restaurant_rounded,
      'title': 'Makanan & Minuman',
      'spent': 850000.0,
      'budget': 1500000.0,
      'color': const Color(0xFFFF9500),
      'transactions': [
        {'name': 'Starbucks Coffee', 'date': '1 Jan 2026, 09:30', 'amount': 75000, 'icon': Icons.coffee_rounded},
        {'name': 'GoFood - Ayam Geprek', 'date': '31 Des 2025, 12:15', 'amount': 45000, 'icon': Icons.restaurant_rounded},
        {'name': 'KFC Indonesia', 'date': '30 Des 2025, 19:45', 'amount': 125000, 'icon': Icons.fastfood_rounded},
        {'name': 'Indomaret Snack', 'date': '29 Des 2025, 16:20', 'amount': 35000, 'icon': Icons.local_grocery_store_rounded},
        {'name': 'GrabFood - Sate Padang', 'date': '28 Des 2025, 13:00', 'amount': 55000, 'icon': Icons.restaurant_rounded},
        {'name': 'McDonalds', 'date': '27 Des 2025, 20:30', 'amount': 89000, 'icon': Icons.fastfood_rounded},
        {'name': 'Kopi Kenangan', 'date': '26 Des 2025, 10:15', 'amount': 32000, 'icon': Icons.coffee_rounded},
        {'name': 'Warteg Bu Siti', 'date': '25 Des 2025, 12:30', 'amount': 25000, 'icon': Icons.restaurant_rounded},
      ],
    },
    {
      'icon': Icons.directions_car_rounded,
      'title': 'Transportasi',
      'spent': 400000.0,
      'budget': 500000.0,
      'color': const Color(0xFF34C759),
      'transactions': [
        {'name': 'Pertamina Shell', 'date': '1 Jan 2026, 07:00', 'amount': 150000, 'icon': Icons.local_gas_station_rounded},
        {'name': 'Gojek - Ride', 'date': '30 Des 2025, 08:30', 'amount': 25000, 'icon': Icons.motorcycle_rounded},
        {'name': 'Grab - Car', 'date': '28 Des 2025, 18:45', 'amount': 75000, 'icon': Icons.directions_car_rounded},
        {'name': 'Tol Jagorawi', 'date': '27 Des 2025, 06:15', 'amount': 35000, 'icon': Icons.toll_rounded},
        {'name': 'Parkir Mall', 'date': '26 Des 2025, 14:00', 'amount': 15000, 'icon': Icons.local_parking_rounded},
        {'name': 'Gojek - Ride', 'date': '25 Des 2025, 09:00', 'amount': 28000, 'icon': Icons.motorcycle_rounded},
      ],
    },
    {
      'icon': Icons.shopping_bag_rounded,
      'title': 'Belanja',
      'spent': 1200000.0,
      'budget': 1000000.0,
      'color': const Color(0xFFEF4444),
      'transactions': [
        {'name': 'Tokopedia - Elektronik', 'date': '1 Jan 2026, 14:20', 'amount': 450000, 'icon': Icons.shopping_cart_rounded},
        {'name': 'Shopee - Fashion', 'date': '30 Des 2025, 11:30', 'amount': 285000, 'icon': Icons.shopping_bag_rounded},
        {'name': 'Uniqlo', 'date': '28 Des 2025, 15:45', 'amount': 399000, 'icon': Icons.checkroom_rounded},
        {'name': 'Lazada - Aksesoris', 'date': '26 Des 2025, 20:00', 'amount': 125000, 'icon': Icons.shopping_cart_rounded},
        {'name': 'Miniso', 'date': '24 Des 2025, 16:30', 'amount': 89000, 'icon': Icons.store_rounded},
      ],
    },
    {
      'icon': Icons.home_rounded,
      'title': 'Rumah & Utilitas',
      'spent': 1500000.0,
      'budget': 2000000.0,
      'color': const Color(0xFF3B82F6),
      'transactions': [
        {'name': 'Cicilan Rumah', 'date': '1 Jan 2026, 00:01', 'amount': 800000, 'icon': Icons.home_rounded},
        {'name': 'PLN', 'date': '28 Des 2025, 10:00', 'amount': 325000, 'icon': Icons.electric_bolt_rounded},
        {'name': 'PDAM', 'date': '27 Des 2025, 09:30', 'amount': 125000, 'icon': Icons.water_drop_rounded},
        {'name': 'Internet Indihome', 'date': '26 Des 2025, 12:00', 'amount': 250000, 'icon': Icons.wifi_rounded},
      ],
    },
    {
      'icon': Icons.school_rounded,
      'title': 'Pendidikan',
      'spent': 500000.0,
      'budget': 800000.0,
      'color': const Color(0xFF8B5CF6),
      'transactions': [
        {'name': 'Kursus Online Udemy', 'date': '30 Des 2025, 14:20', 'amount': 250000, 'icon': Icons.laptop_rounded},
        {'name': 'Buku Programming', 'date': '28 Des 2025, 16:45', 'amount': 150000, 'icon': Icons.book_rounded},
        {'name': 'Subscription Coursera', 'date': '25 Des 2025, 08:00', 'amount': 100000, 'icon': Icons.school_rounded},
      ],
    },
    {
      'icon': Icons.medical_services_rounded,
      'title': 'Kesehatan',
      'spent': 300000.0,
      'budget': 500000.0,
      'color': const Color(0xFF10B981),
      'transactions': [
        {'name': 'Apotek K24 - Vitamin', 'date': '31 Des 2025, 17:30', 'amount': 125000, 'icon': Icons.medication_rounded},
        {'name': 'Gym Membership', 'date': '29 Des 2025, 07:00', 'amount': 150000, 'icon': Icons.fitness_center_rounded},
        {'name': 'Checkup Dokter', 'date': '26 Des 2025, 10:30', 'amount': 25000, 'icon': Icons.local_hospital_rounded},
      ],
    },
    {
      'icon': Icons.movie_rounded,
      'title': 'Hiburan',
      'spent': 250000.0,
      'budget': 400000.0,
      'color': const Color(0xFFF59E0B),
      'transactions': [
        {'name': 'Netflix Subscription', 'date': '1 Jan 2026, 00:00', 'amount': 54000, 'icon': Icons.live_tv_rounded},
        {'name': 'Cinema XXI', 'date': '30 Des 2025, 19:00', 'amount': 75000, 'icon': Icons.movie_rounded},
        {'name': 'Spotify Premium', 'date': '28 Des 2025, 12:00', 'amount': 55000, 'icon': Icons.music_note_rounded},
        {'name': 'PlayStation Store', 'date': '26 Des 2025, 20:30', 'amount': 66000, 'icon': Icons.games_rounded},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final totalBudget = _budgetCategories.fold<double>(0, (sum, item) => sum + (item['budget'] as double));
    final totalSpent = _budgetCategories.fold<double>(0, (sum, item) => sum + (item['spent'] as double));
    final remaining = totalBudget - totalSpent;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Budget Bulanan',
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline_rounded, color: const Color(0xFF6366F1)),
            onPressed: () => _showAddBudgetDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Card
          Container(
            margin: const EdgeInsets.all(20),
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
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryBox(
                      'Total Budget',
                      'Rp ${_formatNumber(totalBudget.toInt())}',
                      Icons.account_balance_wallet_rounded,
                    ),
                    _buildSummaryBox(
                      'Terpakai',
                      'Rp ${_formatNumber(totalSpent.toInt())}',
                      Icons.trending_down_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: remaining >= 0
                                ? const Color(0xFF10B981).withValues(alpha: 0.3)
                                : const Color(0xFFEF4444).withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              remaining >= 0 ? Icons.check_circle_rounded : Icons.warning_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sisa Budget',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${remaining < 0 ? "-" : ""}Rp ${_formatNumber(remaining.abs().toInt())}',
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${((totalSpent / totalBudget) * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Budget Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kategori Budget',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_budgetCategories.length} Kategori',
                  style: TextStyle(
                    color: subtextColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _budgetCategories.length,
              itemBuilder: (context, index) {
                final category = _budgetCategories[index];
                return _buildSwipeableBudgetCard(
                  index: index,
                  icon: category['icon'] as IconData,
                  title: category['title'] as String,
                  spent: category['spent'] as double,
                  budget: category['budget'] as double,
                  color: category['color'] as Color,
                  transactions: category['transactions'] as List<Map<String, dynamic>>,
                  isDark: isDark,
                  textColor: textColor,
                  subtextColor: subtextColor,
                  cardColor: cardColor,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeableBudgetCard({
    required int index,
    required IconData icon,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required List<Map<String, dynamic>> transactions,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Dismissible(
          key: Key('budget_${index}_$title'),
          background: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.edit_rounded, color: Colors.white, size: 24),
                const SizedBox(height: 4),
                const Text(
                  'Edit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          secondaryBackground: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.delete_rounded, color: Colors.white, size: 24),
                const SizedBox(height: 4),
                const Text(
                  'Hapus',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              // Edit - swipe right
              _showEditBudgetDialog(context, index);
              return false;
            } else if (direction == DismissDirection.endToStart) {
              // Delete - swipe left
              _showDeleteBudgetDialog(context, index);
              return false;
            }
            return false;
          },
          child: _buildBudgetCard(
            icon: icon,
            title: title,
            spent: spent,
            budget: budget,
            color: color,
            transactions: transactions,
            isDark: isDark,
            textColor: textColor,
            subtextColor: subtextColor,
            cardColor: cardColor,
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetCard({
    required IconData icon,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required List<Map<String, dynamic>> transactions,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final progress = (spent / budget).clamp(0.0, 1.0);
    final isOverBudget = spent > budget;
    final remaining = budget - spent;

    return GestureDetector(
      onTap: () => _showBudgetDetail(
        context,
        icon: icon,
        title: title,
        spent: spent,
        budget: budget,
        color: color,
        transactions: transactions,
        isDark: isDark,
        textColor: textColor,
        subtextColor: subtextColor,
        cardColor: cardColor,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: isOverBudget
              ? Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3), width: 1)
              : null,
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${_formatNumber(spent.toInt())} / Rp ${_formatNumber(budget.toInt())}',
                        style: TextStyle(
                          color: subtextColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isOverBudget)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Over',
                          style: TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '${remaining < 0 ? "-" : ""}Rp ${_formatNumber(remaining.abs().toInt())}',
                      style: TextStyle(
                        color: isOverBudget ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOverBudget ? const Color(0xFFEF4444) : color,
                ),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetDetail(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double spent,
    required double budget,
    required Color color,
    required List<Map<String, dynamic>> transactions,
    required bool isDark,
    required Color textColor,
    required Color? subtextColor,
    required Color cardColor,
  }) {
    final isOverBudget = spent > budget;
    final remaining = budget - spent;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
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
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: color, size: 28),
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
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bulan ini',
                              style: TextStyle(
                                color: subtextColor,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, color: subtextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Budget Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Terpakai', 'Rp ${_formatNumber(spent.toInt())}', color, textColor),
                        Container(width: 1, height: 40, color: subtextColor?.withValues(alpha: 0.2)),
                        _buildSummaryItem('Budget', 'Rp ${_formatNumber(budget.toInt())}', const Color(0xFF6366F1), textColor),
                        Container(width: 1, height: 40, color: subtextColor?.withValues(alpha: 0.2)),
                        _buildSummaryItem(
                          'Sisa',
                          '${remaining < 0 ? "-" : ""}Rp ${_formatNumber(remaining.abs().toInt())}',
                          isOverBudget ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                          textColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Transaction List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(tx['icon'] as IconData, color: color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx['name'] as String,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tx['date'] as String,
                                style: TextStyle(
                                  color: subtextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '-Rp ${_formatNumber(tx['amount'] as int)}',
                          style: const TextStyle(
                            color: Color(0xFFEF4444),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color, Color textColor) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  // ==================== ADD BUDGET DIALOG ====================
  void _showAddBudgetDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    Map<String, dynamic>? selectedCategory;
    final budgetController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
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
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tambah Budget Baru',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: subtextColor),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selected Category Preview
                      if (selectedCategory != null) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                (selectedCategory!['color'] as Color).withValues(alpha: 0.2),
                                (selectedCategory!['color'] as Color).withValues(alpha: 0.1),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (selectedCategory!['color'] as Color).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: selectedCategory!['color'] as Color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  selectedCategory!['icon'] as IconData,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedCategory!['name'] as String,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Kategori dipilih',
                                      style: TextStyle(
                                        color: subtextColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => setModalState(() => selectedCategory = null),
                                icon: Icon(Icons.close_rounded, color: subtextColor, size: 20),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      // Category Selection
                      Text(
                        'Pilih Kategori',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _availableCategories.length,
                        itemBuilder: (context, index) {
                          final category = _availableCategories[index];
                          final isSelected = selectedCategory != null &&
                              selectedCategory!['name'] == category['name'];
                          final isAlreadyUsed = _budgetCategories.any(
                              (b) => b['title'] == category['name']);

                          return GestureDetector(
                            onTap: isAlreadyUsed
                                ? null
                                : () => setModalState(() => selectedCategory = category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (category['color'] as Color).withValues(alpha: 0.2)
                                    : isAlreadyUsed
                                        ? (isDark ? Colors.grey[900] : Colors.grey[200])
                                        : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7)),
                                borderRadius: BorderRadius.circular(14),
                                border: isSelected
                                    ? Border.all(color: category['color'] as Color, width: 2)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isAlreadyUsed
                                          ? Colors.grey.withValues(alpha: 0.3)
                                          : (category['color'] as Color).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      category['icon'] as IconData,
                                      color: isAlreadyUsed
                                          ? Colors.grey
                                          : category['color'] as Color,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(
                                      (category['name'] as String).split(' ')[0],
                                      style: TextStyle(
                                        color: isAlreadyUsed ? Colors.grey : textColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isAlreadyUsed)
                                    Text(
                                      '(Sudah ada)',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 8,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      // Budget Amount Input
                      Text(
                        'Jumlah Budget',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: budgetController,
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
                                  color: const Color(0xFF6366F1),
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
                      // Quick Amount Buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [500000, 1000000, 1500000, 2000000, 3000000, 5000000]
                            .map((amount) => GestureDetector(
                                  onTap: () => budgetController.text = amount.toString(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      'Rp ${_formatNumber(amount)}',
                                      style: TextStyle(
                                        color: const Color(0xFF6366F1),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
              // Save Button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selectedCategory != null && budgetController.text.isNotEmpty
                          ? () {
                              final budget = double.tryParse(budgetController.text) ?? 0;
                              if (budget > 0) {
                                setState(() {
                                  _budgetCategories.add({
                                    'icon': selectedCategory!['icon'],
                                    'title': selectedCategory!['name'],
                                    'spent': 0.0,
                                    'budget': budget,
                                    'color': selectedCategory!['color'],
                                    'transactions': <Map<String, dynamic>>[],
                                  });
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: Colors.white),
                                        const SizedBox(width: 12),
                                        Flexible(
                                          child: Text(
                                            'Budget ${selectedCategory!['name']} berhasil ditambahkan',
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
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        disabledBackgroundColor: Colors.grey[400],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Simpan Budget',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== EDIT BUDGET DIALOG ====================
  void _showEditBudgetDialog(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final category = _budgetCategories[index];
    final budgetController = TextEditingController(text: category['budget'].toInt().toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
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
                      Text(
                        'Edit Budget',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, color: subtextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Category Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (category['color'] as Color).withValues(alpha: 0.2),
                          (category['color'] as Color).withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (category['color'] as Color).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: category['color'] as Color,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            category['icon'] as IconData,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category['title'] as String,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Terpakai: Rp ${_formatNumber((category['spent'] as double).toInt())}',
                                style: TextStyle(
                                  color: subtextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Budget Amount Input
                  Text(
                    'Jumlah Budget Baru',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: budgetController,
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
                              color: const Color(0xFF6366F1),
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
                  // Quick Amount Buttons
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [500000, 1000000, 1500000, 2000000, 3000000, 5000000]
                        .map((amount) => GestureDetector(
                              onTap: () => budgetController.text = amount.toString(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Text(
                                  'Rp ${_formatNumber(amount)}',
                                  style: TextStyle(
                                    color: const Color(0xFF6366F1),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Save Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: backgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final newBudget = double.tryParse(budgetController.text) ?? 0;
                      if (newBudget > 0) {
                        setState(() {
                          _budgetCategories[index]['budget'] = newBudget;
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    'Budget ${category['title']} berhasil diupdate',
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
                      backgroundColor: const Color(0xFF6366F1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Update Budget',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== DELETE BUDGET DIALOG ====================
  void _showDeleteBudgetDialog(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];

    final category = _budgetCategories[index];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Warning Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Hapus Budget?',
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Apakah Anda yakin ingin menghapus budget "${category['title']}"? Semua data transaksi terkait akan ikut terhapus.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtextColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: subtextColor!.withValues(alpha: 0.3)),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _budgetCategories.removeAt(index);
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    'Budget ${category['title']} berhasil dihapus',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
}
