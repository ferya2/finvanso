import 'funded_rule.dart';

/// A prop-firm challenge / funded package. This is a *catalog entry*: the
/// rules + metadata that define a program. When a user creates an account we
/// snapshot the whole thing (see FundedAccount) so historical accounts are
/// immune to later catalog edits.
class PropFirmChallenge {
  final String id;
  final String firm; // 'WeMasterTrade'
  final String firmShort; // 'WMT'
  final String packageName; // '510Zero'
  final String model; // 'Instant Funding' | '1-Step' | '2-Step'
  final double accountSize;
  final String currency; // 'USD'
  final double profitSplitTrader; // 0.80 => trader keeps 80%
  final List<FundedRule> rules;

  /// Brand accent as an ARGB int, e.g. 0xFF0F766E.
  final int accentColor;

  const PropFirmChallenge({
    required this.id,
    required this.firm,
    required this.firmShort,
    required this.packageName,
    required this.model,
    required this.accountSize,
    required this.currency,
    required this.profitSplitTrader,
    required this.rules,
    required this.accentColor,
  });

  String get displayName => '$firmShort $packageName';

  double? _thresholdOf(String evaluatorKey) {
    for (final r in rules) {
      if (r.evaluatorKey == evaluatorKey) return r.threshold;
    }
    return null;
  }

  /// Daily loss floor, e.g. -250 (negative).
  double? get dailyLossLimit => _thresholdOf('perDayLoss');

  /// Overall max loss, e.g. -500 (negative).
  double? get overallMaxLoss => _thresholdOf('staticDrawdown');

  /// Max risk (money) per single trade, e.g. 100.
  double? get maxRiskPerTrade => _thresholdOf('maxRiskPerTrade');

  /// Min trade duration in seconds, e.g. 120.
  double? get minTradeDurationSec => _thresholdOf('minTradeDuration');

  /// Consistency cap as a fraction, e.g. 0.20.
  double? get consistencyCap => _thresholdOf('bestDayConsistency');

  Map<String, dynamic> toJson() => {
        'id': id,
        'firm': firm,
        'firmShort': firmShort,
        'packageName': packageName,
        'model': model,
        'accountSize': accountSize,
        'currency': currency,
        'profitSplitTrader': profitSplitTrader,
        'accentColor': accentColor,
        'rules': rules.map((r) => r.toJson()).toList(),
      };

  factory PropFirmChallenge.fromJson(Map<String, dynamic> j) => PropFirmChallenge(
        id: j['id'].toString(),
        firm: j['firm']?.toString() ?? '',
        firmShort: j['firmShort']?.toString() ?? '',
        packageName: j['packageName']?.toString() ?? '',
        model: j['model']?.toString() ?? '',
        accountSize: (j['accountSize'] as num?)?.toDouble() ?? 0,
        currency: j['currency']?.toString() ?? 'USD',
        profitSplitTrader: (j['profitSplitTrader'] as num?)?.toDouble() ?? 0.8,
        accentColor: (j['accentColor'] as num?)?.toInt() ?? 0xFF0F766E,
        rules: (j['rules'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(FundedRule.fromJson)
            .toList(),
      );
}

/// The built-in catalog of challenges. Add a firm/package by adding a builder
/// here — no engine or UI changes needed.
class PropFirmCatalog {
  PropFirmCatalog._();

  static const int _wmtAccent = 0xFF0F766E; // slate teal

  static List<PropFirmChallenge> get all => [
        wmt510Zero(5000),
        wmt510Zero(10000),
        wmt510Zero(25000),
        wmt510Zero(50000),
      ];

  static PropFirmChallenge? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<String> get firms {
    final set = <String>{};
    for (final c in all) {
      set.add(c.firm);
    }
    return set.toList();
  }

  static List<PropFirmChallenge> byFirm(String firm) =>
      all.where((c) => c.firm == firm).toList();

  /// WeMasterTrade "510Zero" — the name encodes the rules: **5**% daily loss,
  /// **10**% overall loss, **Zero** challenge (instant funding). Thresholds
  /// scale with account size. Values follow the WMT 510Zero spec.
  static PropFirmChallenge wmt510Zero(double size) {
    final daily = -(size * 0.05); // 5% daily loss
    final overall = -(size * 0.10); // 10% overall / static drawdown
    final risk = size * 0.02; // 2% max risk per trade

    return PropFirmChallenge(
      id: 'wmt_510zero_${size.toInt()}',
      firm: 'WeMasterTrade',
      firmShort: 'WMT',
      packageName: '510Zero',
      model: 'Instant Funding',
      accountSize: size,
      currency: 'USD',
      profitSplitTrader: 0.80,
      accentColor: _wmtAccent,
      rules: [
        FundedRule(
          id: 'daily_loss_limit',
          label: 'Daily Loss Limit (5%)',
          description:
              'Total rugi dalam satu hari tidak boleh menyentuh batas ini.',
          type: RuleType.breach,
          scope: RuleScope.perDay,
          evaluatorKey: 'perDayLoss',
          threshold: daily,
          unit: 'usd',
        ),
        FundedRule(
          id: 'overall_max_loss',
          label: 'Overall Max Loss (10%)',
          description:
              'Saldo tidak boleh turun ke bawah lantai drawdown statis ini.',
          type: RuleType.breach,
          scope: RuleScope.cumulative,
          evaluatorKey: 'staticDrawdown',
          threshold: overall,
          unit: 'usd',
        ),
        FundedRule(
          id: 'max_risk_per_trade',
          label: 'Max Risk / Trade (2%)',
          description:
              'Risiko per ide transaksi sebaiknya tidak melebihi nilai ini.',
          type: RuleType.behavioral,
          scope: RuleScope.perTrade,
          evaluatorKey: 'maxRiskPerTrade',
          threshold: risk,
          unit: 'usd',
        ),
        FundedRule(
          id: 'min_trade_duration',
          label: 'Min Trade Duration (120s)',
          description:
              'Posisi harus ditahan minimal 2 menit (mencegah tick scalping).',
          type: RuleType.behavioral,
          scope: RuleScope.perTrade,
          evaluatorKey: 'minTradeDuration',
          threshold: 120,
          unit: 'sec',
        ),
        FundedRule(
          id: 'consistency_rule',
          label: 'Consistency Rule (20%)',
          description:
              'Profit satu hari terbaik maksimal 20% dari total profit.',
          type: RuleType.consistency,
          scope: RuleScope.cumulative,
          evaluatorKey: 'bestDayConsistency',
          threshold: 0.20,
          unit: 'pct',
        ),
      ],
    );
  }
}
