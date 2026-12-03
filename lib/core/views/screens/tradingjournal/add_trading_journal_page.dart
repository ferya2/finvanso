import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:intl/intl.dart';
import '../../../models/app_notification.dart';
import '../../../models/trading_journal.dart';
import '../../../services/notification_service.dart';
import '../../../services/trading_journal_service.dart';
import '../../../utils/rupiah_input_formatter.dart';

class AddTradingJournalPage extends StatefulWidget {
  final TradingJournal? journal; // null for add, non-null for edit

  const AddTradingJournalPage({super.key, this.journal});

  @override
  State<AddTradingJournalPage> createState() => _AddTradingJournalPageState();
}

class _AddTradingJournalPageState extends State<AddTradingJournalPage> {
  final _formKey = GlobalKey<FormState>();
  final TradingJournalService _journalService = TradingJournalService();

  late String _selectedPair;
  late String _tradeType;
  late String _status;
  late TextEditingController _entryPriceController;
  late TextEditingController _stopLossController;
  late TextEditingController _takeProfitController;
  late TextEditingController _lotSizeController;
  late TextEditingController _exitPriceController;
  late TextEditingController _notesController;
  late TextEditingController _strategyController;
  late DateTime _entryDate;
  DateTime? _exitDate;

  // Extended fields
  String? _session;
  String? _timeframe;
  String? _trendH1;
  String? _setup;
  String? _emotion;
  String? _newsImpact;
  late TextEditingController _riskPercentController;
  late TextEditingController _profitLossController;
  late TextEditingController _floatingMaxController;
  late TextEditingController _entryReasonController;
  late TextEditingController _mistakeController;

  final List<String> _sessions = ['Asia', 'London', 'New York', 'Sydney'];
  final List<String> _timeframes = ['M1', 'M5', 'M15', 'M30', 'H1', 'H4', 'D1'];
  final List<String> _trends = ['Bullish', 'Bearish', 'Sideways'];
  final List<String> _setups = [
    'SNR',
    'Fibonacci',
    'RSI',
    'Order Block',
    'BOS + FVG',
    'Supply & Demand',
    'Trendline',
    'Breakout',
    'Other',
  ];
  final List<String> _emotions = [
    'Tenang',
    'Percaya Diri',
    'Ragu',
    'FOMO',
    'Revenge',
    'Serakah',
    'Takut',
  ];
  final List<String> _newsImpacts = ['Tidak Ada', 'Low', 'Medium', 'High'];

  bool _isLoading = false;

  final List<String> _pairs = [
    'EUR/USD',
    'GBP/USD',
    'USD/JPY',
    'USD/CHF',
    'AUD/USD',
    'USD/CAD',
    'NZD/USD',
    'EUR/GBP',
    'EUR/JPY',
    'GBP/JPY',
    'AUD/JPY',
    'EUR/AUD',
    'GBP/AUD',
    'XAU/USD',
    'XAG/USD',
    'US30',
    'NAS100',
    'SPX500',
  ];

  final List<String> _strategies = [
    'SMC - BOS + FVG',
    'SMC - Order Block',
    'Support Resistance',
    'Trend Following',
    'Breakout Trading',
    'Swing Trading',
    'Scalping',
    'News Trading',
    'Price Action',
    'Fibonacci Retracement',
    'Moving Average Cross',
    'RSI Divergence',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final journal = widget.journal;

    _selectedPair = journal?.pair ?? 'EUR/USD';
    _tradeType = journal?.tradeType ?? 'buy';
    _status = journal?.status ?? 'open';
    _entryPriceController = TextEditingController(text: journal?.entryPrice.toString() ?? '');
    _stopLossController = TextEditingController(text: journal?.stopLoss.toString() ?? '');
    _takeProfitController = TextEditingController(text: journal?.takeProfit.toString() ?? '');
    _lotSizeController = TextEditingController(text: journal?.lotSize.toString() ?? '0.01');
    _exitPriceController = TextEditingController(text: journal?.exitPrice?.toString() ?? '');
    _notesController = TextEditingController(text: journal?.notes ?? '');
    _strategyController = TextEditingController(text: journal?.strategy ?? '');
    _entryDate = journal?.entryDate ?? DateTime.now();
    _exitDate = journal?.exitDate;

    _session = journal?.session;
    _timeframe = journal?.timeframe;
    _trendH1 = journal?.trendH1;
    _setup = journal?.setup;
    _emotion = journal?.emotion;
    _newsImpact = journal?.newsImpact;
    _riskPercentController =
        TextEditingController(text: journal?.riskPercent?.toString() ?? '');
    _profitLossController = TextEditingController(
      text: journal?.profitLoss != null
          ? formatRupiahPlain(journal!.profitLoss!)
          : '',
    );
    _floatingMaxController = TextEditingController(
      text: journal?.floatingMax != null
          ? formatRupiahPlain(journal!.floatingMax!)
          : '',
    );
    _entryReasonController =
        TextEditingController(text: journal?.entryReason ?? '');
    _mistakeController = TextEditingController(text: journal?.mistake ?? '');
  }

