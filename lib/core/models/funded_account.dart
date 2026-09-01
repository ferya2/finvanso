import 'prop_firm.dart';

/// A user's funded account instance. It embeds a snapshot of the
/// [PropFirmChallenge] it was created from so the rules are frozen for this
/// account even if the catalog changes later.
class FundedAccount {
  final String id;
  final String nickname; // e.g. "WMT Real #1"
  final PropFirmChallenge challenge;
  final double startingBalance;
  final DateTime startDate;

  /// User-set lifecycle state: 'active' | 'passed' | 'payout' | 'failed'.
  /// Note: the engine can independently detect a breach and report the account
  /// as failed regardless of this stored value.
  final String status;

  final DateTime updatedAt;
  final bool deleted; // soft-delete tombstone (for future sync)

  FundedAccount({
    required this.id,
    required this.nickname,
    required this.challenge,
    required this.startingBalance,
    required this.startDate,
    this.status = 'active',
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  String get currency => challenge.currency;

  /// Static drawdown floor, e.g. startingBalance - 500.
  double get drawdownFloor =>
      startingBalance + (challenge.overallMaxLoss ?? 0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'challenge': challenge.toJson(),
        'startingBalance': startingBalance,
        'startDate': startDate.toIso8601String(),
        'status': status,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory FundedAccount.fromJson(Map<String, dynamic> j) => FundedAccount(
        id: j['id'].toString(),
        nickname: j['nickname']?.toString() ?? 'Akun',
        challenge: PropFirmChallenge.fromJson(
            (j['challenge'] as Map).cast<String, dynamic>()),
        startingBalance: (j['startingBalance'] as num?)?.toDouble() ?? 0,
        startDate: DateTime.tryParse(j['startDate']?.toString() ?? '') ??
            DateTime.now(),
        status: j['status']?.toString() ?? 'active',
        updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? ''),
        deleted: j['deleted'] == true || j['deleted'] == 'true',
      );

  FundedAccount copyWith({
    String? nickname,
    PropFirmChallenge? challenge,
    double? startingBalance,
    DateTime? startDate,
    String? status,
    DateTime? updatedAt,
    bool? deleted,
  }) =>
      FundedAccount(
        id: id,
        nickname: nickname ?? this.nickname,
        challenge: challenge ?? this.challenge,
        startingBalance: startingBalance ?? this.startingBalance,
        startDate: startDate ?? this.startDate,
        status: status ?? this.status,
        updatedAt: updatedAt ?? this.updatedAt,
        deleted: deleted ?? this.deleted,
      );
}
