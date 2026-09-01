class TradingJournal {
  final String id;
  final String pair; // e.g., EUR/USD, GBP/JPY
  final String tradeType; // 'buy' or 'sell'
  final double entryPrice;
  final double stopLoss;
  final double takeProfit;
  final double lotSize;
  final DateTime entryDate;
  final DateTime? exitDate;
  final double? exitPrice;
  final String status; // 'open', 'win', 'loss', 'breakeven'
  final String? notes;
  final String? strategy;
  final String? screenshot; // path to screenshot

  // Extended trading parameters
  final String? session; // 'London', 'New York', 'Asia', 'Sydney'
  final String? timeframe; // 'M1', 'M5', 'M15', 'H1', 'H4'
  final String? trendH1; // 'Bullish', 'Bearish', 'Sideways'
  final String? setup; // 'SNR', 'Fibonacci', 'RSI', etc.
  final double? riskPercent; // risk per entry, in %
  final double? profitLoss; // realized result in account currency (Rp)
  final double? floatingMax; // largest floating drawdown (Rp)
  final String? emotion; // 'Tenang', 'FOMO', 'Revenge', 'Ragu'
  final String? entryReason; // why entered
  final String? mistake; // mistakes made (overtrade, etc.)
  final String? newsImpact; // 'Tidak Ada', 'Low', 'Medium', 'High'

  final DateTime updatedAt; // for last-write-wins sync
  final bool deleted; // soft-delete tombstone for sync

  TradingJournal({
    required this.id,
    required this.pair,
    required this.tradeType,
    required this.entryPrice,
    required this.stopLoss,
    required this.takeProfit,
    required this.lotSize,
    required this.entryDate,
    this.exitDate,
    this.exitPrice,
    required this.status,
    this.notes,
    this.strategy,
    this.screenshot,
    this.session,
    this.timeframe,
    this.trendH1,
    this.setup,
    this.riskPercent,
    this.profitLoss,
    this.floatingMax,
    this.emotion,
    this.entryReason,
    this.mistake,
    this.newsImpact,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  /// Trade duration in minutes (entry → exit). Null if still open.
  int? get durationMinutes {
    if (exitDate == null) return null;
    return exitDate!.difference(entryDate).inMinutes;
  }

  /// Day-of-week label of the entry, e.g. "Senin".
  String get tradingDayLabel {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[entryDate.weekday - 1];
  }

  /// Realized P/L with the sign normalized by status, so a "loss" always
  /// counts as negative and a "win" as positive regardless of how the user
  /// typed the amount. Returns 0 for breakeven/open.
  double get signedProfitLoss {
    final v = profitLoss ?? 0;
    switch (status) {
      case 'win':
        return v.abs();
      case 'loss':
        return -v.abs();
      case 'breakeven':
        return 0;
      default:
        return v; // 'open' or unknown — keep as entered
    }
  }

  // Calculate risk reward ratio
  double get riskRewardRatio {
    final risk = (entryPrice - stopLoss).abs();
    final reward = (takeProfit - entryPrice).abs();
    if (risk == 0) return 0;
    return reward / risk;
  }

  // Calculate pips
  double get stopLossPips {
    return _calculatePips(entryPrice, stopLoss);
  }

  double get takeProfitPips {
    return _calculatePips(entryPrice, takeProfit);
  }

  double? get profitLossPips {
    if (exitPrice == null) return null;
    return _calculatePips(entryPrice, exitPrice!);
  }

  /// Pip size depends on the instrument, otherwise gold/indices report
  /// thousands of "pips" with a flat 0.0001 assumption.
  double get pipSize {
    final p = pair.toUpperCase();
    if (p.contains('XAU') || p.contains('GOLD')) return 0.1; // gold
    if (p.contains('XAG') || p.contains('SILVER')) return 0.01; // silver
    if (p.contains('BTC') ||
        p.contains('ETH') ||
        p.contains('US30') ||
        p.contains('DJI') ||
        p.contains('DOW') ||
        p.contains('NAS') ||
        p.contains('NDX') ||
        p.contains('SPX') ||
        p.contains('US500') ||
        p.contains('GER') ||
        p.contains('DAX') ||
        p.contains('UK100') ||
        p.contains('JP225') ||
        p.contains('NIK')) {
      return 1.0; // indices & crypto: 1 point = 1 pip
    }
    if (p.contains('JPY')) return 0.01; // JPY forex pairs
    return 0.0001; // standard forex
  }

  double _calculatePips(double price1, double price2) {
    return ((price2 - price1) / pipSize).abs();
  }

  // Get profit/loss in terms of R
  double? get profitLossR {
    if (exitPrice == null) return null;
    final risk = (entryPrice - stopLoss).abs();
    if (risk == 0) return 0;

    double pnl;
    if (tradeType == 'buy') {
      pnl = exitPrice! - entryPrice;
    } else {
      pnl = entryPrice - exitPrice!;
    }
    return pnl / risk;
  }

  String get statusLabel {
    switch (status) {
      case 'win':
        return 'Win';
      case 'loss':
        return 'Loss';
      case 'breakeven':
        return 'BE';
      default:
        return 'Open';
    }
  }

  String get tradeTypeLabel => tradeType == 'buy' ? 'BUY' : 'SELL';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pair': pair,
      'tradeType': tradeType,
      'entryPrice': entryPrice,
      'stopLoss': stopLoss,
      'takeProfit': takeProfit,
      'lotSize': lotSize,
      'entryDate': entryDate.toIso8601String(),
      'exitDate': exitDate?.toIso8601String(),
      'exitPrice': exitPrice,
      'status': status,
      'notes': notes,
      'strategy': strategy,
      'screenshot': screenshot,
      'session': session,
      'timeframe': timeframe,
      'trendH1': trendH1,
      'setup': setup,
      'riskPercent': riskPercent,
      'profitLoss': profitLoss,
      'floatingMax': floatingMax,
      'emotion': emotion,
      'entryReason': entryReason,
      'mistake': mistake,
      'newsImpact': newsImpact,
      'updatedAt': updatedAt.toIso8601String(),
      'deleted': deleted,
    };
  }

  static double? _toDoubleOrNull(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) {
      if (v.trim().isEmpty) return null;
      return double.tryParse(v.replaceAll(',', '.'));
    }
    return null;
  }

  static String? _toStringOrNull(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  factory TradingJournal.fromJson(Map<String, dynamic> json) {
    return TradingJournal(
      id: json['id'].toString(),
      pair: json['pair'] as String,
      tradeType: json['tradeType'] as String,
      entryPrice: (json['entryPrice'] as num).toDouble(),
      stopLoss: (json['stopLoss'] as num).toDouble(),
      takeProfit: (json['takeProfit'] as num).toDouble(),
      lotSize: (json['lotSize'] as num).toDouble(),
      entryDate: DateTime.parse(json['entryDate'] as String),
      exitDate: json['exitDate'] != null && json['exitDate'].toString().isNotEmpty
          ? DateTime.parse(json['exitDate'] as String)
          : null,
      exitPrice: _toDoubleOrNull(json['exitPrice']),
      status: json['status'] as String,
      notes: _toStringOrNull(json['notes']),
      strategy: _toStringOrNull(json['strategy']),
      screenshot: _toStringOrNull(json['screenshot']),
      session: _toStringOrNull(json['session']),
      timeframe: _toStringOrNull(json['timeframe']),
      trendH1: _toStringOrNull(json['trendH1']),
      setup: _toStringOrNull(json['setup']),
      riskPercent: _toDoubleOrNull(json['riskPercent']),
      profitLoss: _toDoubleOrNull(json['profitLoss']),
      floatingMax: _toDoubleOrNull(json['floatingMax']),
      emotion: _toStringOrNull(json['emotion']),
      entryReason: _toStringOrNull(json['entryReason']),
      mistake: _toStringOrNull(json['mistake']),
      newsImpact: _toStringOrNull(json['newsImpact']),
      updatedAt: json['updatedAt'] != null && json['updatedAt'].toString().isNotEmpty
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      deleted: json['deleted'] == true || json['deleted'] == 'true',
    );
  }

  TradingJournal copyWith({
    String? id,
    String? pair,
    String? tradeType,
    double? entryPrice,
    double? stopLoss,
    double? takeProfit,
    double? lotSize,
    DateTime? entryDate,
    DateTime? exitDate,
    double? exitPrice,
    String? status,
    String? notes,
    String? strategy,
    String? screenshot,
    String? session,
    String? timeframe,
    String? trendH1,
    String? setup,
    double? riskPercent,
    double? profitLoss,
    double? floatingMax,
    String? emotion,
    String? entryReason,
    String? mistake,
    String? newsImpact,
    DateTime? updatedAt,
    bool? deleted,
  }) {
    return TradingJournal(
      id: id ?? this.id,
      pair: pair ?? this.pair,
      tradeType: tradeType ?? this.tradeType,
      entryPrice: entryPrice ?? this.entryPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      takeProfit: takeProfit ?? this.takeProfit,
      lotSize: lotSize ?? this.lotSize,
      entryDate: entryDate ?? this.entryDate,
      exitDate: exitDate ?? this.exitDate,
      exitPrice: exitPrice ?? this.exitPrice,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      strategy: strategy ?? this.strategy,
      screenshot: screenshot ?? this.screenshot,
      session: session ?? this.session,
      timeframe: timeframe ?? this.timeframe,
      trendH1: trendH1 ?? this.trendH1,
      setup: setup ?? this.setup,
      riskPercent: riskPercent ?? this.riskPercent,
      profitLoss: profitLoss ?? this.profitLoss,
      floatingMax: floatingMax ?? this.floatingMax,
      emotion: emotion ?? this.emotion,
      entryReason: entryReason ?? this.entryReason,
      mistake: mistake ?? this.mistake,
      newsImpact: newsImpact ?? this.newsImpact,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }
}
