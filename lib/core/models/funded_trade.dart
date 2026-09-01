/// A single trade inside a [FundedAccount]. Kept separate from the personal
/// (Rupiah) TradingJournal: funded trades are per-account and in the account's
/// currency (USD), and they carry the entry/close timestamps the rules engine
/// needs for the min-duration check.
class FundedTrade {
  final String id;
  final String accountId;
  final DateTime entryTime; // full timestamp
  final DateTime? closeTime; // null => still open
  final String symbol; // e.g. XAUUSD
  final String orderType; // 'BUY' | 'SELL'
  final double lotSize;
  final double entryPrice;
  final double? slPrice;
  final double? tpPrice;

  /// Realized net P/L in the account currency, signed (loss is negative).
  /// 0 while the trade is open.
  final double netPl;

  final String? notes;
  final DateTime updatedAt;
  final bool deleted;

  FundedTrade({
    required this.id,
    required this.accountId,
    required this.entryTime,
    this.closeTime,
    required this.symbol,
    required this.orderType,
    required this.lotSize,
    required this.entryPrice,
    this.slPrice,
    this.tpPrice,
    this.netPl = 0,
    this.notes,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get isOpen => closeTime == null;

  /// Duration in seconds (entry → close). Null while open.
  int? get durationSec => closeTime?.difference(entryTime).inSeconds;

  /// Calendar day of the entry (used to group day aggregates).
  DateTime get tradeDate =>
      DateTime(entryTime.year, entryTime.month, entryTime.day);

  /// win / loss / breakeven / open
  String get result {
    if (isOpen) return 'open';
    if (netPl > 0) return 'win';
    if (netPl < 0) return 'loss';
    return 'breakeven';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'entryTime': entryTime.toIso8601String(),
        'closeTime': closeTime?.toIso8601String(),
        'symbol': symbol,
        'orderType': orderType,
        'lotSize': lotSize,
        'entryPrice': entryPrice,
        'slPrice': slPrice,
        'tpPrice': tpPrice,
        'netPl': netPl,
        'notes': notes,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory FundedTrade.fromJson(Map<String, dynamic> j) => FundedTrade(
        id: j['id'].toString(),
        accountId: j['accountId']?.toString() ?? '',
        entryTime: DateTime.tryParse(j['entryTime']?.toString() ?? '') ??
            DateTime.now(),
        closeTime: (j['closeTime'] != null &&
                j['closeTime'].toString().isNotEmpty)
            ? DateTime.tryParse(j['closeTime'].toString())
            : null,
        symbol: j['symbol']?.toString() ?? '',
        orderType: j['orderType']?.toString() ?? 'BUY',
        lotSize: (j['lotSize'] as num?)?.toDouble() ?? 0,
        entryPrice: (j['entryPrice'] as num?)?.toDouble() ?? 0,
        slPrice: (j['slPrice'] as num?)?.toDouble(),
        tpPrice: (j['tpPrice'] as num?)?.toDouble(),
        netPl: (j['netPl'] as num?)?.toDouble() ?? 0,
        notes: (j['notes']?.toString().isEmpty ?? true)
            ? null
            : j['notes'].toString(),
        updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? ''),
        deleted: j['deleted'] == true || j['deleted'] == 'true',
      );

  FundedTrade copyWith({
    String? symbol,
    String? orderType,
    double? lotSize,
    double? entryPrice,
    double? slPrice,
    double? tpPrice,
    double? netPl,
    DateTime? entryTime,
    DateTime? closeTime,
    bool clearCloseTime = false,
    String? notes,
    DateTime? updatedAt,
    bool? deleted,
  }) =>
      FundedTrade(
        id: id,
        accountId: accountId,
        entryTime: entryTime ?? this.entryTime,
        closeTime: clearCloseTime ? null : (closeTime ?? this.closeTime),
        symbol: symbol ?? this.symbol,
        orderType: orderType ?? this.orderType,
        lotSize: lotSize ?? this.lotSize,
        entryPrice: entryPrice ?? this.entryPrice,
        slPrice: slPrice ?? this.slPrice,
        tpPrice: tpPrice ?? this.tpPrice,
        netPl: netPl ?? this.netPl,
        notes: notes ?? this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
        deleted: deleted ?? this.deleted,
      );
}