  @override
  void dispose() {
    _entryPriceController.dispose();
    _stopLossController.dispose();
    _takeProfitController.dispose();
    _lotSizeController.dispose();
    _exitPriceController.dispose();
    _notesController.dispose();
    _strategyController.dispose();
    _riskPercentController.dispose();
    _profitLossController.dispose();
    _floatingMaxController.dispose();
    _entryReasonController.dispose();
    _mistakeController.dispose();
    super.dispose();
  }

  Future<void> _saveJournal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final journal = TradingJournal(
        id: widget.journal?.id ?? _journalService.generateId(),
        pair: _selectedPair,
        tradeType: _tradeType,
        entryPrice: double.parse(_entryPriceController.text),
        stopLoss: double.parse(_stopLossController.text),
        takeProfit: double.parse(_takeProfitController.text),
        lotSize: double.parse(_lotSizeController.text),
        entryDate: _entryDate,
        exitDate: _status != 'open' ? _exitDate : null,
        exitPrice: _exitPriceController.text.isNotEmpty ? double.parse(_exitPriceController.text) : null,
        status: _status,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        strategy: _strategyController.text.isNotEmpty ? _strategyController.text : null,
        session: _session,
        timeframe: _timeframe,
        trendH1: _trendH1,
        setup: _setup,
        riskPercent: _riskPercentController.text.isNotEmpty
            ? double.tryParse(_riskPercentController.text)
            : null,
        profitLoss: parseRupiah(_profitLossController.text),
        floatingMax: parseRupiah(_floatingMaxController.text),
        emotion: _emotion,
        entryReason: _entryReasonController.text.isNotEmpty
            ? _entryReasonController.text
            : null,
        mistake: _mistakeController.text.isNotEmpty ? _mistakeController.text : null,
        newsImpact: _newsImpact,
      );

      final isNew = widget.journal == null;
      await _journalService.saveJournal(journal);

      // Create an in-app notification only for newly added journals.
      if (isNew) {
        final dateStr = DateFormat('d MMM yyyy, HH:mm').format(journal.entryDate);
        await NotificationService.instance.add(
          AppNotification(
            id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Jurnal Baru Telah Ditambahkan',
            body: '${journal.pair} ${journal.tradeTypeLabel} • '
                '${journal.statusLabel} • $dateStr',
            type: 'journal_added',
            relatedId: journal.id,
            createdAt: DateTime.now(),
          ),
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF5F5F7);
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subtextColor = isDark ? Colors.grey[500] : Colors.grey[600];
    final inputBgColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F7);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.journal == null ? 'Tambah Jurnal' : 'Edit Jurnal',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveJournal,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF6366F1)),
                  )
                : const Text(
                    'Simpan',
                    style: TextStyle(
                      color: Color(0xFF6366F1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pair Selection
              _buildSectionTitle('Pair', textColor),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: inputBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPair,
                    isExpanded: true,
                    dropdownColor: cardColor,
                    style: TextStyle(color: textColor, fontSize: 16),
                    items: _pairs.map((pair) {
                      return DropdownMenuItem(value: pair, child: Text(pair));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedPair = value!),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Trade Type
              _buildSectionTitle('Tipe Trade', textColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tradeType = 'buy'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _tradeType == 'buy'
                              ? const Color(0xFF10B981)
                              : inputBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              color: _tradeType == 'buy' ? Colors.white : subtextColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BUY',
                              style: TextStyle(
                                color: _tradeType == 'buy' ? Colors.white : textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tradeType = 'sell'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _tradeType == 'sell'
                              ? const Color(0xFFEF4444)
                              : inputBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.trending_down_rounded,
                              color: _tradeType == 'sell' ? Colors.white : subtextColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'SELL',
                              style: TextStyle(
                                color: _tradeType == 'sell' ? Colors.white : textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Price Inputs
              _buildSectionTitle('Harga', textColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _entryPriceController,
                      label: 'Entry',
                      inputBgColor: inputBgColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _lotSizeController,
                      label: 'Lot Size',
                      inputBgColor: inputBgColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _stopLossController,
                      label: 'Stop Loss',
                      inputBgColor: inputBgColor,
                      textColor: const Color(0xFFEF4444),
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _takeProfitController,
                      label: 'Take Profit',
                      inputBgColor: inputBgColor,
                      textColor: const Color(0xFF10B981),
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Entry Date
              _buildSectionTitle('Tanggal Entry', textColor),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _entryDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_entryDate),
                    );
                    if (time != null) {
                      setState(() {
                        _entryDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                      });
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: inputBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, color: subtextColor, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('dd MMM yyyy, HH:mm').format(_entryDate),
                        style: TextStyle(color: textColor, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Status
              _buildSectionTitle('Status Trade', textColor),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildStatusChip('open', 'Open', const Color(0xFF6366F1), isDark),
                  _buildStatusChip('win', 'Win', const Color(0xFF10B981), isDark),
                  _buildStatusChip('loss', 'Loss', const Color(0xFFEF4444), isDark),
                  _buildStatusChip('breakeven', 'BE', const Color(0xFFF59E0B), isDark),
                ],
              ),

              // Exit Price (if not open)
              if (_status != 'open') ...[
                const SizedBox(height: 20),
                _buildSectionTitle('Exit', textColor),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _exitPriceController,
                        label: 'Exit Price',
                        inputBgColor: inputBgColor,
                        textColor: textColor,
                        subtextColor: subtextColor,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _exitDate ?? DateTime.now(),
                            firstDate: _entryDate,
                            lastDate: DateTime.now().add(const Duration(days: 1)),
                          );
                          if (date != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(_exitDate ?? DateTime.now()),
                            );
                            if (time != null) {
                              setState(() {
                                _exitDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                              });
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: inputBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Exit Date', style: TextStyle(color: subtextColor, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                _exitDate != null
                                    ? DateFormat('dd MMM, HH:mm').format(_exitDate!)
                                    : 'Pilih',
                                style: TextStyle(color: textColor, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),

              // Strategy
              _buildSectionTitle('Strategi', textColor),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: inputBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _strategies.contains(_strategyController.text) ? _strategyController.text : null,
                    hint: Text('Pilih strategi', style: TextStyle(color: subtextColor)),
                    isExpanded: true,
                    dropdownColor: cardColor,
                    style: TextStyle(color: textColor, fontSize: 16),
                    items: _strategies.map((strategy) {
                      return DropdownMenuItem(value: strategy, child: Text(strategy));
                    }).toList(),
                    onChanged: (value) => setState(() => _strategyController.text = value ?? ''),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Konteks Market
              _buildSectionTitle('Konteks Market', textColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      label: 'Session',
                      value: _session,
                      items: _sessions,
                      onChanged: (v) => setState(() => _session = v),
                      inputBgColor: inputBgColor,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown(
                      label: 'Timeframe',
                      value: _timeframe,
                      items: _timeframes,
                      onChanged: (v) => setState(() => _timeframe = v),
                      inputBgColor: inputBgColor,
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
                    child: _buildDropdown(
                      label: 'Trend H1',
                      value: _trendH1,
                      items: _trends,
                      onChanged: (v) => setState(() => _trendH1 = v),
                      inputBgColor: inputBgColor,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown(
                      label: 'Setup',
                      value: _setup,
                      items: _setups,
                      onChanged: (v) => setState(() => _setup = v),
                      inputBgColor: inputBgColor,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'News Impact',
                value: _newsImpact,
                items: _newsImpacts,
                onChanged: (v) => setState(() => _newsImpact = v),
                inputBgColor: inputBgColor,
                cardColor: cardColor,
                textColor: textColor,
                subtextColor: subtextColor,
              ),

              const SizedBox(height: 20),

              // Risk & Hasil
              _buildSectionTitle('Risk & Hasil', textColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _riskPercentController,
                      label: 'Risk %',
                      inputBgColor: inputBgColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _profitLossController,
                      label: 'Profit/Loss (Rp)',
                      inputBgColor: inputBgColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                      keyboardType: const TextInputType.numberWithOptions(signed: true),
                      inputFormatters: [RupiahInputFormatter(allowNegative: true)],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _floatingMaxController,
                label: 'Floating Max (Rp)',
                inputBgColor: inputBgColor,
                textColor: textColor,
                subtextColor: subtextColor,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
              ),

              const SizedBox(height: 20),

              // Psikologi & Evaluasi
              _buildSectionTitle('Psikologi & Evaluasi', textColor),
              const SizedBox(height: 8),
              _buildDropdown(
                label: 'Emosi Trading',
                value: _emotion,
                items: _emotions,
                onChanged: (v) => setState(() => _emotion = v),
                inputBgColor: inputBgColor,
                cardColor: cardColor,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _entryReasonController,
                maxLines: 2,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Alasan Entry',
                  labelStyle: TextStyle(color: subtextColor),
                  hintText: 'Kenapa Anda entry di sini?',
                  hintStyle: TextStyle(color: subtextColor),
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _mistakeController,
                maxLines: 2,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Kesalahan',
                  labelStyle: TextStyle(color: subtextColor),
                  hintText: 'Overtrade, entry tanpa konfirmasi, dll.',
                  hintStyle: TextStyle(color: subtextColor),
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Notes
              _buildSectionTitle('Catatan', textColor),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Tulis catatan tentang trade ini...',
                  hintStyle: TextStyle(color: subtextColor),
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Risk Reward Preview
              if (_entryPriceController.text.isNotEmpty &&
                  _stopLossController.text.isNotEmpty &&
                  _takeProfitController.text.isNotEmpty)
                _buildRRPreview(isDark, textColor, subtextColor, cardColor),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required Color inputBgColor,
    required Color textColor,
    required Color? subtextColor,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor),
      validator: validator,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: subtextColor),
        filled: true,
        fillColor: inputBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required Color inputBgColor,
    required Color cardColor,
    required Color textColor,
    required Color? subtextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: inputBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(label, style: TextStyle(color: subtextColor, fontSize: 14)),
          isExpanded: true,
          dropdownColor: cardColor,
          style: TextStyle(color: textColor, fontSize: 14),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildStatusChip(String value, String label, Color color, bool isDark) {
    final isSelected = _status == value;
    return GestureDetector(
      onTap: () => setState(() => _status = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0)),
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildRRPreview(bool isDark, Color textColor, Color? subtextColor, Color cardColor) {
    try {
      final entry = double.parse(_entryPriceController.text);
      final sl = double.parse(_stopLossController.text);
      final tp = double.parse(_takeProfitController.text);

      final risk = (entry - sl).abs();
      final reward = (tp - entry).abs();
      final rr = risk > 0 ? reward / risk : 0.0;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text('Risk', style: TextStyle(color: subtextColor, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  risk.toStringAsFixed(5),
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Text(
                '1:${rr.toStringAsFixed(1)}',
                style: const TextStyle(
                  color: Color(0xFF6366F1),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Column(
              children: [
                Text('Reward', style: TextStyle(color: subtextColor, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  reward.toStringAsFixed(5),
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}
